package com.marcbantu.africa.ui.screens

import android.content.Intent
import android.media.RingtoneManager
import android.net.Uri
import android.provider.OpenableColumns
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.CircleShape
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.AttachFile
import androidx.compose.material.icons.filled.Call
import androidx.compose.material.icons.filled.Videocam
import androidx.compose.material.icons.filled.Description
import androidx.compose.material.icons.filled.DoneAll
import androidx.compose.material.icons.filled.Done
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.EmojiEmotions
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.Lock
import androidx.compose.material.icons.filled.Visibility
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Badge
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.DropdownMenu
import androidx.compose.material3.DropdownMenuItem
import androidx.compose.material3.FloatingActionButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateMapOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.clockTime
import com.marcbantu.africa.data.b
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.ui.*
import com.marcbantu.africa.ui.CallActivity
import kotlinx.coroutines.delay
import kotlinx.coroutines.launch
import org.json.JSONObject

@Composable
fun ConversationsScreen() {
    val nav = LocalNav.current
    val state = rememberLoad("convos") { Api.get("/api/messages/conversations") }
    LaunchedEffect(state) {
        while (true) { delay(15_000); state.load(pull = false) }
    }
    AppScaffold("Messages", showBack = false, fab = {
        FloatingActionButton(onClick = { nav.go(Route.NewChat) }, containerColor = Gold, contentColor = GreenDeep) { Icon(Icons.Default.Edit, "New chat") }
    }) { pad ->
        Box(Modifier.padding(pad)) {
            Loaded(state) { r ->
                val list = r.list("conversations")
                if (list.isEmpty()) EmptyState("No conversations yet", "Start chatting with other farmers, buyers and experts.", Icons.Default.Forum)
                else ListColumn {
                    items(list, key = { it.s("id") }) { c ->
                        val other = c.obj("other_user")
                        val last = c.obj("last_message")
                        val unread = c.i("unread_count")
                        ListRow(
                            other.s("full_name", default = "Farmer"),
                            when {
                                last == null -> "Say hello 👋"
                                last.s("message_type") == "image" -> "📷 Photo"
                                last.s("message_type") == "file" && last.s("body").isBlank() -> "📎 Attachment"
                                else -> (if (last.s("sender_id") == Session.userId) "You: " else "") + last.s("body")
                            },
                            leading = { Avatar(other.s("full_name")) },
                            trailing = {
                                Column(horizontalAlignment = Alignment.End) {
                                    Text(timeAgo(c.s("last_message_at")), style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    if (unread > 0) Badge(containerColor = Gold, contentColor = GreenDeep) { Text("$unread") }
                                }
                            },
                            onClick = { nav.go(Route.Chat(c.s("id"), other.s("full_name", default = "Farmer"), other.s("id"))) },
                        )
                    }
                }
            }
        }
    }
}

@Composable
fun ChatScreen(route: Route.Chat) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val messages = remember(route.conversationId) { mutableStateListOf<JSONObject>() }
    var loading by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf<String?>(null) }
    var text by remember { mutableStateOf("") }
    var sending by remember { mutableStateOf(false) }
    var attachMenu by remember { mutableStateOf(false) }
    var showEmoji by remember { mutableStateOf(false) }
    var lastSeenId by remember { mutableStateOf("") }
    // id -> media url, for view-once messages this device has opened
    val openedViewOnce = remember { mutableStateMapOf<String, String>() }
    val listState = rememberLazyListState()
    val path = "/api/messages/conversations/${route.conversationId}/messages"

    suspend fun refresh() {
        val r = Api.get(path, mapOf("page" to 1, "page_size" to 100))
        var shouldScroll = false
        if (r.ok) {
            error = null
            val fresh = r.list("messages")
            val pending = messages.filter { it.optBoolean("_pending") }
            val shown = messages.filterNot { it.optBoolean("_pending") }
            if (fresh.map { it.s("id") } != shown.map { it.s("id") } || pending.isNotEmpty()) {
                // Only auto-scroll when the user was already at the bottom, or on first load.
                val atBottom = listState.firstVisibleItemIndex + listState.layoutInfo.visibleItemsInfo.size >= messages.size - 1
                shouldScroll = atBottom || messages.isEmpty()
                messages.clear()
                messages.addAll(fresh)
            }
            ActivityLog.d("chat", "refresh ok status=${r.status} server=${fresh.size} shown=${messages.size} scroll=$shouldScroll")

            // Notification sound for a new message from the other person.
            // The first refresh seeds lastSeenId without making a sound.
            val newest = fresh.lastOrNull()
            val newestId = newest?.s("id").orEmpty()
            if (newest != null && newest.s("sender_id").isNotBlank() &&
                newest.s("sender_id") != Session.userId && newestId.isNotBlank()
            ) {
                if (lastSeenId.isNotBlank() && newestId != lastSeenId) {
                    playNotificationSound(ctx)
                    ActivityLog.d("chat", "new message $newestId -> notification sound")
                }
                lastSeenId = newestId
            }
        } else {
            error = r.error ?: "Could not load messages (HTTP ${r.status})"
            ActivityLog.d("chat", "refresh FAILED status=${r.status} error=$error shown=${messages.size}")
        }

        // Leave the spinner BEFORE scrolling. LoadingBox replaces the LazyColumn
        // while loading == true, and LazyListState.scrollToItem() suspends until
        // the list is attached to a layout — so awaiting it here deadlocked the
        // screen on a spinner forever. Fire-and-forget instead.
        loading = false
        if (shouldScroll && messages.isNotEmpty()) {
            scope.launch {
                runCatching { listState.scrollToItem(maxOf(0, messages.size - 1)) }
            }
        }
    }

    LaunchedEffect(route.conversationId) {
        while (true) { refresh(); Badges.refresh(); delay(4_000) }
    }

    fun send(body: String, type: String = "text", attachment: JSONObject? = null, mediaUrl: String? = null,
             viewOnce: Boolean = false) {
        scope.launch {
            sending = true
            val temp = jsonOf("id" to "tmp-${System.nanoTime()}", "sender_id" to Session.userId, "body" to body,
                "message_type" to type, "created_at" to "", "_pending" to true, "media_url" to mediaUrl,
                "view_once" to (if (viewOnce) 1 else null))
            if (attachment != null) temp.put("attachment", attachment)
            messages.add(temp)
            listState.animateScrollToItem(messages.size - 1)
            val r = Api.post(path, jsonOf("body" to body, "message_type" to type, "media_url" to mediaUrl,
                "attachment" to attachment, "view_once" to (if (viewOnce) 1 else null)))
            messages.remove(temp)
            if (r.ok) r.obj?.let { messages.add(it) } else { toast(ctx, r.error ?: "Not sent"); if (type == "text") text = body }
            sending = false
        }
    }

    fun sendFile(uri: Uri, kind: String, viewOnce: Boolean = false) {
        scope.launch {
            sending = true
            var name = "file"; var size = 0L
            ctx.contentResolver.query(uri, arrayOf(OpenableColumns.DISPLAY_NAME, OpenableColumns.SIZE), null, null, null)?.use { c ->
                if (c.moveToFirst()) { name = c.getString(0) ?: name; size = c.getLong(1) }
            }
            val mime = ctx.contentResolver.getType(uri) ?: "application/octet-stream"
            val up = Api.upload(uri, mapOf("entity" to "dm", "context" to "dm"))
            sending = false
            if (!up.ok) { toast(ctx, up.error ?: "Upload failed"); return@launch }
            val url = up.obj.s("url")
            val att = jsonOf("kind" to kind, "url" to url, "file_key" to up.obj.s("file_key"),
                "name" to name, "size" to size, "mime" to mime)
            // The DB only allows text|image|file; the real kind goes in the attachment.
            send(if (kind == "image") "" else name, if (kind == "image") "image" else "file", att, url, viewOnce)
        }
    }

    val pickImage = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { it?.let { u -> sendFile(u, "image") } }
    val pickViewOnce = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { it?.let { u -> sendFile(u, "image", viewOnce = true) } }
    val pickFile = rememberLauncherForActivityResult(ActivityResultContracts.GetContent()) { it?.let { u ->
        val mime = ctx.contentResolver.getType(u).orEmpty()
        sendFile(u, when { mime.startsWith("video") -> "video"; mime.startsWith("audio") -> "audio"; mime.startsWith("image") -> "image"; else -> "file" })
    } }

    AppScaffold(
        route.name,
        subtitle = if (Api.online) "Farmer · Marcbantu" else "Offline",
        actions = {
            CallAction(Icons.Default.Call, "Voice call") {
                val id = route.otherId.toIntOrNull() ?: 0
                if (id <= 0) toast(ctx, "Cannot call this contact")
                else CallActivity.launch(ctx, -1, id, route.name, true, false)
            }
            CallAction(Icons.Default.Videocam, "Video call") {
                val id = route.otherId.toIntOrNull() ?: 0
                if (id <= 0) toast(ctx, "Cannot call this contact")
                else CallActivity.launch(ctx, -1, id, route.name, true, true)
            }
        },
    ) { pad ->
        Column(Modifier.padding(pad).fillMaxSize().imePadding()) {
            Box(Modifier.weight(1f).fillMaxWidth()) {
                if (loading) LoadingBox()
                else if (messages.isEmpty() && error != null) ErrorState(error.orEmpty()) {
                    scope.launch { loading = true; error = null; refresh() }
                }
                else if (messages.isEmpty()) EmptyState("Start the conversation", "Messages are private between you and ${route.name}.", Icons.Default.Forum)
                else {
                    LaunchedEffect(messages.size) {
                        ActivityLog.d(
                            "chat-ui",
                            "rendering ${messages.size} bubbles | firstVisible=${listState.firstVisibleItemIndex}" +
                                " | visible=${listState.layoutInfo.visibleItemsInfo.size}"
                        )
                    }
                    LazyColumn(state = listState, contentPadding = PaddingValues(12.dp), verticalArrangement = Arrangement.spacedBy(4.dp)) {
                    items(messages.toList(), key = { it.s("id") }) { m ->
                        val idx = messages.indexOf(m)
                        val prev = messages.getOrNull(idx - 1)
                        val day = shortDate(m.s("created_at"))
                        if (day.isNotBlank() && (prev == null || shortDate(prev.s("created_at")) != day)) {
                            Box(Modifier.fillMaxWidth().padding(vertical = 8.dp), contentAlignment = Alignment.Center) {
                                Surface(color = MaterialTheme.colorScheme.surfaceContainerHigh, shape = RoundedCornerShape(50)) {
                                    Text(day, Modifier.padding(horizontal = 12.dp, vertical = 4.dp), style = MaterialTheme.typography.labelSmall)
                                }
                            }
                        }
                        Bubble(
                            m = m,
                            openedUrl = openedViewOnce[m.s("id")],
                            onOpenViewOnce = {
                                scope.launch {
                                    val res = Api.post("/api/messages/${m.s("id")}/view")
                                    if (res.ok) {
                                        val url = res.obj.s("media_url").ifBlank { res.obj.obj("attachment").s("url") }
                                        openedViewOnce[m.s("id")] = url
                                        ActivityLog.d("chat", "opened view-once ${m.s("id")}")
                                    } else {
                                        toast(ctx, res.error ?: "This message can no longer be opened")
                                    }
                                }
                            },
                        )
                    }
                    }
                }
            }
            if (showEmoji) {
                val emojis = listOf(
                    "😀", "😂", "😊", "😍", "😎", "🤔", "😅", "🙏",
                    "👍", "👏", "🙌", "💪", "👋", "❤️", "💚", "🔥",
                    "🌱", "🌾", "🌽", "🐄", "🐐", "🐔", "🚜", "☀️",
                    "🌧️", "💧", "💰", "📈", "📉", "✅", "❌", "⚠️",
                    "🎉", "⏰", "📍", "📞", "✉️", "🤝", "🙏🏾", "🌟",
                )
                LazyRow(
                    Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface)
                        .padding(horizontal = 8.dp, vertical = 4.dp),
                ) {
                    items(emojis) { e ->
                        Text(
                            e,
                            Modifier.clickable { text += e }.padding(8.dp),
                            style = MaterialTheme.typography.titleLarge,
                        )
                    }
                }
            }
            Row(Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface).navigationBarsPadding().padding(8.dp),
                verticalAlignment = Alignment.CenterVertically) {
                Box {
                    IconButton(onClick = { attachMenu = true }) { Icon(Icons.Default.AttachFile, "Attach") }
                    DropdownMenu(attachMenu, { attachMenu = false }) {
                        DropdownMenuItem(text = { Text("Photo") }, leadingIcon = { Icon(Icons.Default.Image, null) },
                            onClick = { attachMenu = false; pickImage.launch("image/*") })
                        DropdownMenuItem(text = { Text("Photo (view once)") }, leadingIcon = { Icon(Icons.Default.Visibility, null) },
                            onClick = { attachMenu = false; pickViewOnce.launch("image/*") })
                        DropdownMenuItem(text = { Text("Document / video / audio") }, leadingIcon = { Icon(Icons.Default.Description, null) },
                            onClick = { attachMenu = false; pickFile.launch("*/*") })
                    }
                }
                IconButton(onClick = { showEmoji = !showEmoji }) {
                    Icon(Icons.Default.EmojiEmotions, "Emoji", tint = if (showEmoji) GreenDeep else MaterialTheme.colorScheme.onSurfaceVariant)
                }
                OutlinedTextField(text, { text = it }, Modifier.weight(1f), placeholder = { Text("Message") },
                    shape = RoundedCornerShape(24.dp), maxLines = 5)
                Spacer(Modifier.width(6.dp))
                Box(Modifier.size(48.dp).clip(CircleShape).background(if (text.isBlank()) MaterialTheme.colorScheme.outlineVariant else GreenDeep)
                    .clickable(enabled = text.isNotBlank() && !sending) { val t = text.trim(); text = ""; send(t) },
                    contentAlignment = Alignment.Center) {
                    if (sending) CircularProgressIndicator(Modifier.size(20.dp), color = Color.White, strokeWidth = 2.dp)
                    else Icon(Icons.AutoMirrored.Filled.Send, "Send", tint = Color.White)
                }
            }
        }
    }
}

