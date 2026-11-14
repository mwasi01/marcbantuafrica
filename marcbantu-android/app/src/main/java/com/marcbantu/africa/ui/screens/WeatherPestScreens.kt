package com.marcbantu.africa.ui.screens

import android.Manifest
import android.graphics.Bitmap
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.PickVisualMediaRequest
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Image
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.heightIn
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.BugReport
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Image
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Warning
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.LinearProgressIndicator
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.asImageBitmap
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.ApiResult
import com.marcbantu.africa.data.FarmStore
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.data.todayIso
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.io.ByteArrayOutputStream
import java.text.SimpleDateFormat
import java.util.Locale

// ============================================================ weather

@Composable
fun WeatherScreen() {
    val ctx = LocalContext.current
    var granted by remember { mutableIntStateOf(0) }
    val perm = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { granted++ }
    LaunchedEffect(Unit) { perm.launch(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION, Manifest.permission.ACCESS_FINE_LOCATION)) }
    val coords: () -> Map<String, Any?> = {
        val loc = lastKnownLocation(ctx)
        val farm = FarmStore.selected
        when {
            loc != null -> mapOf("lat" to loc.latitude, "lon" to loc.longitude)
            farm != null && farm.d("latitude") != 0.0 -> mapOf("lat" to farm.d("latitude"), "lon" to farm.d("longitude"), "location_name" to farm.s("name"))
            else -> emptyMap()
        }
    }
    val state = rememberLoad("weather", granted) { Api.get("/api/weather", coords() + ("days" to 7)) }
    val alerts = rememberLoad("walerts", granted) { Api.get("/api/weather/alerts", coords()) }

    AppScaffold("Weather & advice") { pad ->
        Box(Modifier.padding(pad)) {
            Loaded(state) { r ->
                val w = r.obj
                val cur = w.obj("current")
                ListColumn {
                    item {
                        Box(Modifier.fillMaxWidth().clip(RoundedCornerShape(24.dp))
                            .background(androidx.compose.ui.graphics.Brush.linearGradient(listOf(GreenDeep, GreenMid))).padding(20.dp)) {
                            Column {
                                Text("📍 " + w.obj("location").s("name", default = "Your location"), color = Gold, style = MaterialTheme.typography.labelLarge)
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Text("${cur.d("temperature").toInt()}°", color = androidx.compose.ui.graphics.Color.White,
                                        style = MaterialTheme.typography.displayLarge, fontWeight = FontWeight.Bold)
                                    Spacer(Modifier.width(12.dp))
                                    Text(weatherEmoji(cur.s("icon", "condition")), style = MaterialTheme.typography.displayMedium)
                                }
                                Text(cur.s("condition"), color = androidx.compose.ui.graphics.Color.White, style = MaterialTheme.typography.titleMedium)
                                Spacer(Modifier.height(8.dp))
                                Text("💧 Humidity ${cur.i("humidity")}%   🌬️ Wind ${cur.d("wind_speed").toInt()} km/h",
                                    color = androidx.compose.ui.graphics.Color.White.copy(alpha = .85f))
                            }
                        }
                    }
                    val warnings = alerts.result?.obj.arr("warnings")
                    items(warnings) { a ->
                        ListRow(a.s("title"), a.s("message"), leading = { IconTile(Icons.Default.Warning, if (a.s("severity") == "high") Danger else Gold) })
                    }
                    val advice = w.arr("advice")
                    if (advice.isNotEmpty()) item { SectionTitle("Farm advice for this week") }
                    items(advice) { a ->
                        ListRow(titleCase(a.s("type")), a.s("message"),
                            leading = { Text(when (a.s("type")) { "spraying" -> "🧴"; "harvesting" -> "🌾"; "irrigation" -> "💦"; "disease" -> "🦠"; "livestock" -> "🐄"; else -> "💡" },
                                style = MaterialTheme.typography.headlineSmall) },
                            trailing = { Pill(titleCase(a.s("priority")), priorityColor(a.s("priority"))) })
                    }
                    item { SectionTitle("7-day forecast") }
                    items(w.arr("daily")) { day ->
                        AppCard(padding = 12.dp) {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(dayName(day.s("date")), Modifier.width(90.dp), fontWeight = FontWeight.SemiBold)
                                Text(weatherEmoji(day.s("icon", "condition")), style = MaterialTheme.typography.titleLarge)
                                Spacer(Modifier.width(8.dp))
                                Column(Modifier.weight(1f)) {
                                    Text(day.s("condition"), style = MaterialTheme.typography.bodySmall)
                                    if (day.d("precipitation") > 0) Text("🌧 ${String.format("%.1f", day.d("precipitation"))} mm", style = MaterialTheme.typography.labelSmall, color = Info)
                                }
                                Text("${day.d("temp_max").toInt()}° / ${day.d("temp_min").toInt()}°", fontWeight = FontWeight.Bold)
                            }
                        }
                    }
                }
            }
        }
    }
}

