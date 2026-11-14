package com.marcbantu.africa.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.verticalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.imePadding
import androidx.compose.foundation.layout.navigationBarsPadding
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.layout.widthIn
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.LazyRow
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.lazy.rememberLazyListState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Send
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Forum
import androidx.compose.material.icons.filled.MenuBook
import androidx.compose.material.icons.filled.PushPin
import androidx.compose.material.icons.filled.School
import androidx.compose.material.icons.filled.SmartToy
import androidx.compose.material3.AssistChip
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.OutlinedTextField
import androidx.compose.ui.unit.sp
import androidx.compose.material3.Surface
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.saveable.rememberSaveable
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
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import org.json.JSONObject

@Composable
fun LearningScreen() {
    val nav = LocalNav.current
    var tab by remember { mutableIntStateOf(0) }
    var newTopic by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    AppScaffold("Learning hub", fab = {
        if (tab == 1) ExtendedFloatingActionButton(onClick = { newTopic = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Ask the community") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            TabRow(selectedTabIndex = tab, containerColor = MaterialTheme.colorScheme.surface) {
                listOf("Courses", "Forum").forEachIndexed { i, l -> Tab(tab == i, { tab = i }, text = { Text(l) }) }
            }
            AppCard(Modifier.padding(16.dp, 12.dp, 16.dp, 0.dp), onClick = { nav.go(Route.Assistant) }) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    IconTile(Icons.Default.SmartToy, Gold)
                    Spacer(Modifier.width(12.dp))
                    Column(Modifier.weight(1f)) {
                        Text("Ask Bantu AI", style = MaterialTheme.typography.titleMedium)
                        Text("Instant answers on crops, livestock, pests & markets", style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                }
            }
            if (tab == 0) Courses() else Forum(key)
        }
    }
    if (newTopic) TopicForm({ newTopic = false }) { key++ }
}

@Composable
private fun Courses() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var key by remember { mutableIntStateOf(0) }
    var open by remember { mutableStateOf<JSONObject?>(null) }
    val state = rememberLoad("courses", key) { Api.get("/api/learning/courses") }
    Loaded(state) { r ->
        val list = r.list("courses")
        if (list.isEmpty()) EmptyState("No courses yet", "New courses are added regularly.", Icons.Default.School)
        else ListColumn {
            items(list) { c ->
                AppCard(onClick = { open = c }, padding = 0.dp) {
                    if (c.s("thumbnail_url").isNotBlank())
                        AsyncImage(c.s("thumbnail_url"), null, Modifier.fillMaxWidth().height(140.dp), contentScale = ContentScale.Crop)
                    Column(Modifier.padding(14.dp)) {
                        Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                            Pill(titleCase(c.s("category", default = "General")))
                            Pill(titleCase(c.s("level", default = "beginner")), Gold)
                            if (c.b("is_free")) Pill("Free", Success)
                        }
                        Spacer(Modifier.height(8.dp))
                        Text(c.s("title"), style = MaterialTheme.typography.titleMedium)
                        Text(c.s("description"), style = MaterialTheme.typography.bodySmall, maxLines = 2, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        Spacer(Modifier.height(6.dp))
                        Text("📚 ${c.i("lesson_count")} lessons · ⏱ ${c.i("duration_minutes")} min" + c.s("instructor").let { if (it.isBlank()) "" else " · $it" },
                            style = MaterialTheme.typography.labelMedium)
                        if (c.b("enrolled")) {
                            Spacer(Modifier.height(8.dp))
                            val p = c.d("progress").let { if (it > 1) it / 100 else it }
                            LinearProgressIndicator(progress = { p.toFloat() }, Modifier.fillMaxWidth().height(6.dp), color = Success)
                            Text(if (c.b("completed")) "Completed 🎓" else "${(p * 100).toInt()}% complete", style = MaterialTheme.typography.labelSmall)
                        }
                    }
                }
            }
        }
    }
    open?.let { c ->
        val nav = LocalNav.current
        val lessons = rememberLoad("lessons", c.s("id")) { Api.get("/api/learning/courses/${c.s("id")}/lessons") }
        var busy by remember { mutableStateOf(false) }
        FormSheet(c.s("title"), { open = null }) {
            Text(c.s("long_description", "description"), style = MaterialTheme.typography.bodyMedium)
            if (!c.b("enrolled")) PrimaryButton(if (c.b("is_free")) "Enroll for free" else "Enroll · KES ${c.d("price").toInt()}", loading = busy) {
                scope.launch {
                    busy = true
                    val res = Api.post("/api/learning/enroll", jsonOf("course_id" to farmIdOf(c.s("id"))))
                    busy = false
                    toast(ctx, if (res.ok) "Enrolled! 🎉" else res.error ?: "Failed")
                    if (res.ok) { open = null; key++ }
                }
            }
            Text("Lessons", style = MaterialTheme.typography.titleMedium)
            val ls = lessons.result?.list("lessons").orEmpty()
            if (lessons.loading) LoadingBox(Modifier.fillMaxWidth())
            ls.forEachIndexed { idx, l ->
                ListRow("${idx + 1}. ${l.s("title")}",
                    (if (l.i("page_count") > 0) "${l.i("page_count")} pages · " else "") +
                        l.s("summary", "description").ifBlank { if (l.i("duration_minutes") > 0) "${l.i("duration_minutes")} min" else "" },
                    leading = { IconTile(Icons.Default.MenuBook, GreenMid, 36.dp) },
                    onClick = { open = null; nav.go(Route.Lesson(l.s("id"))) })
            }
        }
    }
}

