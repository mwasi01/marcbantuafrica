package com.marcbantu.africa.data

import android.content.Context
import android.net.ConnectivityManager
import android.net.Network
import android.net.NetworkCapabilities
import android.net.Uri
import android.provider.OpenableColumns
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import com.marcbantu.africa.BuildConfig
import kotlinx.coroutines.CoroutineScope
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.SupervisorJob
import kotlinx.coroutines.launch
import kotlinx.coroutines.sync.Mutex
import kotlinx.coroutines.sync.withLock
import kotlinx.coroutines.withContext
import okhttp3.MediaType.Companion.toMediaType
import okhttp3.MediaType.Companion.toMediaTypeOrNull
import okhttp3.MultipartBody
import okhttp3.OkHttpClient
import okhttp3.Request
import okhttp3.RequestBody.Companion.toRequestBody
import org.json.JSONArray
import org.json.JSONObject
import java.io.File
import java.net.URLEncoder
import java.security.MessageDigest
import java.util.concurrent.TimeUnit

/** Result of an API call; mirrors the web client's `{ok, status, data, error}` contract. */
data class ApiResult(
    val ok: Boolean,
    val status: Int,
    val data: Any? = null,
    val meta: JSONObject? = null,
    val message: String? = null,
    val error: String? = null,
    val code: String? = null,
    val fromCache: Boolean = false,
    val queued: Boolean = false,
) {
    val obj: JSONObject? get() = data as? JSONObject
    fun list(vararg keys: String): List<JSONObject> = data.asList(*keys)
}

object Api {
    val BASE: String = BuildConfig.API_BASE.trimEnd('/')
    private val JSON = "application/json; charset=utf-8".toMediaType()

    private lateinit var appCtx: Context
    private lateinit var cacheDir: File
    private lateinit var queueFile: File
    private val queueLock = Mutex()
    private val scope = CoroutineScope(SupervisorJob() + Dispatchers.IO)

    /** Observable network state + pending offline writes (shown in the UI). */
    var online by mutableStateOf(true)
        private set
    var pendingSync by mutableIntStateOf(0)
        private set

    /** Fired when the server rejects our token. */
    var onUnauthorized: (() -> Unit)? = null

    val client: OkHttpClient = OkHttpClient.Builder()
        .connectTimeout(20, TimeUnit.SECONDS)
        .readTimeout(60, TimeUnit.SECONDS)
        .writeTimeout(120, TimeUnit.SECONDS)
        .retryOnConnectionFailure(true)
        .build()

    fun init(ctx: Context) {
        appCtx = ctx.applicationContext
        cacheDir = File(ctx.filesDir, "api-cache").apply { mkdirs() }
        queueFile = File(ctx.filesDir, "offline-queue.json")
        pendingSync = readQueue().length()

        val cm = ctx.getSystemService(Context.CONNECTIVITY_SERVICE) as ConnectivityManager
        online = cm.activeNetwork?.let { cm.getNetworkCapabilities(it) }
            ?.hasCapability(NetworkCapabilities.NET_CAPABILITY_INTERNET) == true
        cm.registerDefaultNetworkCallback(object : ConnectivityManager.NetworkCallback() {
            override fun onAvailable(network: Network) {
                online = true
                scope.launch { flushQueue() }
            }

            override fun onLost(network: Network) {
                online = false
            }
        })
    }

    // ------------------------------------------------------------------ core

    suspend fun get(path: String, params: Map<String, Any?> = emptyMap(), cache: Boolean = true) =
        call("GET", withQuery(path, params), null, cache = cache)

    suspend fun post(path: String, body: JSONObject? = null) = call("POST", path, body ?: JSONObject())
    suspend fun put(path: String, body: JSONObject) = call("PUT", path, body)
    suspend fun del(path: String) = call("DELETE", path, null)

    /** POST that is queued locally when offline and replayed once the network returns. */
    suspend fun postOrQueue(path: String, body: JSONObject): ApiResult {
        val res = post(path, body)
        if (res.ok || res.status != 0) return res
        enqueue(path, body)
        return ApiResult(ok = true, status = 0, data = body, queued = true,
            message = "Saved offline – will sync when you're back online")
    }

    fun withQuery(path: String, params: Map<String, Any?>): String {
        val qs = params.filterValues { it != null && it.toString().isNotBlank() }
            .map { (k, v) -> "${enc(k)}=${enc(v.toString())}" }
        if (qs.isEmpty()) return path
        return path + (if (path.contains('?')) "&" else "?") + qs.joinToString("&")
    }