private fun dayName(iso: String): String = runCatching {
    val d = SimpleDateFormat("yyyy-MM-dd", Locale.US).parse(iso)!!
    if (iso == todayIso()) "Today" else SimpleDateFormat("EEE d", Locale.US).format(d)
}.getOrDefault(iso)

// ============================================================ pest

@Composable
fun PestScreen() {
    var tab by remember { mutableIntStateOf(0) }
    var scouting by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    AppScaffold("Pests & diseases", fab = {
        if (tab == 2 && FarmStore.farms.isNotEmpty()) ExtendedFloatingActionButton(onClick = { scouting = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Report sighting") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            TabRow(selectedTabIndex = tab, containerColor = MaterialTheme.colorScheme.surface) {
                listOf("Diagnose", "Library", "Scouting").forEachIndexed { i, l -> Tab(tab == i, { tab = i }, text = { Text(l) }) }
            }
            when (tab) {
                0 -> Diagnose()
                1 -> Library()
                else -> Scouting(key)
            }
        }
    }
    if (scouting) ScoutForm({ scouting = false }) { key++ }
}

@Composable
private fun Diagnose() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var crop by remember { mutableStateOf("") }
    var symptoms by remember { mutableStateOf("") }
    var photo by remember { mutableStateOf<Uri?>(null) }
    var bitmap by remember { mutableStateOf<Bitmap?>(null) }
    var busy by remember { mutableStateOf(false) }
    var result by remember { mutableStateOf<ApiResult?>(null) }
    val camera = rememberLauncherForActivityResult(ActivityResultContracts.TakePicturePreview()) { if (it != null) { bitmap = it; photo = null } }
    val gallery = rememberLauncherForActivityResult(ActivityResultContracts.PickVisualMedia()) { if (it != null) { photo = it; bitmap = null } }

    ScrollColumn {
        AppCard {
            Text("🔍 Crop doctor", style = MaterialTheme.typography.titleMedium)
            Text("Describe what you see. Add a photo so an expert can follow up.", color = MaterialTheme.colorScheme.onSurfaceVariant,
                style = MaterialTheme.typography.bodySmall)
        }
        Field(crop, { crop = it }, "Crop (e.g. maize, tomato, beans)")
        Field(symptoms, { symptoms = it }, "Symptoms (e.g. yellow leaves, holes, wilting)", singleLine = false, minLines = 3)
        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
            OutlinedButton(onClick = { camera.launch(null) }, Modifier.weight(1f)) { Icon(Icons.Default.CameraAlt, null); Spacer(Modifier.width(6.dp)); Text("Camera") }
            OutlinedButton(onClick = { gallery.launch(PickVisualMediaRequest(ActivityResultContracts.PickVisualMedia.ImageOnly)) }, Modifier.weight(1f)) {
                Icon(Icons.Default.Image, null); Spacer(Modifier.width(6.dp)); Text("Gallery")
            }
        }
        bitmap?.let { Image(it.asImageBitmap(), null, Modifier.fillMaxWidth().heightIn(max = 240.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop) }
        photo?.let { AsyncImage(it, null, Modifier.fillMaxWidth().heightIn(max = 240.dp).clip(RoundedCornerShape(12.dp)), contentScale = ContentScale.Crop) }
        PrimaryButton("Diagnose", loading = busy, enabled = symptoms.isNotBlank() || crop.isNotBlank()) {
            scope.launch {
                busy = true
                var url: String? = null
                val bmp = bitmap
                val up = when {
                    photo != null -> Api.upload(photo!!, mapOf("entity" to "pest"))
                    bmp != null -> Api.uploadBytes(ByteArrayOutputStream().also { bmp.compress(Bitmap.CompressFormat.JPEG, 90, it) }.toByteArray(),
                        "pest-${System.currentTimeMillis()}.jpg", "image/jpeg", mapOf("entity" to "pest"))
                    else -> null
                }
                if (up != null && up.ok) url = up.obj.s("url")
                result = Api.post("/api/pest/diagnose", jsonOf("crop" to crop.trim(), "symptoms" to symptoms.trim(), "photo_url" to url,
                    "farm_id" to FarmStore.selected?.s("id")?.let { farmIdOf(it) }))
                busy = false
                if (result?.ok == false) toast(ctx, result?.error ?: "Failed")
            }
        }
        result?.obj?.let { d ->
            val diag = d.obj("diagnosis")
            if (diag == null) AppCard { Text(d.s("message", default = "No match found. Try describing the symptoms differently or ask the AI assistant.")) }
            else {
                PestResult(diag, primary = true)
                d.arr("alternatives").forEach { PestResult(it, primary = false) }
                Text(d.s("disclaimer"), style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
    }
}

@Composable
private fun PestResult(p: JSONObject, primary: Boolean) {
    AppCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconTile(Icons.Default.BugReport, if (primary) Danger else Gold)
            Spacer(Modifier.width(12.dp))
            Column(Modifier.weight(1f)) {
                Text((if (primary) "Most likely: " else "Possibly: ") + p.s("pest_name", "name"), style = MaterialTheme.typography.titleMedium)
                Text(p.s("scientific_name"), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
        }
        val conf = p.d("confidence").let { if (it > 1) it / 100 else it }
        if (conf > 0) {
            Spacer(Modifier.height(8.dp))
            Text("Confidence ${(conf * 100).toInt()}%", style = MaterialTheme.typography.labelMedium)
            LinearProgressIndicator(progress = { conf.toFloat() }, Modifier.fillMaxWidth().height(6.dp), color = if (conf > .6) Success else Gold)
        }
        if (primary) PestDetails(p)
    }
}

@Composable
private fun PestDetails(p: JSONObject) {
    listOf("Symptoms" to p.s("symptoms"), "Causes" to p.s("causes"), "Organic treatment 🌿" to p.s("treatment_organic"),
        "Chemical treatment 🧪" to p.s("treatment_chemical"), "Prevention 🛡️" to p.s("prevention")).filter { it.second.isNotBlank() }.forEach { (k, v) ->
        HorizontalDivider(Modifier.padding(vertical = 8.dp))
        Text(k, fontWeight = FontWeight.SemiBold)
        Text(v, style = MaterialTheme.typography.bodyMedium)
    }
}

@Composable
private fun Library() {
    var q by remember { mutableStateOf("") }
    var query by remember { mutableStateOf("") }
    var open by remember { mutableStateOf<String?>(null) }
    LaunchedEffect(q) { kotlinx.coroutines.delay(450); query = q.trim() }
    val state = rememberLoad("lib", query) { Api.get("/api/pest/library", mapOf("q" to query)) }
    Column {
        Field(q, { q = it }, "Search pests, diseases or crops", Modifier.fillMaxWidth().padding(16.dp, 12.dp, 16.dp, 0.dp), leading = Icons.Default.Search)
        Loaded(state) { r ->
            val list = r.list()
            if (list.isEmpty()) EmptyState("Nothing found", "Try a different search.")
            else ListColumn {
                items(list) { p ->
                    AppCard(onClick = { open = if (open == p.s("id")) null else p.s("id") }) {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            if (p.s("image_url").isNotBlank()) AsyncImage(p.s("image_url"), null, Modifier.width(52.dp).height(52.dp).clip(RoundedCornerShape(10.dp)), contentScale = ContentScale.Crop)
                            else IconTile(Icons.Default.BugReport, GreenMid, 52.dp)
                            Spacer(Modifier.width(12.dp))
                            Column(Modifier.weight(1f)) {
                                Text(p.s("name"), style = MaterialTheme.typography.titleSmall)
                                Text(p.s("affected_crops").replace("[", "").replace("]", "").replace("\"", ""), style = MaterialTheme.typography.bodySmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 1)
                            }
                            Pill(titleCase(p.s("type")))
                        }
                        if (open == p.s("id")) PestDetails(p)
                    }
                }
            }
        }
    }
}

@Composable
private fun Scouting(key: Int) {
    val state = rememberLoad("scout", key) { Api.get("/api/pest/scouting") }
    Loaded(state) { r ->
        val list = r.list()
        if (list.isEmpty()) EmptyState("No scouting reports", "Record pest sightings to track outbreaks on your farm.", Icons.Default.BugReport)
        else ListColumn {
            items(list) { s ->
                ListRow(s.s("pest_name"), listOf(s.s("farm_name"), s.s("plot_name"), shortDate(s.s("scout_date")),
                    if (s.d("affected_area_pct") > 0) "${s.d("affected_area_pct").toInt()}% affected" else "").filter { it.isNotBlank() }.joinToString(" · "),
                    leading = { IconTile(Icons.Default.BugReport, priorityColor(s.s("severity"))) },
                    trailing = { Pill(titleCase(s.s("severity")), priorityColor(s.s("severity"))) })
            }
        }
    }
}

@Composable
private fun ScoutForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var farm by remember { mutableStateOf(FarmStore.selected?.s("id").orEmpty()) }
    var pest by remember { mutableStateOf("") }
    var type by remember { mutableStateOf("insect") }
    var severity by remember { mutableStateOf("low") }
    var area by remember { mutableStateOf("") }
    var symptoms by remember { mutableStateOf("") }
    var date by remember { mutableStateOf(todayIso()) }
    var busy by remember { mutableStateOf(false) }
    FormSheet("Report pest sighting", onDismiss) {
        Dropdown("Farm", FarmStore.options, farm, { farm = it })
        Field(pest, { pest = it }, "Pest / disease name (e.g. Fall armyworm)")
        Dropdown("Type", opts("insect", "fungus", "bacteria", "virus", "weed", "rodent", "bird", "nematode", "other"), type, { type = it })
        Dropdown("Severity", opts("low", "medium", "high", "critical"), severity, { severity = it })
        Field(area, { area = it }, "Area affected (%)", keyboard = KeyboardType.Number)
        Field(symptoms, { symptoms = it }, "What did you see?", singleLine = false, minLines = 2)
        DateField(date, { date = it }, "Date")
        PrimaryButton("Save report", loading = busy, enabled = farm.isNotBlank() && pest.isNotBlank()) {
            scope.launch {
                busy = true
                val r = Api.postOrQueue("/api/pest/scouting", jsonOf("farm_id" to farmIdOf(farm), "pest_name" to pest.trim(), "pest_type" to type,
                    "severity" to severity, "affected_area_pct" to area.toDoubleOrNull(), "symptoms" to symptoms.trim(), "scout_date" to date))
                busy = false
                reportSave(ctx, r, "Report saved")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}