@Composable
private fun Forum(key: Int) {
    val nav = LocalNav.current
    val state = rememberLoad("forum", key) { Api.get("/api/learning/forum/topics") }
    Loaded(state) { r ->
        val list = r.list("topics")
        if (list.isEmpty()) EmptyState("No discussions yet", "Ask the first question!", Icons.Default.Forum)
        else ListColumn {
            items(list) { t ->
                ListRow(t.s("title"), "${t.s("author_name")} · ${timeAgo(t.s("created_at"))} · 💬 ${t.i("reply_count")}  👁 ${t.i("view_count")}",
                    leading = { Avatar(t.s("author_name"), 40.dp, Gold) },
                    trailing = { if (t.b("pinned")) Icon(Icons.Default.PushPin, "Pinned", tint = Gold) },
                    onClick = { nav.go(Route.ForumTopic(t.s("id"), t.s("title"))) })
            }
        }
    }
}

@Composable
private fun TopicForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var title by remember { mutableStateOf("") }
    var body by remember { mutableStateOf("") }
    var category by remember { mutableStateOf("general") }
    var busy by remember { mutableStateOf(false) }
    FormSheet("Ask the community", onDismiss) {
        Field(title, { title = it }, "Question title")
        Dropdown("Category", opts("general", "crops", "livestock", "poultry", "dairy", "pests", "markets", "finance", "equipment"), category, { category = it })
        Field(body, { body = it }, "Details", singleLine = false, minLines = 4)
        PrimaryButton("Post question", loading = busy, enabled = title.isNotBlank() && body.isNotBlank()) {
            scope.launch {
                busy = true
                val r = Api.post("/api/learning/forum/topics", jsonOf("title" to title.trim(), "body" to body.trim(), "category" to category))
                busy = false
                reportSave(ctx, r, "Question posted")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}

@Composable
fun ForumTopicScreen(route: Route.ForumTopic) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var key by remember { mutableIntStateOf(0) }
    val state = rememberLoad("topic", route.id, key) { Api.get("/api/learning/forum/topics/${route.id}") }
    var reply by remember { mutableStateOf("") }
    AppScaffold(route.title) { pad ->
        Column(Modifier.padding(pad).fillMaxSize().imePadding()) {
            Box(Modifier.weight(1f)) {
                Loaded(state) { r ->
                    val d = r.obj
                    val topic = d.obj("topic") ?: d
                    val replies = d.arr("replies").ifEmpty { topic.arr("replies") }
                    ListColumn {
                        item {
                            AppCard {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Avatar(topic.s("author_name"), 36.dp, Gold); Spacer(Modifier.width(10.dp))
                                    Column { Text(topic.s("author_name"), fontWeight = FontWeight.SemiBold); Text(timeAgo(topic.s("created_at")), style = MaterialTheme.typography.labelSmall) }
                                }
                                Spacer(Modifier.height(10.dp))
                                Text(topic.s("title"), style = MaterialTheme.typography.titleMedium)
                                Spacer(Modifier.height(6.dp))
                                Text(topic.s("body"))
                            }
                        }
                        item { Text("${replies.size} replies", style = MaterialTheme.typography.titleSmall) }
                        items(replies) { rep ->
                            AppCard(padding = 12.dp) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Avatar(rep.s("author_name"), 30.dp); Spacer(Modifier.width(8.dp))
                                    Text(rep.s("author_name"), fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                                    if (rep.b("is_expert", "expert")) Pill("Expert", Success)
                                    Text(timeAgo(rep.s("created_at")), style = MaterialTheme.typography.labelSmall)
                                }
                                Spacer(Modifier.height(6.dp))
                                Text(rep.s("body"))
                            }
                        }
                    }
                }
            }
            Row(Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface).navigationBarsPadding().padding(8.dp), verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(reply, { reply = it }, Modifier.weight(1f), placeholder = { Text("Write a reply…") }, shape = RoundedCornerShape(24.dp), maxLines = 4)
                IconButton(enabled = reply.isNotBlank(), onClick = {
                    scope.launch {
                        val res = Api.post("/api/learning/forum/topics/${route.id}/replies", jsonOf("body" to reply.trim()))
                        if (res.ok) { reply = ""; key++ } else toast(ctx, res.error ?: "Failed")
                    }
                }) { Icon(Icons.AutoMirrored.Filled.Send, "Send", tint = MaterialTheme.colorScheme.primary) }
            }
        }
    }
}

