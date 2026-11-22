package com.marcbantu.africa.ui.screens

import android.graphics.BitmapFactory
import android.content.Intent
import android.net.Uri
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.PaddingValues
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.lazy.LazyColumn
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Agriculture
import androidx.compose.material.icons.filled.CameraAlt
import androidx.compose.material.icons.filled.Flight
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material3.CircularProgressIndicator
import androidx.compose.material3.AlertDialog
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Text
import androidx.compose.material3.TextButton
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.collectAsState
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.layout.ContentScale
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import coil.compose.AsyncImage
import com.marcbantu.africa.BuildConfig
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.data.todayIso
import com.marcbantu.africa.drone.DjiSdkRuntime
import com.marcbantu.africa.drone.DjiTelemetryState
import com.marcbantu.africa.tractor.IsobusPgn
import com.marcbantu.africa.ui.AppCard
import com.marcbantu.africa.ui.AppScaffold
import com.marcbantu.africa.ui.DateField
import com.marcbantu.africa.ui.Dropdown
import com.marcbantu.africa.ui.Field
import com.marcbantu.africa.ui.FormSheet
import com.marcbantu.africa.ui.IconTile
import com.marcbantu.africa.ui.LocalNav
import com.marcbantu.africa.ui.PrimaryButton
import com.marcbantu.africa.ui.Route
import com.marcbantu.africa.ui.Success
import com.marcbantu.africa.ui.TextMuted
import com.marcbantu.africa.ui.toast
import kotlinx.coroutines.Dispatchers
import kotlinx.coroutines.launch
import kotlinx.coroutines.withContext
import org.json.JSONArray
import org.json.JSONObject

private suspend fun analyzeRgbPhoto(context: android.content.Context, uri: Uri): JSONObject? =
    withContext(Dispatchers.IO) {
        val bounds = BitmapFactory.Options().apply { inJustDecodeBounds = true }
        context.contentResolver.openInputStream(uri)?.use { BitmapFactory.decodeStream(it, null, bounds) }
        if (bounds.outWidth <= 0 || bounds.outHeight <= 0) return@withContext null
        val maxDimension = maxOf(bounds.outWidth, bounds.outHeight)
        val sampleSize = Integer.highestOneBit((maxDimension / 256).coerceAtLeast(1))
        val options = BitmapFactory.Options().apply { inSampleSize = sampleSize }
        val bitmap = context.contentResolver.openInputStream(uri)?.use {
            BitmapFactory.decodeStream(it, null, options)
        } ?: return@withContext null
        try {
            var total = 0.0
            var green = 0
            var samples = 0
            for (y in 0 until bitmap.height) {
                for (x in 0 until bitmap.width) {
                    val pixel = bitmap.getPixel(x, y)
                    val red = android.graphics.Color.red(pixel).toDouble()
                    val g = android.graphics.Color.green(pixel).toDouble()
                    val blue = android.graphics.Color.blue(pixel).toDouble()
                    val denominator = g + red - blue
                    if (denominator <= 0.0) continue
                    total += ((g - red) / denominator).coerceIn(-1.0, 1.0)
                    if (g > red * 1.08 && g > blue * 1.08) green++
                    samples++
                }
            }
            if (samples == 0) null else JSONObject()
                .put("method", "vari_rgb_v1")
                .put("mean_vari", total / samples)
                .put("green_fraction", green.toDouble() / samples)
                .put("sample_count", samples)
        } finally {
            bitmap.recycle()
        }
    }

