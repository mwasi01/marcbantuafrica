package com.marcbantu.africa.data

import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.setValue
import org.json.JSONObject

/** Caches the farmer's farms; most write endpoints need a `farm_id`. */
object FarmStore {
    var farms by mutableStateOf<List<JSONObject>>(emptyList())
        private set
    var loaded by mutableStateOf(false)
        private set
    var selectedId by mutableStateOf("")

    val selected: JSONObject? get() = farms.firstOrNull { it.s("id") == selectedId } ?: farms.firstOrNull()
    val options: List<Pair<String, String>>
        get() = farms.map { it.s("id") to it.s("name", default = "Farm " + it.s("id")) }

    suspend fun refresh(): ApiResult {
        val r = Api.get("/api/farms")
        if (r.ok) {
            farms = r.list("farms")
            loaded = true
            if (farms.none { it.s("id") == selectedId }) selectedId = farms.firstOrNull()?.s("id").orEmpty()
        }
        return r
    }

    suspend fun ensure() {
        if (!loaded) refresh()
    }

    fun clear() {
        farms = emptyList(); loaded = false; selectedId = ""
    }
}