    private fun enc(s: String) = URLEncoder.encode(s, "UTF-8")

    suspend fun call(method: String, path: String, body: JSONObject?, cache: Boolean = false): ApiResult =
        withContext(Dispatchers.IO) {
            val url = if (path.startsWith("http")) path else BASE + path
            val builder = Request.Builder().url(url).header("Accept", "application/json")
                .header("X-Client", "marcbantu-android/${BuildConfig.VERSION_NAME}")
            Session.token?.let { builder.header("Authorization", "Bearer $it") }
            val reqBody = body?.toString()?.toRequestBody(JSON)
            when (method) {
                "GET" -> builder.get()
                "DELETE" -> if (reqBody != null) builder.delete(reqBody) else builder.delete()
                else -> builder.method(method, reqBody ?: "{}".toRequestBody(JSON))
            }
            execute(builder.build(), cacheKey = if (method == "GET" && cache) url else null)
        }

    private fun execute(request: Request, cacheKey: String?): ApiResult {
        val started = System.currentTimeMillis()
        val label = "${request.method} ${request.url.encodedPath}${request.url.query?.let { "?$it" } ?: ""}"
        try {
            client.newCall(request).execute().use { resp ->
                online = true
                val text = resp.body?.string().orEmpty()
                val ms = System.currentTimeMillis() - started
                ActivityLog.d("api", "$label -> ${resp.code} in ${ms}ms, ${text.length} chars")
                if (resp.code == 401 && Session.isLoggedIn) {
                    ActivityLog.d("api", "  401 -> signing out")
                    onUnauthorized?.invoke()
                    return ApiResult(false, 401, error = "Session expired. Please log in again.")
                }
                if (resp.code == 204) return ApiResult(true, 204)
                var parseError: Throwable? = null
                val parsed: Any? = runCatching {
                    val t = text.trim()
                    when {
                        t.startsWith("{") -> JSONObject(t)
                        t.startsWith("[") -> JSONArray(t)
                        else -> t
                    }
                }.onFailure { parseError = it }.getOrNull()
                parseError?.let { err ->
                    ActivityLog.d("api", "  PARSE FAILED ${err.javaClass.simpleName}: ${err.message} | head=${text.take(400)}")
                } ?: run {
                    if (ActivityLog.verbose) {
                        ActivityLog.d(
                            "api",
                            "  parsed=${parsed?.javaClass?.simpleName}" +
                                " success=${(parsed as? JSONObject)?.opt("success")}" +
                                " data=${(parsed as? JSONObject)?.opt("data")?.javaClass?.simpleName}"
                        )
                    }
                }

                if (!resp.isSuccessful) {
                    val o = parsed as? JSONObject
                    val errObj = o?.optJSONObject("error")
                    val msg = errObj?.optString("message")?.takeIf { it.isNotBlank() }
                        ?: o?.optString("error")?.takeIf { it.isNotBlank() && !it.startsWith("{") }
                        ?: o?.optString("message")?.takeIf { it.isNotBlank() }
                        ?: "Request failed (${resp.code})"
                    ActivityLog.d("api", "  error=$msg code=${errObj?.optString("code")} body=${text.take(300)}")
                    return ApiResult(false, resp.code, parsed, error = msg, code = errObj?.optString("code"))
                }
                if (cacheKey != null) writeCache(cacheKey, text)
                return unwrap(resp.code, parsed)
            }
        } catch (e: Exception) {
            online = false
            ActivityLog.e("api", "NETWORK FAIL $label after ${System.currentTimeMillis() - started}ms", e)
            if (cacheKey != null) {
                readCache(cacheKey)?.let { cached ->
                    ActivityLog.d("api", "  serving ${cached.length} chars from offline cache")
                    val parsed = runCatching {
                        if (cached.trim().startsWith("[")) JSONArray(cached) else JSONObject(cached)
                    }.getOrNull()
                    return unwrap(200, parsed).copy(fromCache = true)
                }
            }
            return ApiResult(false, 0, error = "You appear to be offline. Check your connection.", code = "NETWORK_ERROR")
        }
    }

