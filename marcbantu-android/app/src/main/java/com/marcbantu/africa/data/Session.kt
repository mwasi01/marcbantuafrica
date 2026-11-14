package com.marcbantu.africa.data

import android.content.Context
import android.content.SharedPreferences
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONObject

/** Persistent login session + user preferences (token, farmer profile, theme). */
object Session {
    private const val PREFS = "marcbantu_session"
    private lateinit var prefs: SharedPreferences

    var token by mutableStateOf<String?>(null)
        private set
    var user by mutableStateOf<JSONObject?>(null)
        private set
    /** "system" | "light" | "dark" */
    var themeMode by mutableStateOf("system")
        private set

    fun init(ctx: Context) {
        prefs = ctx.getSharedPreferences(PREFS, Context.MODE_PRIVATE)
        token = prefs.getString("token", null)
        user = prefs.getString("user", null)?.let { runCatching { JSONObject(it) }.getOrNull() }
        themeMode = prefs.getString("theme", "system") ?: "system"
    }

    val isLoggedIn get() = !token.isNullOrBlank()
    val userId: String get() = user?.optString("id").orEmpty()
    val firstName: String
        get() = user?.optString("full_name").orEmpty().trim().split(" ").firstOrNull().orEmpty()
            .ifBlank { "Farmer" }

    fun signIn(newToken: String, farmer: JSONObject?) {
        token = newToken
        prefs.edit().putString("token", newToken).apply()
        if (farmer != null) updateUser(farmer)
    }

    fun updateUser(farmer: JSONObject) {
        user = farmer
        prefs.edit().putString("user", farmer.toString()).apply()
    }

    fun setTheme(mode: String) {
        themeMode = mode
        prefs.edit().putString("theme", mode).apply()
    }

    fun signOut() {
        token = null
        user = null
        prefs.edit().remove("token").remove("user").apply()
    }
}