// ============================================================ AI assistant

private object AssistantMemory {
    val messages = mutableStateListOf<Pair<Boolean, String>>() // (fromUser, text)
    var sessionId: String? = null
}

@Composable
fun AssistantScreen() {
    val scope = rememberCoroutineScope()
    val msgs = AssistantMemory.messages
    var text by rememberSaveable { mutableStateOf("") }
    var thinking by remember { mutableStateOf(false) }
    val listState = rememberLazyListState()
    val suggestions = listOf("How do I control fall armyworm in maize?", "Best feed ration for dairy cows?",
        "When should I plant beans in Kenya?", "How can I improve my soil fertility?", "Signs of Newcastle disease in chickens")

    fun ask(q: String) {
        if (q.isBlank() || thinking) return
        msgs.add(true to q.trim())
        scope.launch {
            thinking = true
            listState.animateScrollToItem(msgs.size)
            val r = Api.post("/api/learning/chat", jsonOf("message" to q.trim(), "session_id" to AssistantMemory.sessionId))
            thinking = false
            if (r.ok) {
                AssistantMemory.sessionId = r.obj.s("session_id").ifBlank { AssistantMemory.sessionId }
                msgs.add(false to r.obj.s("reply", "message", default = "…"))
            } else msgs.add(false to "⚠️ ${r.error ?: "Couldn't reach the assistant."}")
            listState.animateScrollToItem(msgs.size)
        }
    }

    AppScaffold("Bantu AI", subtitle = "Your farming assistant", actions = {
        if (msgs.isNotEmpty()) androidx.compose.material3.TextButton(onClick = { msgs.clear(); AssistantMemory.sessionId = null }) { Text("New chat", color = Color.White) }
    }) { pad ->
        Column(Modifier.padding(pad).fillMaxSize().imePadding()) {
            LazyColumn(Modifier.weight(1f), state = listState, contentPadding = PaddingValues(16.dp), verticalArrangement = Arrangement.spacedBy(10.dp)) {
                if (msgs.isEmpty()) item {
                    Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxWidth().padding(top = 24.dp)) {
                        IconTile(Icons.Default.SmartToy, Gold, 72.dp)
                        Spacer(Modifier.height(12.dp))
                        Text("Habari! How can I help your farm today?", style = MaterialTheme.typography.titleMedium)
                        Spacer(Modifier.height(16.dp))
                        suggestions.forEach { s -> AssistChip(onClick = { ask(s) }, label = { Text(s) }) }
                    }
                }
                items(msgs.toList()) { (mine, t) ->
                    Row(Modifier.fillMaxWidth(), horizontalArrangement = if (mine) Arrangement.End else Arrangement.Start) {
                        Surface(color = if (mine) GreenDeep else MaterialTheme.colorScheme.surfaceContainerHigh,
                            contentColor = if (mine) Color.White else MaterialTheme.colorScheme.onSurface,
                            shape = RoundedCornerShape(18.dp), modifier = Modifier.widthIn(max = 320.dp)) {
                            Text(t.replace("**", ""), Modifier.padding(12.dp))
                        }
                    }
                }
                if (thinking) item { Text("Bantu AI is thinking…", color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall) }
            }
            Row(Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface).navigationBarsPadding().padding(8.dp), verticalAlignment = Alignment.CenterVertically) {
                OutlinedTextField(text, { text = it }, Modifier.weight(1f), placeholder = { Text("Ask anything about farming…") },
                    shape = RoundedCornerShape(24.dp), maxLines = 5)
                IconButton(enabled = text.isNotBlank() && !thinking, onClick = { val q = text; text = ""; ask(q) }) {
                    Icon(Icons.AutoMirrored.Filled.Send, "Send", tint = MaterialTheme.colorScheme.primary, modifier = Modifier.size(28.dp))
                }
            }
        }
    }
}

// ============================================================ lesson reader

