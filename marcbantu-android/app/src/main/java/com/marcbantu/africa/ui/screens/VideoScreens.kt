package com.marcbantu.africa.ui.screens

import android.net.Uri
import androidx.annotation.OptIn
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.aspectRatio
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.Bookmark
import androidx.compose.material.icons.filled.BookmarkBorder
import androidx.compose.material.icons.filled.OndemandVideo
import androidx.compose.material.icons.filled.PlayCircle
import androidx.compose.material.icons.filled.Share
import androidx.compose.material.icons.filled.ThumbUp
import androidx.compose.material.icons.outlined.ThumbUp
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedTextField
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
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
import androidx.compose.ui.viewinterop.AndroidView
import androidx.media3.common.MediaItem
import androidx.media3.common.util.UnstableApi
import androidx.media3.exoplayer.ExoPlayer
import androidx.media3.ui.PlayerView
import coil.compose.AsyncImage
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.compact
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch

/** Native ExoPlayer view – handles HLS (.m3u8) and progressive MP4. */
@OptIn(UnstableApi::class)
@Composable
fun VideoPlayer(url: String, modifier: Modifier = Modifier, autoPlay: Boolean = true, onPosition: ((Long) -> Unit)? = null) {
    val ctx = LocalContext.current
    val player = remember(url) {
        ExoPlayer.Builder(ctx).build().apply {
            setMediaItem(MediaItem.fromUri(Uri.parse(url)))
            playWhenReady = autoPlay
            prepare()
        }
    }
    DisposableEffect(player) {
        onDispose {
            onPosition?.invoke(player.currentPosition)
            player.release()
        }
    }
    AndroidView(
        factory = { PlayerView(it).apply { this.player = player; useController = true; setShowBuffering(PlayerView.SHOW_BUFFERING_ALWAYS) } },
        modifier = modifier,
    )
}

private fun duration(sec: Int): String = if (sec <= 0) "" else if (sec >= 3600) String.format("%d:%02d:%02d", sec / 3600, sec % 3600 / 60, sec % 60)
else String.format("%d:%02d", sec / 60, sec % 60)

