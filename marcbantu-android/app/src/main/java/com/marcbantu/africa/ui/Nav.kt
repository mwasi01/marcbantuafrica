package com.marcbantu.africa.ui

import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.staticCompositionLocalOf

/** All destinations in the app. */
sealed interface Route {
    // Bottom-bar tabs
    data object Home : Route
    data object Feed : Route
    data object Market : Route
    data object Messages : Route
    data object More : Route

    // Detail screens
    data class Chat(val conversationId: String, val name: String, val otherId: String = "") : Route
    data object NewChat : Route
    data class Post(val id: String) : Route
    data object NewPost : Route
    data object Farms : Route
    data object FarmMap : Route
    data object DroneMissions : Route
    data object FieldPlanner : Route
    data object Records : Route
    data object Finance : Route
    data object Weather : Route
    data object Pest : Route
    data object Tasks : Route
    data object Learning : Route
    data object Assistant : Route
    data class ForumTopic(val id: String, val title: String) : Route
    data class Lesson(val id: String) : Route
    data object Videos : Route
    data class VideoPlayer(val id: String) : Route
    data object Notifications : Route
    data object Profile : Route
    data object Decisions : Route
    data object Settings : Route
    data object Logs : Route
    data object Wallet : Route
}

val TABS = listOf(Route.Home, Route.Feed, Route.Market, Route.Messages, Route.More)

/** Minimal back-stack navigator – no extra dependency, survives recomposition. */
class Navigator {
    val stack = mutableStateListOf<Route>(Route.Home)
    val current: Route get() = stack.last()
    val currentTab: Route get() = stack.lastOrNull { it in TABS } ?: Route.Home

    fun go(route: Route) {
        if (route in TABS) switchTab(route) else stack.add(route)
    }

    fun switchTab(tab: Route) {
        stack.clear()
        stack.add(Route.Home)
        if (tab != Route.Home) stack.add(tab)
    }

    /** @return false when there is nothing left to pop (let the system close the app). */
    fun back(): Boolean {
        if (stack.size <= 1) return false
        stack.removeAt(stack.lastIndex)
        return true
    }

    fun reset() {
        stack.clear(); stack.add(Route.Home)
    }
}

val LocalNav = staticCompositionLocalOf<Navigator> { error("Navigator not provided") }