    private fun unwrap(status: Int, parsed: Any?): ApiResult {
        if (parsed is JSONObject && parsed.has("success")) {
            return ApiResult(
                ok = true, status = status,
                data = if (parsed.has("data")) parsed.opt("data") else null,
                meta = parsed.optJSONObject("meta"),
                message = parsed.optString("message").takeIf { it.isNotBlank() },
            )
        }
        return ApiResult(true, status, parsed)
    }

    // ------------------------------------------------------------------ uploads

    /** Uploads a content Uri via multipart `/api/uploads`. Returns `{id, file_key, url, ...}`. */
    suspend fun upload(uri: Uri, extra: Map<String, String> = emptyMap()): ApiResult = withContext(Dispatchers.IO) {
        try {
            val cr = appCtx.contentResolver
            val mime = cr.getType(uri) ?: "application/octet-stream"
            var name = "upload"
            var declaredSize = -1L
            cr.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)?.use { c ->
                if (c.moveToFirst()) {
                    val nameIndex = c.getColumnIndex(OpenableColumns.DISPLAY_NAME)
                    if (nameIndex >= 0) name = c.getString(nameIndex) ?: name
                    val sizeIndex = c.getColumnIndex(OpenableColumns.SIZE)
                    if (sizeIndex >= 0 && !c.isNull(sizeIndex)) declaredSize = c.getLong(sizeIndex)
                }
            }
            if (declaredSize > 25 * 1024 * 1024) return@withContext ApiResult(false, 413, error = "File is larger than 25 MB")
            val bytes = cr.openInputStream(uri)?.use { it.readBytes() }
                ?: return@withContext ApiResult(false, 0, error = "Could not read file")
            if (bytes.size > 25 * 1024 * 1024) return@withContext ApiResult(false, 413, error = "File is larger than 25 MB")
            uploadBytes(bytes, name, mime, extra)
        } catch (e: Exception) {
            ApiResult(false, 0, error = e.message ?: "Upload failed")
        }
    }

    suspend fun uploadBytes(bytes: ByteArray, name: String, mime: String, extra: Map<String, String> = emptyMap()): ApiResult =
        withContext(Dispatchers.IO) {
            val form = MultipartBody.Builder().setType(MultipartBody.FORM)
                .addFormDataPart("file", name, bytes.toRequestBody(mime.toMediaTypeOrNull()))
            extra.forEach { (k, v) -> form.addFormDataPart(k, v) }
            val req = Request.Builder().url("$BASE/api/uploads").post(form.build())
            Session.token?.let { req.header("Authorization", "Bearer $it") }
            execute(req.build(), null)
        }

    // ------------------------------------------------------------------ cache

    private fun key(url: String): String =
        MessageDigest.getInstance("SHA-1").digest((Session.userId + url).toByteArray())
            .joinToString("") { "%02x".format(it) }

    private fun writeCache(url: String, body: String) = runCatching { File(cacheDir, key(url)).writeText(body) }
    private fun readCache(url: String): String? = runCatching { File(cacheDir, key(url)).takeIf { it.exists() }?.readText() }.getOrNull()

    fun clearCache() {
        cacheDir.listFiles()?.forEach { it.delete() }
    }

    // ------------------------------------------------------------------ offline queue

    private fun readQueue(): JSONArray =
        runCatching { if (queueFile.exists()) JSONArray(queueFile.readText()) else JSONArray() }.getOrDefault(JSONArray())

    private suspend fun enqueue(path: String, body: JSONObject) = queueLock.withLock {
        val q = readQueue()
        q.put(JSONObject().put("path", path).put("body", body).put("at", System.currentTimeMillis()))
        queueFile.writeText(q.toString())
        pendingSync = q.length()
    }

    /** Replays queued writes. Items that fail with a 4xx are dropped (they will never succeed). */
    suspend fun flushQueue(): Int = queueLock.withLock {
        if (!Session.isLoggedIn) return 0
        val q = readQueue()
        if (q.length() == 0) return 0
        val remaining = JSONArray()
        var sent = 0
        for (item in q.objects()) {
            val res = call("POST", item.getString("path"), item.getJSONObject("body"))
            when {
                res.ok -> sent++
                res.status == 0 || res.status >= 500 -> remaining.put(item)
            }
        }
        queueFile.writeText(remaining.toString())
        pendingSync = remaining.length()
        sent
    }

    fun clearQueue() {
        runCatching { queueFile.delete() }
        pendingSync = 0
    }
}
