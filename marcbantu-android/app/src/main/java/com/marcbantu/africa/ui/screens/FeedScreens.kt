package com.marcbantu.africa.ui.screens

import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.ChatBubbleOutline
import androidx.compose.material.icons.filled.Close
import androidx.compose.material.icons.filled.Delete
import androidx.compose.material.icons.filled.Edit
import androidx.compose.material.icons.filled.Favorite
import androidx.compose.material.icons.filled.FavoriteBorder
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Mail
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.Videocam
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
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
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.b
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import org.json.JSONObject

@Composable
fun FeedScreen() {
    val nav = LocalNav.current
    val scope = rememberCoroutineScope()
    var tab by remember { mutableIntStateOf(0) }
    val tabs = listOf("all" to "For you", "following" to "Following", "mine" to "My posts")
    val posts = remember(tab) { mutableStateListOf<JSONObject>() }
    var page by remember(tab) { mutableIntStateOf(1) }
    var hasMore by remember(tab) { mutableStateOf(true) }
    val state = rememberLoad(tab) {
        Api.get("/api/feed", mapOf("tab" to tabs[tab].first, "page" to 1, "page_size" to 20)).also { r ->
            if (r.ok) { posts.clear(); posts.addAll(r.list()); page = 1; hasMore = r.meta?.i("pages")?.let { it > 1 } ?: (r.list().size >= 20) }
        }
    }

    AppScaffold("Farmer Feed", showBack = false, actions = {
        IconButton(onClick = { nav.go(Route.Messages) }) { Icon(Icons.Default.Mail, "Messages") }
    }, fab = {
        ExtendedFloatingActionButton(onClick = { nav.go(Route.NewPost) }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Edit, null) }, text = { Text("Post") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            TabRow(selectedTabIndex = tab, containerColor = MaterialTheme.colorScheme.surface) {
                tabs.forEachIndexed { idx, (_, label) -> Tab(selected = tab == idx, onClick = { tab = idx }, text = { Text(label) }) }
            }
            Loaded(state) {
                if (posts.isEmpty()) EmptyState("No posts yet", "Share what's happening on your farm – ask questions, show your harvest!",
                    Icons.Default.ChatBubbleOutline)
                else ListColumn {
                    items(posts, key = { it.s("id") }) { p ->
                        PostCard(p, onOpen = { nav.go(Route.Post(p.s("id"))) }, onChanged = { updated ->
                            val idx = posts.indexOfFirst { it.s("id") == updated.s("id") }
                            if (idx >= 0) posts[idx] = updated
                        }, onDeleted = { posts.removeAll { it.s("id") == p.s("id") } })
                    }
                    if (hasMore) item {
                        var busy by remember { mutableStateOf(false) }
                        TextButton(onClick = {
                            scope.launch {
                                busy = true
                                val r = Api.get("/api/feed", mapOf("tab" to tabs[tab].first, "page" to page + 1, "page_size" to 20))
                                if (r.ok) {
                                    val more = r.list(); page++
                                    posts.addAll(more.filter { m -> posts.none { it.s("id") == m.s("id") } })
                                    hasMore = more.size >= 20
                                }
                                busy = false
                            }
                        }, Modifier.fillMaxWidth()) { Text(if (busy) "Loading…" else "Load more") }
                    }
                }
            }
        }
    }
}