/** Human-readable size for an attachment, e.g. " · 12.4 MB". */
private fun sizeLabel(att: JSONObject?): String {
    val size = att?.optLong("size", 0L) ?: 0L
    if (size <= 0L) return ""
    val mb = size / (1024.0 * 1024.0)
    return if (mb >= 1.0) " · ${String.format("%.1f", mb)} MB"
    else " · ${(size / 1024L).coerceAtLeast(1L)} KB"
}

@Composable
private fun CallAction(icon: androidx.compose.ui.graphics.vector.ImageVector, label: String, onClick: () -> Unit) {    Box(
        Modifier
            .padding(end = 6.dp)
            .size(38.dp)
            .clip(CircleShape)
            .background(GreenDeep)
            .clickable(onClick = onClick),
        contentAlignment = Alignment.Center,
    ) {
        Icon(icon, label, tint = Color.White, modifier = Modifier.size(20.dp))
    }
}

@Composable
private fun Bubble(m: JSONObject, openedUrl: String? = null, onOpenViewOnce: () -> Unit = {}) {
    val ctx = LocalContext.current
    val mine = m.s("sender_id") == Session.userId
    val att = m.obj("attachment")
    val mediaUrl = att.s("url").ifBlank { m.s("media_url") }
    val viewOnce = m.i("view_once") == 1
    val consumed = m.b("consumed") || m.s("viewed_at").isNotBlank()
    val url = if (viewOnce) openedUrl.orEmpty() else mediaUrl
    val isImage = m.s("message_type") == "image" || att.s("kind") == "image" || att.s("mime").startsWith("image")
    Row(Modifier.fillMaxWidth(), horizontalArrangement = if (mine) Arrangement.End else Arrangement.Start) {
        Surface(
            color = if (mine) GreenDeep else MaterialTheme.colorScheme.surfaceContainerHigh,
            contentColor = if (mine) Color.White else MaterialTheme.colorScheme.onSurface,
            shape = RoundedCornerShape(18.dp, 18.dp, if (mine) 4.dp else 18.dp, if (mine) 18.dp else 4.dp),
            modifier = Modifier.widthIn(max = 300.dp),
        ) {
            Column(Modifier.padding(horizontal = 12.dp, vertical = 8.dp)) {
                if (viewOnce && url.isBlank()) {
                    // Not yet opened (or already consumed): show a placeholder,
                    // never the media, because the server withholds it too.
                    val label = when {
                        mine -> "View once · sent"
                        consumed -> "View-once message opened"
                        else -> "Tap to view once"
                    }
                    Row(
                        Modifier.clip(RoundedCornerShape(10.dp))
                            .then(
                                if (!mine && !consumed) Modifier.clickable { onOpenViewOnce() } else Modifier
                            )
                            .padding(4.dp),
                        verticalAlignment = Alignment.CenterVertically,
                    ) {
                        Icon(if (consumed) Icons.Default.Lock else Icons.Default.Visibility, null, Modifier.size(18.dp))
                        Spacer(Modifier.width(8.dp))
                        Text(label, fontWeight = FontWeight.SemiBold)
                    }
                } else if (url.isNotBlank() && isImage) {
                    AsyncImage(url, null, Modifier.fillMaxWidth().heightIn(max = 260.dp).clip(RoundedCornerShape(12.dp))
                        .clickable {
                            if (!viewOnce) ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url)))
                        }, contentScale = ContentScale.Crop)
                    Spacer(Modifier.size(4.dp))
                    if (viewOnce) {
                        Text("View once · opened", style = MaterialTheme.typography.labelSmall,
                            color = LocalContentColorAlpha(mine))
                    }
                } else if (url.isNotBlank()) {
                    Row(Modifier.clip(RoundedCornerShape(10.dp)).clickable { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
                        .padding(4.dp), verticalAlignment = Alignment.CenterVertically) {
                        Icon(Icons.Default.Description, null)
                        Spacer(Modifier.width(8.dp))
                        Text(att.s("name", default = "Attachment") + sizeLabel(att), maxLines = 1, overflow = TextOverflow.Ellipsis, fontWeight = FontWeight.SemiBold)
                    }
                }
                val body = m.s("body")
                if (body.isNotBlank() && !(url.isNotBlank() && body == att.s("name"))) Text(body)
                Row(Modifier.align(Alignment.End), verticalAlignment = Alignment.CenterVertically) {
                    Text(if (m.optBoolean("_pending")) "Sending…" else clockTime(m.s("created_at")),
                        style = MaterialTheme.typography.labelSmall, color = LocalContentColorAlpha(mine))
                    if (mine && !m.optBoolean("_pending")) {
                        Spacer(Modifier.width(4.dp))
                        Icon(if (m.s("read_at").isNotBlank()) Icons.Default.DoneAll else Icons.Default.Done, null, Modifier.size(14.dp),
                            tint = if (m.s("read_at").isNotBlank()) GoldBright else Color.White.copy(alpha = .7f))
                    }
                }
            }
        }
    }
}

