package com.marcbantu.africa.ui

import androidx.activity.compose.BackHandler
import androidx.compose.animation.AnimatedContent
import androidx.compose.animation.fadeIn
import androidx.compose.animation.fadeOut
import androidx.compose.animation.togetherWith
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.padding
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Apps
import androidx.compose.material.icons.filled.Chat
import androidx.compose.material.icons.filled.DynamicFeed
import androidx.compose.material.icons.filled.Home
import androidx.compose.material.icons.filled.Storefront
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.NavigationBar
import androidx.compose.material3.NavigationBarItem
import androidx.compose.material3.NavigationBarItemDefaults
import androidx.compose.material3.Scaffold
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.CompositionLocalProvider
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.setValue
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.FarmStore
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.ui.screens.*
import kotlinx.coroutines.delay

/** Unread counters shown as badges (polled while the app is open). */
object Badges {
    var messages by mutableIntStateOf(0)
    var notifications by mutableIntStateOf(0)

    suspend fun refresh() {
        Api.get("/api/messages/unread-count", cache = false).obj?.let { messages = it.i("unread_count") }
        Api.get("/api/notifications/unread-count", cache = false).obj?.let { notifications = it.i("unread_count") }
    }
}

@Composable
fun AppRoot() {
    val nav = remember { Navigator() }

    LaunchedEffect(Unit) {
        Api.onUnauthorized = {
            Session.signOut(); FarmStore.clear(); Api.clearCache()
        }
    }

    if (!Session.isLoggedIn) {
        AuthScreen(onAuthed = { nav.reset() })
        return
    }

    LaunchedEffect(Session.token) {
        FarmStore.ensure()
        Api.flushQueue()
        while (true) {
            Badges.refresh()
            delay(30_000)
        }
    }

    // Incoming calls: the caller creates a ringing call server-side; this
    // poll opens the call screen once. CallActivity.active prevents a second
    // launch while a call is already on screen.
    val appCtx = androidx.compose.ui.platform.LocalContext.current
    LaunchedEffect(Session.token) {
        while (true) {
            if (!CallActivity.active) {
                val res = Api.get("/api/calls/incoming", cache = false)
                val call = res.obj?.obj("call")
                if (call != null && call.s("status") == "ringing" && call.i("id") > 0) {
                    ActivityLog.d("call", "incoming call ${call.i("id")} from ${call.i("caller_id")}")
                    CallActivity.launch(
                        appCtx,
                        call.i("id"),
                        call.i("caller_id"),
                        call.s("caller_name", default = "Farmer"),
                        false,
                        call.s("call_type") == "video",
                    )
                }
            }
            delay(10_000)
        }
    }

    CompositionLocalProvider(LocalNav provides nav) {
        BackHandler(enabled = nav.stack.size > 1) { nav.back() }
        val current = nav.current
        val isTab = current in TABS
        Scaffold(
            bottomBar = { if (isTab) BottomBar(nav) },
            containerColor = MaterialTheme.colorScheme.background,
        ) { pad ->
            Column(Modifier.fillMaxSize().padding(bottom = if (isTab) pad.calculateBottomPadding() else 0.dp)) {
                SyncBanner()
                AnimatedContent(targetState = current, transitionSpec = { fadeIn() togetherWith fadeOut() }, label = "nav") { route ->
                    Box(Modifier.fillMaxSize()) { Screen(route) }
                }
            }
        }
    }
}

@Composable
private fun Screen(route: Route) {
    when (route) {
        Route.Home -> HomeScreen()
        Route.Feed -> FeedScreen()
        Route.Market -> MarketScreen()
        Route.Messages -> ConversationsScreen()
        Route.More -> MoreScreen()
        is Route.Chat -> ChatScreen(route)
        Route.NewChat -> NewChatScreen()
        is Route.Post -> PostScreen(route.id)
        Route.NewPost -> NewPostScreen()
        Route.Farms -> FarmsScreen()
        Route.Records -> RecordsScreen()
        Route.Finance -> FinanceScreen()
        Route.Weather -> WeatherScreen()
        Route.Pest -> PestScreen()
        Route.Tasks -> TasksScreen()
        Route.Learning -> LearningScreen()
        Route.Assistant -> AssistantScreen()
        is Route.ForumTopic -> ForumTopicScreen(route)
        is Route.Lesson -> LessonScreen(route)
        Route.Videos -> VideosScreen()
        is Route.VideoPlayer -> VideoPlayerScreen(route.id)
        Route.Notifications -> NotificationsScreen()
        Route.Profile -> ProfileScreen()
        Route.Decisions -> DecisionsScreen()
        Route.Settings -> SettingsScreen()
        Route.Logs -> ActivityLogScreen()
        Route.Wallet -> WalletScreen()
    }
}

private data class Tab(val route: Route, val label: String, val icon: ImageVector)

@Composable
private fun BottomBar(nav: Navigator) {
    val tabs = listOf(
        Tab(Route.Home, "Home", Icons.Default.Home),
        Tab(Route.Feed, "Feed", Icons.Default.DynamicFeed),
        Tab(Route.Market, "Market", Icons.Default.Storefront),
        Tab(Route.Messages, "Messages", Icons.Default.Chat),
        Tab(Route.More, "More", Icons.Default.Apps),
    )
    NavigationBar(containerColor = MaterialTheme.colorScheme.surface) {
        tabs.forEach { t ->
            NavigationBarItem(
                selected = nav.currentTab == t.route,
                onClick = { nav.switchTab(t.route) },
                icon = {
                    val count = if (t.route == Route.Messages) Badges.messages else 0
                    BadgedBox(badge = { if (count > 0) Badge { Text(if (count > 99) "99+" else "$count") } }) {
                        Icon(t.icon, t.label)
                    }
                },
                label = { Text(t.label) },
                colors = NavigationBarItemDefaults.colors(
                    indicatorColor = MaterialTheme.colorScheme.secondaryContainer,
                    selectedIconColor = MaterialTheme.colorScheme.primary,
                ),
            )
        }
    }
}