@Composable
fun DroneMissionsScreen() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var farms by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var plots by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var missions by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var farmId by remember { mutableStateOf("") }
    var plotId by remember { mutableStateOf("") }
    var missionName by remember { mutableStateOf("") }
    var flownAt by remember { mutableStateOf(todayIso()) }
    var areaHa by remember { mutableStateOf("") }
    var altitudeM by remember { mutableStateOf("") }
    var overlapPct by remember { mutableStateOf("75") }
    var platform by remember { mutableStateOf("manual") }
    var notes by remember { mutableStateOf("") }
    var loading by remember { mutableStateOf(true) }
    var farmLoadFailed by remember { mutableStateOf(false) }
    var saving by remember { mutableStateOf(false) }
    var plotsLoading by remember { mutableStateOf(false) }
    var uploadMission by remember { mutableStateOf<JSONObject?>(null) }
    var uploadingMissionId by remember { mutableStateOf("") }
    var status by remember { mutableStateOf("") }
    var statusError by remember { mutableStateOf(false) }
    var pendingPlan by remember { mutableStateOf<String?>(null) }
    var premiumAgriTech by remember { mutableStateOf(false) }
    var premiumAccessError by remember { mutableStateOf("") }

    val planExporter = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/json")) { uri ->
        val content = pendingPlan
        pendingPlan = null
        if (uri != null && content != null) {
            scope.launch {
                try {
                    val written = withContext(Dispatchers.IO) {
                        context.contentResolver.openOutputStream(uri)?.use { stream ->
                            stream.write(content.toByteArray(Charsets.UTF_8))
                            true
                        } ?: false
                    }
                    status = if (written) "Non-executable planning brief exported." else "Could not write the planning brief."
                    statusError = !written
                } catch (e: Exception) {
                    status = "Planning brief export failed: ${e.message ?: "storage error"}"
                    statusError = true
                }
            }
        }
    }

    suspend fun refreshMissions() {
        val result = Api.get("/api/drone/missions", cache = false)
        if (result.ok) {
            missions = result.list()
            statusError = false
            if (missions.isEmpty()) status = "No missions yet. Record a flight and add its photos."
        } else {
            status = result.error ?: "Could not load drone missions."
            statusError = true
        }
    }

    val photoPicker = rememberLauncherForActivityResult(ActivityResultContracts.GetMultipleContents()) { uris ->
        val target = uploadMission
        if (target != null && uris.isNotEmpty()) {
            scope.launch {
                val targetId = target.i("id").toString()
                uploadingMissionId = targetId
                statusError = false
                var uploaded = 0
                var analysisUnavailable = 0
                try {
                    for ((index, uri) in uris.withIndex()) {
                        status = "Uploading photo ${index + 1} of ${uris.size}…"
                        val rgbAnalysis = runCatching { analyzeRgbPhoto(context, uri) }.getOrNull()
                        if (rgbAnalysis == null) analysisUnavailable++
                        val file = Api.upload(
                            uri,
                            mapOf(
                                "farm_id" to target.i("farm_id").toString(),
                                "entity" to "drone_mission",
                                "entity_id" to targetId,
                            ),
                        )
                        if (!file.ok) error(file.error ?: "Photo upload failed.")
                        val uploadId = file.obj?.i("id") ?: error("Upload did not return an ID.")
                        val attached = Api.post(
                            "/api/drone/missions/$targetId/assets",
                            jsonOf("upload_id" to uploadId, "kind" to "photo").apply {
                                if (rgbAnalysis != null) put("rgb_analysis", rgbAnalysis)
                            },
                        )
                        if (!attached.ok) error(attached.error ?: "Could not attach the uploaded photo.")
                        uploaded++
                    }
                    status = if (analysisUnavailable > 0) {
                        "$uploaded photo(s) added; RGB estimate unavailable for $analysisUnavailable photo(s)."
                    } else {
                        "$uploaded photo(s) added with RGB greenness estimates."
                    }
                    statusError = false
                } catch (e: Exception) {
                    status = if (uploaded > 0) {
                        "$uploaded photo(s) added; the rest failed: ${e.message ?: "upload error"}"
                    } else {
                        e.message ?: "Photo upload failed."
                    }
                    statusError = true
                } finally {
                    uploadingMissionId = ""
                    uploadMission = null
                    refreshMissions()
                }
            }
        }
    }

    LaunchedEffect(Unit) {
        loading = true
        val subscription = Api.get("/api/farmers/subscription", cache = false)
        premiumAgriTech = subscription.ok &&
            subscription.obj?.optJSONObject("features")?.optBoolean("advanced_agritech", false) == true
        premiumAccessError = if (subscription.ok) "" else subscription.error ?: "Could not verify premium feature access."
        if (premiumAgriTech) DjiSdkRuntime.initialize(context, BuildConfig.DJI_API_KEY)
        val farmResult = Api.get("/api/farms", cache = false)
        if (farmResult.ok) {
            farms = farmResult.list("farms")
            if (farmId.isBlank()) farmId = farms.firstOrNull()?.s("id").orEmpty()
            farmLoadFailed = false
            if (farms.isEmpty()) status = "Add a farm before creating a drone mission."
        } else {
            status = farmResult.error ?: "Could not load farms."
            statusError = true
            farmLoadFailed = true
        }
        if (!farmLoadFailed) refreshMissions()
        loading = false
    }

    LaunchedEffect(farmId) {
        if (farmId.isBlank()) {
            plots = emptyList()
            plotId = ""
        } else {
            plotsLoading = true
            val result = Api.get("/api/farms/$farmId/plots", cache = false)
            if (result.ok) {
                plots = result.list("plots").ifEmpty { result.list("items") }
                if (plots.none { it.s("id") == plotId }) plotId = ""
            } else {
                plots = emptyList()
                plotId = ""
                status = result.error ?: "Could not load plots."
                statusError = true
            }
            plotsLoading = false
        }
    }

    AppScaffold(
        title = "Drone missions",
        subtitle = "Record flights, upload photos and track readiness",
        actions = {
            androidx.compose.material3.IconButton(onClick = {
                scope.launch { loading = true; refreshMissions(); loading = false }
            }) {
                androidx.compose.material3.Icon(Icons.Default.Refresh, "Refresh missions")
            }
        },
    ) { pad ->
        if (loading && farms.isEmpty()) {
            Column(
                Modifier.fillMaxSize().padding(pad),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) {
                CircularProgressIndicator()
            }
        } else if (farms.isEmpty()) {
            Column(Modifier.fillMaxSize().padding(pad).padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                DjiLiveStatusCard(premiumAgriTech, premiumAccessError)
                if (farmLoadFailed) {
                    Text(status, color = MaterialTheme.colorScheme.error)
                    OutlinedButton(onClick = {
                        scope.launch {
                            loading = true
                            val result = Api.get("/api/farms", cache = false)
                            if (result.ok) {
                                farms = result.list("farms")
                                farmId = farms.firstOrNull()?.s("id").orEmpty()
                                farmLoadFailed = false
                                statusError = false
                                if (farms.isNotEmpty()) refreshMissions()
                            } else {
                                status = result.error ?: "Could not load farms."
                                statusError = true
                            }
                            loading = false
                        }
                    }) { Text("Retry") }
                } else {
                    Text("Add a farm before creating a drone mission.")
                    val nav = LocalNav.current
                    PrimaryButton("Add a farm") { nav.go(Route.Farms) }
                }
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize().padding(pad),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                item {
                    AppCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            IconTile(Icons.Default.Flight, Success)
                            Spacer(Modifier.size(12.dp))
                            Text("Record a drone flight", style = MaterialTheme.typography.titleMedium)
                        }
                        Spacer(Modifier.height(8.dp))
                        Text(
                            "Create non-executable DJI/MAVLink planning briefs and estimate RGB greenness from photos. Pro and Business include live read-only DJI telemetry, an internal flight-state simulator, and imported logs. RGB estimates are not NDVI or a crop diagnosis.",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                        )
                        Spacer(Modifier.height(12.dp))
                        Dropdown("Farm", farms.map { it.s("id") to it.s("name", default = "Farm") }, farmId, { farmId = it })
                        Dropdown(
                            "Plot (optional)",
                            listOf("" to "No plot selected") + plots.map { it.s("id") to it.s("name", default = "Plot") },
                            plotId,
                            { plotId = it },
                        )
                        Dropdown(
                            "Planning profile",
                            listOf("manual" to "Manual / generic", "dji" to "DJI planning brief", "mavlink" to "MAVLink planning brief"),
                            platform,
                            { platform = it },
                        )
                        if (plotsLoading) Text("Loading plots…", style = MaterialTheme.typography.labelSmall)
                        Field(missionName, { missionName = it }, "Mission name")
                        DateField(flownAt, { flownAt = it }, "Flight date")
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Field(areaHa, { areaHa = it }, "Area (ha)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
                            Field(altitudeM, { altitudeM = it }, "Altitude (m)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
                        }
                        Field(overlapPct, { overlapPct = it }, "Photo overlap (%)", keyboard = KeyboardType.Decimal)
                        Field(notes, { notes = it }, "Notes (optional)", singleLine = false, minLines = 2)
                        PrimaryButton("Create mission", loading = saving, enabled = farmId.isNotBlank() && missionName.isNotBlank()) {
                            scope.launch {
                                val area = areaHa.toDoubleOrNull()
                                val altitude = altitudeM.toDoubleOrNull()
                                val overlap = overlapPct.toDoubleOrNull()
                                when {
                                    areaHa.isNotBlank() && (area == null || area <= 0) -> {
                                        status = "Area must be a positive number."
                                        statusError = true
                                    }
                                    altitudeM.isNotBlank() && (altitude == null || altitude <= 0) -> {
                                        status = "Altitude must be a positive number."
                                        statusError = true
                                    }
                                    overlapPct.isNotBlank() && (overlap == null || overlap !in 0.0..100.0) -> {
                                        status = "Overlap must be between 0 and 100."
                                        statusError = true
                                    }
                                    else -> {
                                        saving = true
                                        status = "Creating mission…"
                                        statusError = false
                                        val body = jsonOf(
                                            "farm_id" to farmId.toIntOrNull(),
                                            "plot_id" to plotId.toIntOrNull(),
                                            "name" to missionName.trim(),
                                            "flown_at" to flownAt,
                                            "area_ha" to area,
                                            "altitude_m" to altitude,
                                            "overlap_pct" to overlap,
                                            "platform" to platform,
                                            "notes" to notes.trim(),
                                        )
                                        val result = Api.post("/api/drone/missions", body)
                                        if (result.ok) {
                                            missionName = ""
                                            areaHa = ""
                                            altitudeM = ""
                                            notes = ""
                                            status = result.message ?: "Mission created."
                                            statusError = false
                                            refreshMissions()
                                        } else {
                                            status = result.error ?: "Could not create mission."
                                            statusError = true
                                        }
                                        saving = false
                                    }
                                }
                            }
                        }
                    }
                }
                item { DjiLiveStatusCard(premiumAgriTech, premiumAccessError) }
                item {
                    Text("Your missions", style = MaterialTheme.typography.titleLarge)
                    if (status.isNotBlank()) {
                        Text(
                            status,
                            color = if (statusError) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                        )
                    }
                }
                if (loading) {
                    item { CircularProgressIndicator(Modifier.padding(12.dp)) }
                } else if (missions.isEmpty()) {
                    item { Text("No missions recorded yet.", color = TextMuted) }
                } else {
                    items(missions, key = { it.s("id") }) { mission ->
                        MissionCard(
                            mission = mission,
                            premiumAgriTech = premiumAgriTech,
                            premiumAccessError = premiumAccessError,
                            uploading = uploadingMissionId == mission.s("id"),
                            onAddPhotos = {
                                uploadMission = mission
                                photoPicker.launch("image/*")
                            },
                            onOpenAsset = { url ->
                                runCatching { context.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }
                                    .onFailure { toast(context, "Could not open this product.") }
                            },
                            onExportPlan = { target ->
                                val planning = target.optJSONObject("planning") ?: JSONObject()
                                pendingPlan = JSONObject()
                                    .put("schema", "marcbantu-flight-planning-brief-v1")
                                    .put("mission_id", target.opt("id"))
                                    .put("name", target.s("name", default = "Drone survey"))
                                    .put("planning", planning)
                                    .put("executable", false)
                                    .put("dispatch_enabled", false)
                                    .put("notice", "Planning only. Not a DJI wayline, MAVLink mission, or control file.")
                                    .toString(2)
                                planExporter.launch("drone-plan-${target.s("id")}.json")
                            },
                        )
                    }
                }
            }
        }
    }
}