@Composable
fun VideosScreen() {
    val nav = LocalNav.current
    var category by remember { mutableStateOf("") }
    val cats = listOf("" to "All", "maize" to "Maize", "dairy" to "Dairy", "poultry" to "Poultry", "horticulture" to "Horticulture",
        "livestock" to "Livestock", "soil" to "Soil", "pests" to "Pests", "business" to "Business")
    val state = rememberLoad("videos", category) { Api.get("/api/videos", mapOf("category" to category, "page_size" to 50)) }
    AppScaffold("BantuTube", subtitle = "Learn farming by watching") { pad ->
        Column(Modifier.padding(pad)) {
            LazyRow(contentPadding = PaddingValues(horizontal = 16.dp, vertical = 8.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(cats) { (v, l) -> FilterChip(category == v, { category = v }, { Text(l) }) }
            }
            Loaded(state) { r ->
                val list = r.list("videos")
                if (list.isEmpty()) EmptyState("No videos yet", "Check back soon for new farming videos.", Icons.Default.OndemandVideo)
                else ListColumn {
                    items(list, key = { it.s("id") }) { v -> VideoCard(v) { nav.go(Route.VideoPlayer(v.s("id"))) } }
                }
            }
        }
    }
}

@Composable
private fun VideoCard(v: org.json.JSONObject, onClick: () -> Unit) {
    AppCard(onClick = onClick, padding = 0.dp) {
        Box(Modifier.fillMaxWidth().aspectRatio(16 / 9f).background(Color.Black)) {
            if (v.s("thumbnail_url").isNotBlank()) AsyncImage(v.s("thumbnail_url"), null, Modifier.fillMaxSize(), contentScale = ContentScale.Crop)
            Icon(Icons.Default.PlayCircle, null, Modifier.size(56.dp).align(Alignment.Center), tint = Color.White.copy(alpha = .9f))
            val dur = duration(v.i("duration_seconds"))
            if (dur.isNotBlank()) Surface(color = Color.Black.copy(alpha = .75f), shape = RoundedCornerShape(6.dp),
                modifier = Modifier.align(Alignment.BottomEnd).padding(8.dp)) {
                Text(dur, color = Color.White, style = MaterialTheme.typography.labelSmall, modifier = Modifier.padding(horizontal = 6.dp, vertical = 2.dp))
            }
        }
        Row(Modifier.padding(12.dp)) {
            Avatar(v.s("author_name"), 36.dp)
            Spacer(Modifier.width(10.dp))
            Column {
                Text(v.s("title"), style = MaterialTheme.typography.titleSmall, maxLines = 2, overflow = TextOverflow.Ellipsis)
                Text("${v.s("author_name")} · ${compact(v.d("view_count"))} views · ${timeAgo(v.s("published_at", "created_at"))}",
                    style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

@Composable
fun VideoPlayerScreen(id: String) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val state = rememberLoad("video", id) { Api.get("/api/videos/$id") }
    var commentsKey by remember { mutableIntStateOf(0) }
    val comments = rememberLoad("vcomments", id, commentsKey) { Api.get("/api/videos/$id/comments", cache = false) }
    var liked by remember { mutableStateOf(false) }
    var saved by remember { mutableStateOf(false) }
    var likes by remember { mutableIntStateOf(-1) }
    var comment by remember { mutableStateOf("") }

    AppScaffold("BantuTube") { pad ->
        Box(Modifier.padding(pad)) {
            Loaded(state) { r ->
                val v = r.obj ?: return@Loaded
                if (likes < 0) likes = v.i("like_count")
                LazyColumn(contentPadding = PaddingValues(bottom = 32.dp)) {
                    item {
                        val url = v.s("hls_url", "playback_hls_url", "download_mp4_url")
                        Box(Modifier.fillMaxWidth().aspectRatio(16 / 9f).background(Color.Black), contentAlignment = Alignment.Center) {
                            if (url.isNotBlank()) VideoPlayer(url, Modifier.fillMaxSize()) { pos ->
                                scope.launch { Api.post("/api/videos/$id/progress", jsonOf("position_seconds" to pos / 1000)) }
                            } else Text("Video is still processing…", color = Color.White)
                        }
                    }
                    item {
                        Column(Modifier.padding(16.dp)) {
                            Text(v.s("title"), style = MaterialTheme.typography.titleLarge)
                            Text("${compact(v.d("view_count"))} views · ${timeAgo(v.s("published_at", "created_at"))}" +
                                v.s("category").let { if (it.isBlank()) "" else " · ${titleCase(it)}" },
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                            Spacer(Modifier.height(8.dp))
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                TextButton(onClick = {
                                    val was = liked; liked = !was; likes += if (was) -1 else 1
                                    scope.launch {
                                        val res = if (was) Api.del("/api/videos/$id/like") else Api.post("/api/videos/$id/like")
                                        if (!res.ok) { liked = was; likes += if (was) 1 else -1; toast(ctx, res.error ?: "Log in to like") }
                                    }
                                }) { Icon(if (liked) Icons.Default.ThumbUp else Icons.Outlined.ThumbUp, null); Spacer(Modifier.width(6.dp)); Text("$likes") }
                                TextButton(onClick = {
                                    val was = saved; saved = !was
                                    scope.launch {
                                        val res = if (was) Api.del("/api/videos/$id/save") else Api.post("/api/videos/$id/save")
                                        if (res.ok) toast(ctx, if (was) "Removed from saved" else "Saved for later") else saved = was
                                    }
                                }) { Icon(if (saved) Icons.Default.Bookmark else Icons.Default.BookmarkBorder, null); Spacer(Modifier.width(6.dp)); Text("Save") }
                                TextButton(onClick = {
                                    val send = android.content.Intent(android.content.Intent.ACTION_SEND).setType("text/plain")
                                        .putExtra(android.content.Intent.EXTRA_TEXT, "Watch \"${v.s("title")}\" on BantuTube – ${com.marcbantu.africa.BuildConfig.WEB_BASE}/bantutube.html?v=$id")
                                    ctx.startActivity(android.content.Intent.createChooser(send, "Share video"))
                                }) { Icon(Icons.Default.Share, null); Spacer(Modifier.width(6.dp)); Text("Share") }
                            }
                            if (v.s("description").isNotBlank()) {
                                Surface(color = MaterialTheme.colorScheme.surfaceContainerHigh, shape = RoundedCornerShape(12.dp)) {
                                    Text(v.s("description"), Modifier.padding(12.dp).fillMaxWidth(), style = MaterialTheme.typography.bodyMedium)
                                }
                            }
                            HorizontalDivider(Modifier.padding(vertical = 12.dp))
                            Text("Comments", style = MaterialTheme.typography.titleMedium)
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                OutlinedTextField(comment, { comment = it }, Modifier.weight(1f), placeholder = { Text("Add a comment…") },
                                    shape = RoundedCornerShape(24.dp), singleLine = true)
                                IconButton(enabled = comment.isNotBlank(), onClick = {
                                    scope.launch {
                                        val res = Api.post("/api/videos/$id/comments", jsonOf("body" to comment.trim()))
                                        if (res.ok) { comment = ""; commentsKey++ } else toast(ctx, res.error ?: "Failed")
                                    }
                                }) { Icon(Icons.AutoMirrored.Filled.Send, "Send", tint = MaterialTheme.colorScheme.primary) }
                            }
                        }
                    }
                    items(comments.result?.list("comments").orEmpty()) { c ->
                        Row(Modifier.padding(horizontal = 16.dp, vertical = 6.dp)) {
                            Avatar(c.s("author_name"), 32.dp, Gold)
                            Spacer(Modifier.width(10.dp))
                            Column {
                                Text("${c.s("author_name")} · ${timeAgo(c.s("created_at"))}", style = MaterialTheme.typography.labelMedium, fontWeight = FontWeight.SemiBold)
                                Text(c.s("body", "content"))
                            }
                        }
                    }
                }
            }
        }
    }
}