@Composable
fun PostCard(p: JSONObject, onOpen: () -> Unit, onChanged: (JSONObject) -> Unit, onDeleted: () -> Unit = {}, full: Boolean = false) {
    val scope = rememberCoroutineScope()
    val ctx = LocalContext.current
    val nav = LocalNav.current
    var confirmDelete by remember { mutableStateOf(false) }
    val author = p.obj("author")
    AppCard(onClick = if (full) null else onOpen, padding = 14.dp) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Avatar(p.authorName())
            Spacer(Modifier.width(10.dp))
            Column(Modifier.weight(1f)) {
                Text(p.authorName(), fontWeight = FontWeight.SemiBold)
                Text(listOf(author.s("county", "location"), timeAgo(p.s("created_at"))).filter { it.isNotBlank() }.joinToString(" · "),
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            if (p.b("is_mine")) IconButton(onClick = { confirmDelete = true }) { Icon(Icons.Default.Delete, "Delete", tint = MaterialTheme.colorScheme.onSurfaceVariant) }
            else if (author != null) {
                val following = p.b("following_author")
                TextButton(onClick = {
                    scope.launch {
                        val id = author.s("id")
                        val r = if (following) Api.del("/api/feed/follow/$id") else Api.post("/api/feed/follow/$id")
                        if (r.ok) onChanged(JSONObject(p.toString()).put("following_author", !following))
                    }
                }) { Text(if (following) "Following" else "+ Follow", color = if (following) MaterialTheme.colorScheme.onSurfaceVariant else Gold) }
            }
        }
        Spacer(Modifier.height(10.dp))
        Text(p.s("content"), style = MaterialTheme.typography.bodyLarge, maxLines = if (full) Int.MAX_VALUE else 8)
        val media = p.s("media_url")
        if (media.isNotBlank()) {
            Spacer(Modifier.height(10.dp))
            if (p.s("media_type") == "video") {
                Box(Modifier.fillMaxWidth().height(200.dp).clip(RoundedCornerShape(12.dp)).background(Color.Black), contentAlignment = Alignment.Center) {
                    VideoPlayer(media, Modifier.fillMaxSize(), autoPlay = false)
                }
            } else AsyncImage(media, null, Modifier.fillMaxWidth().heightIn(max = 360.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop)
        }
        Spacer(Modifier.height(6.dp))
        Row(verticalAlignment = Alignment.CenterVertically) {
            val liked = p.b("liked_by_me")
            IconButton(onClick = {
                // optimistic toggle
                val updated = JSONObject(p.toString()).put("liked_by_me", !liked).put("like_count", p.i("like_count") + if (liked) -1 else 1)
                onChanged(updated)
                scope.launch {
                    val r = if (liked) Api.del("/api/feed/posts/${p.s("id")}/like") else Api.post("/api/feed/posts/${p.s("id")}/like")
                    if (!r.ok) { onChanged(p); toast(ctx, r.error ?: "Failed") }
                }
            }) { Icon(if (liked) Icons.Default.Favorite else Icons.Default.FavoriteBorder, "Like", tint = if (liked) Danger else MaterialTheme.colorScheme.onSurfaceVariant) }
            Text("${p.i("like_count")}")
            Spacer(Modifier.width(12.dp))
            IconButton(onClick = onOpen) { Icon(Icons.Default.ChatBubbleOutline, "Comments", tint = MaterialTheme.colorScheme.onSurfaceVariant) }
            Text("${p.i("comment_count")}")
            Spacer(Modifier.weight(1f))
            IconButton(onClick = {
                val send = android.content.Intent(android.content.Intent.ACTION_SEND).setType("text/plain")
                    .putExtra(android.content.Intent.EXTRA_TEXT, "${p.authorName()} on Marcbantu Africa:\n\n${p.s("content")}")
                ctx.startActivity(android.content.Intent.createChooser(send, "Share post"))
            }) { Icon(Icons.Default.Share, "Share", tint = MaterialTheme.colorScheme.onSurfaceVariant) }
            if (author != null && !p.b("is_mine")) IconButton(onClick = {
                scope.launch {
                    val r = Api.post("/api/messages/conversations", jsonOf("farmer_id" to author.s("id")))
                    if (r.ok) nav.go(Route.Chat(r.obj.s("id"), p.authorName(), author.s("id"))) else toast(ctx, r.error ?: "Failed")
                }
            }) { Icon(Icons.Default.Mail, "Message", tint = MaterialTheme.colorScheme.onSurfaceVariant) }
        }
        if (!full) p.arr("comments").take(2).forEach { c ->
            Text(buildString { append(c.s("author_name")); append(": "); append(c.s("body")) },
                style = MaterialTheme.typography.bodySmall, maxLines = 2, color = MaterialTheme.colorScheme.onSurfaceVariant)
        }
    }
    if (confirmDelete) ConfirmDialog("Delete post?", "This cannot be undone.", "Delete", { confirmDelete = false }) {
        scope.launch {
            val r = Api.del("/api/feed/posts/${p.s("id")}")
            if (r.ok) { onDeleted(); if (full) nav.back() } else toast(ctx, r.error ?: "Failed")
        }
    }
}

@Composable
fun PostScreen(id: String) {
    val scope = rememberCoroutineScope()
    val ctx = LocalContext.current
    var post by remember { mutableStateOf<JSONObject?>(null) }
    val state = rememberLoad(id) { Api.get("/api/feed/posts/$id").also { if (it.ok) post = it.obj } }
    var comment by remember { mutableStateOf("") }
    var sending by remember { mutableStateOf(false) }

    AppScaffold("Post") { pad ->
        Column(Modifier.padding(pad).fillMaxSize().imePadding()) {
            Box(Modifier.weight(1f)) {
                Loaded(state) {
                    val p = post ?: return@Loaded
                    LazyColumn(contentPadding = androidx.compose.foundation.layout.PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                        item { PostCard(p, onOpen = {}, onChanged = { post = it }, full = true) }
                        item { Text("Comments (${p.arr("comments").size})", style = MaterialTheme.typography.titleMedium) }
                        items(p.arr("comments")) { c ->
                            Row {
                                Avatar(c.s("author_name"), 34.dp, Gold)
                                Spacer(Modifier.width(10.dp))
                                Surface(color = MaterialTheme.colorScheme.surfaceContainerHigh, shape = RoundedCornerShape(14.dp)) {
                                    Column(Modifier.padding(10.dp)) {
                                        Text(c.s("author_name"), fontWeight = FontWeight.SemiBold, style = MaterialTheme.typography.labelLarge)
                                        Text(c.s("body"))
                                        Text(timeAgo(c.s("created_at")), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                }
                            }
                        }
                    }
                }
            }
            Row(Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface).navigationBarsPadding().padding(8.dp), verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(comment, { comment = it }, Modifier.weight(1f), placeholder = { Text("Write a comment…") },
                    shape = RoundedCornerShape(24.dp), maxLines = 4)
                IconButton(enabled = comment.isNotBlank() && !sending, onClick = {
                    scope.launch {
                        sending = true
                        val r = Api.post("/api/feed/posts/$id/comments", jsonOf("body" to comment.trim()))
                        if (r.ok) {
                            comment = ""
                            post?.let { p ->
                                val arr = p.optJSONArray("comments") ?: org.json.JSONArray()
                                r.obj?.let { arr.put(it) }
                                post = JSONObject(p.put("comments", arr).put("comment_count", p.i("comment_count") + 1).toString())
                            }
                        } else toast(ctx, r.error ?: "Failed")
                        sending = false
                    }
                }) { Icon(Icons.AutoMirrored.Filled.Send, "Send", tint = MaterialTheme.colorScheme.primary) }
            }
        }
    }
}

@Composable
fun NewPostScreen() {
    val nav = LocalNav.current
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var content by remember { mutableStateOf("") }
    var media by remember { mutableStateOf<Uri?>(null) }
    var mediaType by remember { mutableStateOf("none") }
    var visibility by remember { mutableStateOf("public") }
    var busy by remember { mutableStateOf(false) }
    val pickImage = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri -> if (uri != null) { media = uri; mediaType = "image" } }
    val pickVideo = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { uri -> if (uri != null) { media = uri; mediaType = "video" } }

    AppScaffold("New post", actions = {
        TextButton(enabled = content.isNotBlank() && !busy, onClick = {
            scope.launch {
                busy = true
                var url: String? = null
                if (media != null) {
                    val up = Api.upload(media!!, mapOf("entity" to "feed_post"))
                    if (!up.ok) { toast(ctx, up.error ?: "Upload failed"); busy = false; return@launch }
                    url = up.obj.s("url")
                }
                val r = Api.post("/api/feed/posts", jsonOf("content" to content.trim(), "media_url" to url,
                    "media_type" to if (url != null) mediaType else "none", "visibility" to visibility))
                busy = false
                if (r.ok) { toast(ctx, "Posted!"); nav.back() } else toast(ctx, r.error ?: "Failed")
            }
        }) { Text(if (busy) "Posting…" else "POST", color = Gold, fontWeight = FontWeight.Bold) }
    }) { pad ->
        ScrollColumn(pad) {
            Row(verticalAlignment = Alignment.CenterVertically) {
                Avatar(com.marcbantu.africa.data.Session.user.s("full_name"))
                Spacer(Modifier.width(10.dp))
                Text(com.marcbantu.africa.data.Session.user.s("full_name"), fontWeight = FontWeight.SemiBold)
            }
            OutlinedTextField(content, { if (it.length <= 5000) content = it }, Modifier.fillMaxWidth().heightIn(min = 160.dp),
                placeholder = { Text("What's happening on your farm? Ask a question, share a tip or show your harvest…") },
                shape = RoundedCornerShape(16.dp))
            media?.let { uri ->
                Box {
                    if (mediaType == "video") Box(Modifier.fillMaxWidth().height(200.dp).clip(RoundedCornerShape(12.dp)).background(Color.Black),
                        contentAlignment = Alignment.Center) { Icon(Icons.Default.PlayCircle, null, Modifier.size(56.dp), tint = Color.White) }
                    else AsyncImage(uri, null, Modifier.fillMaxWidth().heightIn(max = 320.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop)
                    IconButton(onClick = { media = null; mediaType = "none" }, Modifier.align(Alignment.TopEnd)) {
                        Surface(shape = RoundedCornerShape(50), color = Color.Black.copy(alpha = .6f)) { Icon(Icons.Default.Close, "Remove", tint = Color.White, modifier = Modifier.padding(4.dp)) }
                    }
                }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                OutlinedButton(onClick = { pickImage.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }) {
                    Icon(Icons.Default.Image, null); Spacer(Modifier.width(6.dp)); Text("Photo")
                }
                OutlinedButton(onClick = { pickVideo.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.VideoOnly)) }) {
                    Icon(Icons.Default.Videocam, null); Spacer(Modifier.width(6.dp)); Text("Video")
                }
            }
            Text("Who can see this?", style = MaterialTheme.typography.labelLarge)
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("public" to "Everyone", "followers" to "Followers", "private" to "Only me").forEach { (v, l) ->
                    FilterChip(selected = visibility == v, onClick = { visibility = v }, label = { Text(l) })
                }
            }
        }
    }
}