/**
 * Paged, evidence-based lesson reader.
 *
 * One page at a time with a citation list at the end of the lesson, so every
 * claim can be traced to a published source.
 */
@Composable
fun LessonScreen(route: Route.Lesson) {
    val ctx = LocalContext.current
    val nav = LocalNav.current
    val scope = rememberCoroutineScope()
    val state = rememberLoad("lesson", route.id) { Api.get("/api/learning/lessons/${route.id}") }
    var page by remember(route.id) { mutableIntStateOf(0) }

    AppScaffold("Lesson", subtitle = "Evidence-based course material") { pad ->
        Loaded(state) { r ->
            val l = r.obj ?: JSONObject()
            val pages = l.arr("pages")
            val refs = l.arr("references")
            val current = pages.getOrNull(page)
            val last = pages.isNotEmpty() && page >= pages.lastIndex

            Column(Modifier.padding(pad).fillMaxSize()) {
                Column(
                    Modifier.weight(1f).verticalScroll(rememberScrollState()).padding(16.dp),
                ) {
                    Text(
                        titleCase(l.obj("course").s("title", default = "Course")),
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                    Text(l.s("title"), style = MaterialTheme.typography.titleLarge)
                    Spacer(Modifier.height(4.dp))
                    Text(
                        "Page ${page + 1} of ${pages.size} · ${l.i("duration_minutes")} min",
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                    Spacer(Modifier.height(14.dp))

                    if (current == null) {
                        EmptyState("No content yet", "This lesson has not been written yet.")
                    } else {
                        Text(current.s("title"), style = MaterialTheme.typography.titleMedium, fontWeight = FontWeight.SemiBold)
                        Spacer(Modifier.height(8.dp))
                        Text(current.s("body"), style = MaterialTheme.typography.bodyMedium, lineHeight = 24.sp)
                    }

                    if (last && refs.isNotEmpty()) {
                        Spacer(Modifier.height(22.dp))
                        SectionTitle("References")
                        refs.forEach { x ->
                            val url = x.s("url")
                            Column(Modifier.padding(vertical = 6.dp)) {
                                Text(
                                    "${x.s("authors")}${if (x.s("authors").isBlank()) "" else " "}(${x.s("year", default = "n.d.")}). " +
                                        "${x.s("title")}. ${x.s("publisher")}",
                                    style = MaterialTheme.typography.labelMedium,
                                )
                                if (url.isNotBlank()) {
                                    Text(
                                        url,
                                        style = MaterialTheme.typography.labelSmall,
                                        color = MaterialTheme.colorScheme.primary,
                                        modifier = Modifier.clickable {
                                            runCatching { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
                                        },
                                    )
                                }
                            }
                        }
                    }

                    if (last && !l.b("completed") && l.b("enrolled")) {
                        Spacer(Modifier.height(18.dp))
                        PrimaryButton("Mark lesson complete") {
                            scope.launch {
                                val res = Api.post(
                                    "/api/learning/progress",
                                    jsonOf(
                                        "course_id" to l.obj("course").s("id").toIntOrNull(),
                                        "lesson_id" to route.id.toIntOrNull(),
                                        "completed" to true,
                                    ),
                                )
                                toast(ctx, if (res.ok) "Lesson completed" else res.error ?: "Failed")
                                if (res.ok) state.load()
                            }
                        }
                    }

                    Spacer(Modifier.height(20.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        val prev = l.obj("prev")
                        val next = l.obj("next")
                        if (prev != null) {
                            OutlinedButton(
                                onClick = { page = 0; nav.go(Route.Lesson(prev.s("id"))) },
                                modifier = Modifier.weight(1f),
                            ) { Text("Previous lesson") }
                        }
                        if (next != null) {
                            OutlinedButton(
                                onClick = { page = 0; nav.go(Route.Lesson(next.s("id"))) },
                                modifier = Modifier.weight(1f),
                            ) { Text("Next lesson") }
                        }
                    }
                    Spacer(Modifier.height(16.dp))
                }

                Row(
                    Modifier.fillMaxWidth().background(MaterialTheme.colorScheme.surface)
                        .navigationBarsPadding().padding(12.dp),
                    horizontalArrangement = Arrangement.spacedBy(10.dp),
                ) {
                    OutlinedButton(
                        onClick = { if (page > 0) page-- },
                        enabled = page > 0,
                        modifier = Modifier.weight(1f),
                    ) { Text("← Previous") }
                    PrimaryButton(
                        "Next →",
                        Modifier.weight(1f),
                        enabled = page < pages.lastIndex,
                    ) { page++ }
                }
            }
        }
    }
}