@Composable
private fun LocalContentColorAlpha(mine: Boolean) = if (mine) Color.White.copy(alpha = .7f) else MaterialTheme.colorScheme.onSurfaceVariant

/** Plays the device's default notification tone, quietly failing if unavailable. */
private fun playNotificationSound(ctx: android.content.Context) {
    runCatching {
        val uri = RingtoneManager.getDefaultUri(RingtoneManager.TYPE_NOTIFICATION)
        RingtoneManager.getRingtone(ctx.applicationContext, uri)?.play()
    }
}

@Composable
fun NewChatScreen() {
    val nav = LocalNav.current
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var q by remember { mutableStateOf("") }
    var results by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var searching by remember { mutableStateOf(false) }
    LaunchedEffect(q) {
        if (q.trim().length < 2) { results = emptyList(); return@LaunchedEffect }
        delay(350)
        searching = true
        results = Api.get("/api/messages/search-farmers", mapOf("q" to q.trim()), cache = false).list("farmers")
        searching = false
    }
    AppScaffold("New message") { pad ->
        Column(Modifier.padding(pad).padding(16.dp)) {
            Field(q, { q = it }, "Search farmers by name", leading = Icons.Default.Search)
            Spacer(Modifier.size(12.dp))
            if (searching) LoadingBox(Modifier.fillMaxWidth())
            else if (q.length >= 2 && results.isEmpty()) EmptyState("No farmers found", "Try a different name.")
            LazyColumn(verticalArrangement = Arrangement.spacedBy(8.dp)) {
                items(results) { f ->
                    ListRow(f.s("full_name"), listOf(f.s("county"), f.s("location")).filter { it.isNotBlank() }.joinToString(", "),
                        leading = { Avatar(f.s("full_name")) },
                        onClick = {
                            scope.launch {
                                val r = Api.post("/api/messages/conversations", jsonOf("farmer_id" to f.s("id")))
                                if (r.ok) { nav.back(); nav.go(Route.Chat(r.obj.s("id"), f.s("full_name"), f.s("id"))) }
                                else toast(ctx, r.error ?: "Failed")
                            }
                        })
                }
            }
        }
    }
}
