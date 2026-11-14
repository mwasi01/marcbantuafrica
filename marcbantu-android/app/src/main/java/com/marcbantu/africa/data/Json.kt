package com.marcbantu.africa.data

import org.json.JSONArray
import org.json.JSONObject
import java.text.NumberFormat
import java.text.SimpleDateFormat
import java.util.Date
import java.util.Locale
import java.util.TimeZone

/** Tolerant JSON accessors – the API returns loosely-typed data. */

fun JSONObject?.s(vararg keys: String, default: String = ""): String {
    if (this == null) return default
    for (k in keys) {
        if (has(k) && !isNull(k)) {
            val v = opt(k)
            val str = v?.toString().orEmpty()
            if (str.isNotBlank()) return str
        }
    }
    return default
}

fun JSONObject?.d(vararg keys: String, default: Double = 0.0): Double {
    if (this == null) return default
    for (k in keys) {
        if (has(k) && !isNull(k)) {
            val v = opt(k)
            when (v) {
                is Number -> return v.toDouble()
                is String -> v.toDoubleOrNull()?.let { return it }
            }
        }
    }
    return default
}

fun JSONObject?.i(vararg keys: String, default: Int = 0): Int = d(*keys, default = default.toDouble()).toInt()

fun JSONObject?.b(vararg keys: String): Boolean {
    if (this == null) return false
    for (k in keys) {
        if (has(k) && !isNull(k)) {
            return when (val v = opt(k)) {
                is Boolean -> v
                is Number -> v.toInt() != 0
                is String -> v == "1" || v.equals("true", true)
                else -> false
            }
        }
    }
    return false
}

fun JSONObject?.obj(vararg keys: String): JSONObject? {
    if (this == null) return null
    for (k in keys) optJSONObject(k)?.let { return it }
    return null
}

fun JSONObject?.arr(vararg keys: String): List<JSONObject> {
    if (this == null) return emptyList()
    for (k in keys) optJSONArray(k)?.let { return it.objects() }
    return emptyList()
}

fun JSONArray.objects(): List<JSONObject> = (0 until length()).mapNotNull { optJSONObject(it) }
fun JSONArray.strings(): List<String> = (0 until length()).map { optString(it) }

/** Accepts `data` that is either a list or an object wrapping a list under one of [keys]. */
fun Any?.asList(vararg keys: String): List<JSONObject> = when (this) {
    is JSONArray -> objects()
    is JSONObject -> {
        var found: List<JSONObject>? = null
        for (k in keys.toList() + listOf("items", "results", "data")) {
            optJSONArray(k)?.let { found = it.objects(); break }
        }
        found ?: emptyList()
    }
    else -> emptyList()
}

fun Any?.asObj(): JSONObject? = this as? JSONObject

fun jsonOf(vararg pairs: Pair<String, Any?>): JSONObject = JSONObject().apply {
    pairs.forEach { (k, v) -> if (v != null && !(v is String && v.isBlank())) put(k, v) }
}

// ---------- formatting ----------

fun money(amount: Double, currency: String = "KES"): String {
    val nf = NumberFormat.getNumberInstance(Locale.US).apply { maximumFractionDigits = if (amount % 1.0 == 0.0) 0 else 2 }
    return "$currency ${nf.format(amount)}"
}

fun compact(n: Double): String = when {
    n >= 1_000_000 -> String.format(Locale.US, "%.1fM", n / 1_000_000)
    n >= 1_000 -> String.format(Locale.US, "%.1fK", n / 1_000)
    else -> String.format(Locale.US, "%.0f", n)
}

private val offsetRe = Regex("([+-])(\\d{2}):?(\\d{2})$")

/** Parses ISO-8601 / SQLite timestamps. Strings without a zone are treated as UTC (server default). */
fun parseDate(raw: String?): Date? {
    if (raw.isNullOrBlank()) return null
    var s = raw.trim()
    var tz = TimeZone.getTimeZone("UTC")
    if (s.endsWith("Z")) s = s.dropLast(1)
    else if (s.length > 10) offsetRe.find(s)?.let { m ->
        tz = TimeZone.getTimeZone("GMT${m.groupValues[1]}${m.groupValues[2]}:${m.groupValues[3]}")
        s = s.substring(0, m.range.first)
    }
    s = s.replace(Regex("[.]\\d+$"), "")
    for (f in listOf("yyyy-MM-dd'T'HH:mm:ss", "yyyy-MM-dd HH:mm:ss", "yyyy-MM-dd'T'HH:mm", "yyyy-MM-dd")) {
        try {
            val fmt = SimpleDateFormat(f, Locale.US)
            fmt.timeZone = tz
            fmt.isLenient = false
            return fmt.parse(s)
        } catch (_: Exception) {
        }
    }
    return null
}

fun timeAgo(raw: String?): String {
    val date = parseDate(raw) ?: return raw.orEmpty()
    val diff = (System.currentTimeMillis() - date.time) / 1000
    return when {
        diff < 60 -> "just now"
        diff < 3600 -> "${diff / 60}m ago"
        diff < 86400 -> "${diff / 3600}h ago"
        diff < 7 * 86400 -> "${diff / 86400}d ago"
        else -> SimpleDateFormat("d MMM yyyy", Locale.US).format(date)
    }
}

fun shortDate(raw: String?): String {
    val date = parseDate(raw) ?: return raw.orEmpty()
    return SimpleDateFormat("d MMM yyyy", Locale.US).format(date)
}

fun clockTime(raw: String?): String {
    val date = parseDate(raw) ?: return ""
    return SimpleDateFormat("HH:mm", Locale.getDefault()).format(date)
}

fun todayIso(): String = SimpleDateFormat("yyyy-MM-dd", Locale.US).format(Date())

fun titleCase(s: String): String = s.replace('_', ' ').split(' ')
    .joinToString(" ") { w -> w.replaceFirstChar { it.uppercase() } }