@Composable
private fun IsobusReadOnlyTelemetryCard(premiumAgriTech: Boolean, premiumAccessError: String) {
    val telemetry by com.marcbantu.africa.tractor.IsobusTelemetryRuntime.state.collectAsState()
    AppCard {
        Text("ISOBUS read-only monitor", style = MaterialTheme.typography.titleMedium)
        Spacer(Modifier.height(6.dp))
        when {
            !premiumAgriTech && premiumAccessError.isNotBlank() -> {
                Text(premiumAccessError, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
            }
            !premiumAgriTech -> {
                Text("Advanced machinery telemetry is available with Pro or Business.", color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            else -> {
                Text("Adapter: ${telemetry.adapterName ?: "Not configured"}")
                Text("Connection: ${if (telemetry.adapterConnected) "Connected" else "Disconnected"}")
                Text(telemetry.adapterMessage, color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                Spacer(Modifier.height(6.dp))
                IsobusPgn.entries.forEach { pgn ->
                    Text("${pgn.label}: ${telemetry.frameCounts[pgn] ?: 0} frames")
                }
                Text(
                    "Only verified PGN identifiers are counted. Signal values are not decoded; no raw frames are stored or transmitted.",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.labelSmall,
                )
            }
        }
    }
}

@Composable
private fun DjiLiveStatusCard(premiumAgriTech: Boolean, premiumAccessError: String) {
    val state by DjiSdkRuntime.state.collectAsState()
    AppCard {
        Text("DJI live aircraft status", style = MaterialTheme.typography.titleMedium)
        Spacer(Modifier.height(6.dp))

        when {
            !premiumAgriTech && premiumAccessError.isNotBlank() -> {
                Text(premiumAccessError, color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
            }
            !premiumAgriTech -> {
                Text("Live aircraft telemetry is available with Pro or Business.", color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            !state.keyConfigured -> {
                Text(
                    "DJI SDK App Key is not configured. Add DJI_API_KEY for release or DJI_DEBUG_API_KEY for the debug package.",
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                    style = MaterialTheme.typography.bodySmall,
                )
            }
            state.registrationError != null -> {
                Text("DJI registration failed: ${state.registrationError}", color = MaterialTheme.colorScheme.error, style = MaterialTheme.typography.bodySmall)
                OutlinedButton(onClick = DjiSdkRuntime::retryRegistration) { Text("Retry registration") }
            }
            state.registering || state.initializing -> {
                Text(if (state.registering) "Registering with DJI…" else "Initializing DJI SDK…", color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            !state.registered -> {
                Text("Waiting for DJI SDK registration.", color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            else -> {
                Text("Remote controller: ${connectionStatus(state.remoteControllerConnected)}")
                Text("Aircraft: ${if (state.connected) state.aircraftModel ?: "Connected (model unavailable)" else "Disconnected"}")
                if (state.connected) {
                    Spacer(Modifier.height(4.dp))
                    DjiTelemetryDetails(state)
                } else {
                    Text("Connect a supported aircraft to receive telemetry.", color = MaterialTheme.colorScheme.onSurfaceVariant)
                }
            }
        }

        Spacer(Modifier.height(8.dp))
        Text(
            "Read-only status only. Flight and tractor command transmission are not available.",
            color = MaterialTheme.colorScheme.onSurfaceVariant,
            style = MaterialTheme.typography.labelSmall,
        )
    }
}

private fun connectionStatus(connected: Boolean?): String = when (connected) {
    true -> "Connected"
    false -> "Disconnected"
    null -> "Not detected"
}

@Composable
private fun DjiTelemetryDetails(state: DjiTelemetryState) {
    val coordinates = if (state.latitude != null && state.longitude != null) {
        String.format(java.util.Locale.US, "%.6f, %.6f", state.latitude, state.longitude)
    } else {
        "Unavailable"
    }
    val altitude = state.altitudeMeters?.let { String.format(java.util.Locale.US, "%.1f m", it) } ?: "Unavailable"
    val heading = state.headingDegrees?.let { String.format(java.util.Locale.US, "%.0f°", it) } ?: "Unavailable"
    val battery = state.batteryPercent?.let { "$it%" } ?: "Unavailable"
    val video = state.recordingVideo?.let { if (it) "Recording" else "Not recording" } ?: "Unavailable"

    Text("Live aircraft telemetry", color = MaterialTheme.colorScheme.primary)
    Spacer(Modifier.height(4.dp))
    Text("GPS: $coordinates")
    Text("Battery: $battery")
    Text("Flight mode: ${state.flightMode ?: "Unavailable"}")
    Text("Mission state: Not monitored")
    Text("Altitude: $altitude")
    Text("Heading: $heading")
    Text("Camera video: $video")
}

@Composable
private fun MissionCard(
    mission: JSONObject,
    premiumAgriTech: Boolean,
    premiumAccessError: String,
    uploading: Boolean,
    onAddPhotos: () -> Unit,
    onOpenAsset: (String) -> Unit,
    onExportPlan: (JSONObject) -> Unit,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var showSimulationConfirm by remember { mutableStateOf("") }
    var simulationStatus by remember { mutableStateOf("") }
    var telemetrySummary by remember { mutableStateOf("") }
    var telemetrySource by remember { mutableStateOf("mavlink_log_import") }
    val telemetryPicker = rememberLauncherForActivityResult(ActivityResultContracts.OpenDocument()) { uri ->
        if (uri != null) {
            scope.launch {
                var imported = 0
                try {
                    val content = withContext(Dispatchers.IO) {
                        val bytes = context.contentResolver.openInputStream(uri)?.use { it.readBytes() }
                            ?: error("Could not read the selected telemetry file.")
                        if (bytes.size > 2 * 1024 * 1024) error("Telemetry JSON must be 2 MB or smaller.")
                        bytes.toString(Charsets.UTF_8)
                    }
                    val samples = runCatching { JSONArray(content) }.getOrNull()
                        ?: JSONObject(content).optJSONArray("samples")
                        ?: error("Choose a JSON array or an object containing a samples array.")
                    if (samples.length() !in 1..30) error("Telemetry logs must contain 1–30 samples.")
                    val fields = listOf(
                        "recorded_at", "latitude", "longitude", "altitude_m",
                        "speed_mps", "battery_pct", "flight_state",
                    )
                    for (index in 0 until samples.length()) {
                        val sample = samples.optJSONObject(index)
                            ?: error("Telemetry sample ${index + 1} must be a JSON object.")
                        val payload = JSONObject().put("source", telemetrySource)
                        fields.forEach { field -> if (sample.has(field)) payload.put(field, sample.get(field)) }
                        val result = Api.post(
                            "/api/drone/missions/${mission.i("id")}/telemetry",
                            payload,
                        )
                        if (!result.ok) error(result.error ?: "Telemetry sample ${index + 1} failed.")
                        imported++
                    }
                    telemetrySummary = "$imported read-only log sample(s) imported. This is recorded flight data, not a live aircraft connection."
                } catch (e: Exception) {
                    val prefix = if (imported > 0) "$imported sample(s) imported; remaining samples failed. " else ""
                    telemetrySummary = prefix + (e.message ?: "Could not import telemetry log.")
                }
            }
        }
    }
    val assets = mission.optJSONArray("assets")?.let { array ->
        (0 until array.length()).mapNotNull { array.optJSONObject(it) }
    }.orEmpty()
    val readiness = mission.optJSONObject("readiness")
    val reasons = readiness?.optJSONArray("reasons")?.let { array ->
        (0 until array.length()).map { array.optString(it) }.filter { it.isNotBlank() }
    }.orEmpty()

    AppCard {
        Row(verticalAlignment = Alignment.CenterVertically) {
            IconTile(Icons.Default.Flight, Success)
            Spacer(Modifier.size(10.dp))
            Column(Modifier.weight(1f)) {
                Text(mission.s("name", default = "Drone mission"), style = MaterialTheme.typography.titleSmall)
                Text(
                    listOf(
                        mission.s("farm_name", default = "Farm"),
                        mission.s("plot_name"),
                        mission.s("flown_at").takeIf { it.isNotBlank() }?.let(::shortDate).orEmpty(),
                    ).filter { it.isNotBlank() }.joinToString(" · "),
                    style = MaterialTheme.typography.bodySmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            Text(titleCase(mission.s("status", default = "uploading")), style = MaterialTheme.typography.labelMedium)
        }
        Spacer(Modifier.height(8.dp))
        Text(
            listOf(
                "${mission.i("photo_count")} photos",
                mission.s("area_ha").takeIf { it.isNotBlank() }?.let { "$it ha" }.orEmpty(),
                mission.s("altitude_m").takeIf { it.isNotBlank() }?.let { "$it m altitude" }.orEmpty(),
                mission.s("gsd_cm").takeIf { it.isNotBlank() }?.let { "$it cm/px" }.orEmpty(),
                mission.s("overlap_pct").takeIf { it.isNotBlank() }?.let { "$it% overlap" }.orEmpty(),
            ).filter { it.isNotBlank() }.joinToString(" · "),
            style = MaterialTheme.typography.bodySmall,
        )
        if (mission.s("notes").isNotBlank()) {
            Spacer(Modifier.height(4.dp))
            Text(mission.s("notes"), style = MaterialTheme.typography.bodySmall, color = TextMuted)
        }
        mission.optJSONObject("rgb_health")?.let { health ->
            Spacer(Modifier.height(4.dp))
            Text(
                "RGB greenness proxy ${health.optDouble("mean_vari", 0.0)} · ${health.optInt("photos_analyzed")} photo(s). Not NDVI or an agronomic diagnosis.",
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
            )
        }
        if (reasons.isNotEmpty()) {
            Spacer(Modifier.height(4.dp))
            Text(reasons.joinToString(". "), style = MaterialTheme.typography.bodySmall, color = TextMuted)
        }
        if (mission.s("status") == "ready") {
            Spacer(Modifier.height(4.dp))
            Text(
                "Photo minimum reached. Mission readiness does not mean photogrammetry or calibrated multispectral analysis has run.",
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
            )
        }
        val photos = assets.filter { it.s("kind") == "photo" && it.s("url").isNotBlank() }
        if (photos.isNotEmpty()) {
            Spacer(Modifier.height(8.dp))
            androidx.compose.foundation.lazy.LazyRow(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                items(photos, key = { it.s("id") }) { photo ->
                    AsyncImage(
                        model = photo.s("url"),
                        contentDescription = "Drone flight photo",
                        modifier = Modifier.size(82.dp).clip(RoundedCornerShape(10.dp)),
                        contentScale = ContentScale.Crop,
                    )
                }
            }
        }
        val products = assets.filter { it.s("kind") != "photo" && it.s("url").isNotBlank() }
        products.forEach { product ->
            OutlinedButton(onClick = { onOpenAsset(product.s("url")) }) {
                Text("Open ${titleCase(product.s("kind"))} product")
            }
        }
        Spacer(Modifier.height(8.dp))
        OutlinedButton(onClick = { onExportPlan(mission) }) {
            Text("Export planning brief (non-executable)")
        }
        if (premiumAgriTech) {
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                FilterChip(
                    selected = telemetrySource == "dji_log_import",
                    onClick = { telemetrySource = "dji_log_import" },
                    label = { Text("DJI log") },
                )
                FilterChip(
                    selected = telemetrySource == "mavlink_log_import",
                    onClick = { telemetrySource = "mavlink_log_import" },
                    label = { Text("MAVLink log") },
                )
            }
            OutlinedButton(onClick = { telemetryPicker.launch(arrayOf("application/json")) }) {
                Text("Import read-only telemetry JSON")
            }
            Text(
                "JSON array or { \"samples\": [...] }; 1–30 samples, maximum 2 MB.",
                style = MaterialTheme.typography.labelSmall,
                color = TextMuted,
            )
            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                OutlinedButton(onClick = {
                    scope.launch {
                        val telemetry = Api.get("/api/drone/missions/${mission.i("id")}/telemetry", cache = false)
                        val controls = Api.get("/api/drone/missions/${mission.i("id")}/controls", cache = false)
                        telemetrySummary = if (!telemetry.ok || !controls.ok) {
                            telemetry.error ?: controls.error ?: "Could not load history."
                        } else {
                            val latest = telemetry.list().firstOrNull()
                            val lastCommand = controls.list().firstOrNull()?.s("command")
                            "Latest imported telemetry: ${latest?.s("source", default = "none") ?: "none"}; last simulator command: ${lastCommand ?: "none"}."
                        }
                    }
                }) { Text("Read telemetry & simulator audit") }
            }
            Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                listOf("hold", "resume", "return_to_home", "land", "emergency_stop").forEach { command ->
                    OutlinedButton(onClick = { showSimulationConfirm = command }) {
                        Text(if (command == "emergency_stop") "Simulate E-stop" else "Simulate ${titleCase(command)}")
                    }
                }
            }
        } else {
            Text(
                premiumAccessError.ifBlank { "Premium internal drone simulator and telemetry · Pro or Business plan required." },
                style = MaterialTheme.typography.bodySmall,
                color = TextMuted,
            )
        }
        if (simulationStatus.isNotBlank()) {
            Text(simulationStatus, style = MaterialTheme.typography.bodySmall, color = TextMuted)
        }
        if (telemetrySummary.isNotBlank()) {
            Text(telemetrySummary, style = MaterialTheme.typography.bodySmall, color = TextMuted)
        }
        OutlinedButton(onClick = onAddPhotos, enabled = !uploading) {
            if (uploading) {
                CircularProgressIndicator(Modifier.size(18.dp), strokeWidth = 2.dp)
                Spacer(Modifier.size(8.dp))
                Text("Uploading…")
            } else {
                androidx.compose.material3.Icon(Icons.Default.CameraAlt, null)
                Spacer(Modifier.size(8.dp))
                Text("Add flight photos")
            }
        }
        Text("Image uploads are limited to 25 MB each.", style = MaterialTheme.typography.labelSmall, color = TextMuted)
    }
    if (showSimulationConfirm.isNotBlank()) {
        AlertDialog(
            onDismissRequest = { showSimulationConfirm = "" },
            title = { Text("Internal simulator") },
            text = { Text("Confirm recording ${titleCase(showSimulationConfirm)} in the simulator. No aircraft or controller will be contacted.") },
            confirmButton = {
                TextButton(onClick = {
                    val command = showSimulationConfirm
                    showSimulationConfirm = ""
                    scope.launch {
                        val result = Api.post(
                            "/api/drone/missions/${mission.i("id")}/controls",
                            jsonOf("mode" to "simulation", "command" to command, "confirmation" to "SIMULATE"),
                        )
                        simulationStatus = if (result.ok) {
                            val state = result.obj?.optJSONObject("simulator")?.optString("state")
                            "Simulator state: ${state?.takeIf { it.isNotBlank() } ?: command}. No aircraft was contacted."
                        } else result.error ?: "Could not run simulator command."
                    }
                }) { Text("Run simulation") }
            },
            dismissButton = { TextButton(onClick = { showSimulationConfirm = "" }) { Text("Cancel") } },
        )
    }
}

@Composable
fun FieldPlannerScreen() {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var farms by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var plots by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var machines by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var farmId by remember { mutableStateOf("") }
    var plotId by remember { mutableStateOf("") }
    var machineId by remember { mutableStateOf("") }
    var operation by remember { mutableStateOf("planting") }
    var scheduledFor by remember { mutableStateOf(todayIso()) }
    var targetHa by remember { mutableStateOf("") }
    var widthM by remember { mutableStateOf("") }
    var depthCm by remember { mutableStateOf("") }
    var rateKgHa by remember { mutableStateOf("") }
    var loading by remember { mutableStateOf(true) }
    var farmLoadFailed by remember { mutableStateOf(false) }
    var saving by remember { mutableStateOf(false) }
    var addingTractor by remember { mutableStateOf(false) }
    var status by remember { mutableStateOf("") }
    var statusError by remember { mutableStateOf(false) }
    var pendingExport by remember { mutableStateOf<String?>(null) }
    var pendingTractorCommand by remember { mutableStateOf("") }
    var tractorControlStatus by remember { mutableStateOf("") }
    var premiumAgriTech by remember { mutableStateOf(false) }
    var premiumAccessError by remember { mutableStateOf("") }

    val exportPicker = rememberLauncherForActivityResult(ActivityResultContracts.CreateDocument("application/json")) { uri ->
        val content = pendingExport
        pendingExport = null
        if (uri == null) {
            status = "Task saved; JSON export was cancelled."
            statusError = false
        } else if (content != null) {
            scope.launch {
                try {
                    val written = withContext(Dispatchers.IO) {
                        context.contentResolver.openOutputStream(uri)?.use { stream ->
                            stream.write(content.toByteArray(Charsets.UTF_8))
                            true
                        } ?: false
                    }
                    status = if (written) "Task saved and field plan exported." else "Task saved, but the file could not be written."
                    statusError = !written
                } catch (e: Exception) {
                    status = "Task saved, but export failed: ${e.message ?: "storage error"}"
                    statusError = true
                }
            }
        }
    }

    suspend fun refreshMachines() {
        val result = Api.get("/api/machinery", cache = false)
        if (result.ok) {
            machines = result.list()
            if (machines.none { it.s("id") == machineId }) machineId = ""
        } else {
            status = result.error ?: "Could not load tractors."
            statusError = true
        }
    }

    LaunchedEffect(Unit) {
        loading = true
        val subscription = Api.get("/api/farmers/subscription", cache = false)
        premiumAgriTech = subscription.ok &&
            subscription.obj?.optJSONObject("features")?.optBoolean("advanced_agritech", false) == true
        premiumAccessError = if (subscription.ok) "" else subscription.error ?: "Could not verify premium feature access."
        val farmResult = Api.get("/api/farms", cache = false)
        if (farmResult.ok) {
            farms = farmResult.list("farms")
            farmId = farms.firstOrNull()?.s("id").orEmpty()
            farmLoadFailed = false
            if (farms.isEmpty()) status = "Add a farm before planning tractor work."
        } else {
            status = farmResult.error ?: "Could not load farms."
            statusError = true
            farmLoadFailed = true
        }
        refreshMachines()
        loading = false
    }

    LaunchedEffect(farmId) {
        if (farmId.isBlank()) {
            plots = emptyList()
            plotId = ""
        } else {
            val result = Api.get("/api/farms/$farmId/plots", cache = false)
            if (result.ok) {
                plots = result.list("plots").ifEmpty { result.list("items") }
                if (plots.none { it.s("id") == plotId }) plotId = ""
            } else {
                plots = emptyList()
                plotId = ""
                status = result.error ?: "Could not load plots."
                statusError = true
            }
        }
    }

    val currentMachines = machines.filter {
        val assignedFarm = it.s("farm_id")
        assignedFarm.isBlank() || assignedFarm == farmId
    }
    val selectedMachine = currentMachines.firstOrNull { it.s("id") == machineId }

    AppScaffold("Tractor work planner", subtitle = "Operator-reviewed plans · no machine control") { pad ->
        if (loading) {
            Column(
                Modifier.fillMaxSize().padding(pad),
                horizontalAlignment = Alignment.CenterHorizontally,
                verticalArrangement = Arrangement.Center,
            ) { CircularProgressIndicator() }
        } else if (farms.isEmpty()) {
            Column(Modifier.fillMaxSize().padding(pad).padding(20.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                if (farmLoadFailed) {
                    Text(status, color = MaterialTheme.colorScheme.error)
                    OutlinedButton(onClick = {
                        scope.launch {
                            loading = true
                            val result = Api.get("/api/farms", cache = false)
                            if (result.ok) {
                                farms = result.list("farms")
                                farmId = farms.firstOrNull()?.s("id").orEmpty()
                                farmLoadFailed = false
                                statusError = false
                                refreshMachines()
                            } else {
                                status = result.error ?: "Could not load farms."
                                statusError = true
                            }
                            loading = false
                        }
                    }) { Text("Retry") }
                } else {
                    val nav = LocalNav.current
                    Text("Add a farm before planning tractor work.")
                    PrimaryButton("Add a farm") { nav.go(Route.Farms) }
                }
            }
        } else {
            LazyColumn(
                modifier = Modifier.fillMaxSize().padding(pad),
                contentPadding = PaddingValues(16.dp),
                verticalArrangement = Arrangement.spacedBy(12.dp),
            ) {
                item {
                    AppCard {
                        Row(verticalAlignment = Alignment.CenterVertically) {
                            IconTile(Icons.Default.Agriculture, Success)
                            Spacer(Modifier.size(12.dp))
                            Text("Plan field work", style = MaterialTheme.typography.titleMedium)
                        }
                        Spacer(Modifier.height(8.dp))
                        Text(
                            "Plans save as farm tasks and can be exported as JSON for operator review. They are not tractor control programs and are never transmitted to machinery.",
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                            style = MaterialTheme.typography.bodySmall,
                        )
                        Spacer(Modifier.height(12.dp))
                        Dropdown("Farm", farms.map { it.s("id") to it.s("name", default = "Farm") }, farmId, { selected ->
                            farmId = selected
                            plotId = ""
                            if (machines.none {
                                    it.s("id") == machineId &&
                                        (it.s("farm_id").isBlank() || it.s("farm_id") == selected)
                                }
                            ) {
                                machineId = ""
                                widthM = ""
                            }
                        })
                        Dropdown(
                            "Plot (optional)",
                            listOf("" to "No plot selected") + plots.map { it.s("id") to it.s("name", default = "Plot") },
                            plotId,
                            { plotId = it },
                        )
                        Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Dropdown(
                                "Tractor",
                                currentMachines.map { it.s("id") to listOf(it.s("name"), it.s("make"), it.s("model")).filter { part -> part.isNotBlank() }.joinToString(" · ") },
                                machineId,
                                { selected ->
                                    machineId = selected
                                    widthM = currentMachines.firstOrNull { it.s("id") == selected }
                                        ?.s("implement_width_m").orEmpty()
                                },
                                Modifier.weight(1f),
                            )
                            OutlinedButton(onClick = { addingTractor = true }) { Text("Add") }
                        }
                        if (currentMachines.isEmpty()) {
                            Text("Register a tractor to use it in a work plan.", color = TextMuted, style = MaterialTheme.typography.bodySmall)
                        }
                        Field(targetHa, { targetHa = it }, "Target area (ha)", keyboard = KeyboardType.Decimal)
                        Dropdown(
                            "Operation",
                            listOf("ploughing", "planting", "spraying", "fertilizing", "harvesting", "other")
                                .map { it to titleCase(it) },
                            operation,
                            { operation = it },
                        )
                        DateField(scheduledFor, { scheduledFor = it }, "Planned date")
                        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                            Field(widthM, { widthM = it }, "Implement width (m)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
                            Field(depthCm, { depthCm = it }, "Depth (cm)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
                        }
                        Field(rateKgHa, { rateKgHa = it }, "Input rate (kg/ha, optional)", keyboard = KeyboardType.Decimal)
                        PrimaryButton(
                            "Save task and export plan",
                            loading = saving,
                            enabled = machineId.isNotBlank() && targetHa.isNotBlank(),
                        ) {
                            scope.launch {
                                val target = targetHa.toDoubleOrNull()
                                val width = widthM.toDoubleOrNull()
                                val depth = depthCm.toDoubleOrNull()
                                val rate = rateKgHa.toDoubleOrNull()
                                when {
                                    target == null || target <= 0 -> {
                                        status = "Target area must be a positive number."
                                        statusError = true
                                    }
                                    widthM.isNotBlank() && (width == null || width <= 0) -> {
                                        status = "Implement width must be a positive number."
                                        statusError = true
                                    }
                                    depthCm.isNotBlank() && (depth == null || depth <= 0) -> {
                                        status = "Depth must be a positive number."
                                        statusError = true
                                    }
                                    rateKgHa.isNotBlank() && (rate == null || rate <= 0) -> {
                                        status = "Input rate must be a positive number."
                                        statusError = true
                                    }
                                    selectedMachine == null -> {
                                        status = "Choose a tractor registered to this farm."
                                        statusError = true
                                    }
                                    else -> {
                                        saving = true
                                        status = "Saving farm task…"
                                        statusError = false
                                        val farm = farms.firstOrNull { it.s("id") == farmId }
                                        val plot = plots.firstOrNull { it.s("id") == plotId }
                                        val createdAt = java.text.SimpleDateFormat(
                                            "yyyy-MM-dd'T'HH:mm:ss'Z'",
                                            java.util.Locale.US,
                                        ).apply {
                                            timeZone = java.util.TimeZone.getTimeZone("UTC")
                                        }.format(java.util.Date())
                                        val machineName = selectedMachine.s("name", default = "Tractor")
                                        val title = "${titleCase(operation)} · $machineName"
                                        val description = buildString {
                                            appendLine("Operator-reviewed tractor work plan.")
                                            appendLine("Operation: ${titleCase(operation)}; target: $target ha.")
                                            appendLine("Farm: ${farm?.s("name", default = "Farm") ?: "Farm"}.")
                                            if (plot != null) appendLine("Plot: ${plot.s("name", default = "Plot")}.")
                                            appendLine("Tractor: $machineName.")
                                            appendLine("Implement width: ${width ?: "not set"} m; depth: ${depth ?: "not set"} cm.")
                                            appendLine("Input rate: ${rate ?: "not set"} kg/ha.")
                                            append("This task is a planning document only; the operator must confirm the work at the tractor. No control command is sent.")
                                        }
                                        val taskResult = Api.postOrQueue(
                                            "/api/tasks",
                                            jsonOf(
                                                "farm_id" to farmId.toIntOrNull(),
                                                "plot_id" to plotId.toIntOrNull(),
                                                "title" to title,
                                                "description" to description,
                                                "due_date" to scheduledFor,
                                                "priority" to "medium",
                                            ),
                                        )
                                        if (!taskResult.ok) {
                                            status = taskResult.error ?: "Could not save this field plan."
                                            statusError = true
                                        } else {
                                            val plan = JSONObject()
                                                .put("schema", "marcbantu-field-work-plan-v1")
                                                .put("created_at", createdAt)
                                                .put("machine", JSONObject()
                                                    .put("id", selectedMachine.s("id"))
                                                    .put("name", machineName)
                                                    .put("make", selectedMachine.s("make").takeIf { it.isNotBlank() } ?: JSONObject.NULL)
                                                    .put("model", selectedMachine.s("model").takeIf { it.isNotBlank() } ?: JSONObject.NULL)
                                                    .put("implement_width_m", width ?: JSONObject.NULL))
                                                .put("farm", JSONObject().put("id", farmId).put("name", farm?.s("name").orEmpty()))
                                                .put("plot", plot?.let { JSONObject().put("id", it.s("id")).put("name", it.s("name")) } ?: JSONObject.NULL)
                                                .put("operation", operation)
                                                .put("scheduled_for", scheduledFor)
                                                .put("target_hectares", target)
                                                .put("settings", JSONObject()
                                                    .put("depth_cm", depth ?: JSONObject.NULL)
                                                    .put("rate_kg_ha", rate ?: JSONObject.NULL))
                                                .put("operator_confirmation_required", true)
                                                .put("machine_control_file", false)
                                                .put("notice", "Planning document only. Not transmitted to or executable by tractor software.")
                                                .put("control_mode", "simulation_only")
                                            taskResult.obj?.let { task -> plan.put("farm_task_id", task.opt("id") ?: JSONObject.NULL) }
                                            pendingExport = plan.toString(2)
                                            saving = false
                                            status = if (taskResult.queued) {
                                                "Task queued to sync; choose a location to export the review plan."
                                            } else {
                                                "Task saved; choose a location to export the review plan."
                                            }
                                            exportPicker.launch("marcbantu-field-plan-${scheduledFor}.json")
                                        }
                                        saving = false
                                    }
                                }
                            }
                        }
                        if (status.isNotBlank()) {
                            Spacer(Modifier.height(8.dp))
                            Text(
                                status,
                                color = if (statusError) MaterialTheme.colorScheme.error else MaterialTheme.colorScheme.onSurfaceVariant,
                                style = MaterialTheme.typography.bodySmall,
                            )
                        }
                    }
                }
                item { IsobusReadOnlyTelemetryCard(premiumAgriTech, premiumAccessError) }
                item {
                    AppCard {
                        Text("Machine integration status", style = MaterialTheme.typography.titleSmall)
                        Spacer(Modifier.height(4.dp))
                        Text(
                            "Tractor controls below are simulation-only and audited. No OEM/ISOBUS adapter is connected, and real hardware command transmission is disabled.",
                            style = MaterialTheme.typography.bodySmall,
                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                        )
                        if (selectedMachine != null) {
                            if (premiumAgriTech) {
                                Row(horizontalArrangement = Arrangement.spacedBy(6.dp)) {
                                    listOf("start", "pause", "stop", "emergency_stop").forEach { command ->
                                        OutlinedButton(onClick = { pendingTractorCommand = command }) {
                                            Text(if (command == "emergency_stop") "Simulate E-stop" else "Simulate ${titleCase(command)}")
                                        }
                                    }
                                }
                                OutlinedButton(onClick = {
                                    scope.launch {
                                        val result = Api.get(
                                            "/api/machinery/${selectedMachine.i("id")}/controls",
                                            cache = false,
                                        )
                                        tractorControlStatus = if (!result.ok) {
                                            result.error ?: "Could not load command audit."
                                        } else {
                                            val last = result.list().firstOrNull()
                                            if (last == null) "No simulator events yet."
                                            else "Last simulator command: ${last.s("command")} · ${last.s("created_at")}"
                                        }
                                    }
                                }) { Text("Read simulator audit") }
                            } else {
                                Text(
                                    premiumAccessError.ifBlank { "Premium tractor simulator · Pro or Business plan required." },
                                    style = MaterialTheme.typography.bodySmall,
                                    color = TextMuted,
                                )
                            }
                        } else {
                            Text("Select a registered tractor to open its simulator.")
                        }
                        if (tractorControlStatus.isNotBlank()) {
                            Text(tractorControlStatus, style = MaterialTheme.typography.bodySmall, color = TextMuted)
                        }
                    }
                }
            }
        }
    }

    if (addingTractor) {
        RegisterTractorSheet(
            farmId = farmId,
            onDismiss = { addingTractor = false },
            onSaved = { tractor ->
                machines = (machines + tractor).distinctBy { it.s("id") }
                machineId = tractor.s("id")
                widthM = tractor.s("implement_width_m")
                addingTractor = false
                status = "Tractor registered."
                statusError = false
            },
        )
    }
    if (pendingTractorCommand.isNotBlank() && selectedMachine != null) {
        AlertDialog(
            onDismissRequest = { pendingTractorCommand = "" },
            title = { Text("Internal simulator") },
            text = { Text("Confirm recording ${titleCase(pendingTractorCommand)} for ${selectedMachine.s("name", default = "this tractor")}. No tractor or OEM controller will be contacted.") },
            confirmButton = {
                TextButton(onClick = {
                    val command = pendingTractorCommand
                    pendingTractorCommand = ""
                    scope.launch {
                        val result = Api.post(
                            "/api/machinery/${selectedMachine.i("id")}/controls",
                            jsonOf("mode" to "simulation", "command" to command, "confirmation" to "SIMULATE"),
                        )
                        tractorControlStatus = if (result.ok) {
                            val state = result.obj?.optJSONObject("simulator")?.optString("state")
                            "Simulator state: ${state?.takeIf { it.isNotBlank() } ?: command}. No tractor was contacted."
                        } else result.error ?: "Could not run simulator command."
                    }
                }) { Text("Run simulation") }
            },
            dismissButton = { TextButton(onClick = { pendingTractorCommand = "" }) { Text("Cancel") } },
        )
    }
}

@Composable
private fun RegisterTractorSheet(
    farmId: String,
    onDismiss: () -> Unit,
    onSaved: (JSONObject) -> Unit,
) {
    val context = LocalContext.current
    val scope = rememberCoroutineScope()
    var name by remember { mutableStateOf("") }
    var make by remember { mutableStateOf("") }
    var model by remember { mutableStateOf("") }
    var width by remember { mutableStateOf("") }
    var saving by remember { mutableStateOf(false) }
    var error by remember { mutableStateOf("") }

    FormSheet("Register a tractor", onDismiss) {
        Text("This registers tractor details for planning only; it does not connect to or control the tractor.")
        Field(name, { name = it }, "Tractor name")
        Field(make, { make = it }, "Make (optional)")
        Field(model, { model = it }, "Model (optional)")
        Field(width, { width = it }, "Implement width (m, optional)", keyboard = KeyboardType.Decimal)
        if (error.isNotBlank()) Text(error, color = MaterialTheme.colorScheme.error)
        PrimaryButton("Register tractor", loading = saving, enabled = name.isNotBlank()) {
            val widthValue = width.toDoubleOrNull()
            if (width.isNotBlank() && (widthValue == null || widthValue <= 0)) {
                error = "Implement width must be a positive number."
            } else {
                scope.launch {
                    saving = true
                    error = ""
                    val result = Api.post(
                        "/api/machinery",
                        jsonOf(
                            "farm_id" to farmId.toIntOrNull(),
                            "name" to name.trim(),
                            "kind" to "tractor",
                            "make" to make.trim(),
                            "model" to model.trim(),
                            "implement_width_m" to widthValue,
                        ),
                    )
                    saving = false
                    if (result.ok && result.obj != null) {
                        onSaved(result.obj!!)
                        toast(context, "Tractor registered")
                    } else {
                        error = result.error ?: "Could not register tractor."
                    }
                }
            }
        }
    }
}
