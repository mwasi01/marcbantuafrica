package com.marcbantu.africa.ui.screens

import android.Manifest
import android.annotation.SuppressLint
import android.content.Context
import android.content.pm.PackageManager
import android.location.Location
import android.location.LocationManager
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material3.FilterChip
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Surface
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.DisposableEffect
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateListOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.platform.LocalLifecycleOwner
import androidx.compose.ui.unit.dp
import androidx.compose.ui.viewinterop.AndroidView
import androidx.core.content.ContextCompat
import androidx.lifecycle.Lifecycle
import androidx.lifecycle.LifecycleEventObserver
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.geoAreaHa
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.ui.AppScaffold
import com.marcbantu.africa.ui.PrimaryButton
import com.marcbantu.africa.ui.toast
import kotlinx.coroutines.launch
import org.json.JSONArray
import org.json.JSONObject
import org.maplibre.android.camera.CameraUpdateFactory
import org.maplibre.android.geometry.LatLng
import org.maplibre.android.maps.MapLibreMap
import org.maplibre.android.maps.MapView
import org.maplibre.android.maps.Style
import org.maplibre.android.style.layers.FillLayer
import org.maplibre.android.style.layers.LineLayer
import org.maplibre.android.style.layers.PropertyFactory.fillColor
import org.maplibre.android.style.layers.PropertyFactory.fillOpacity
import org.maplibre.android.style.layers.PropertyFactory.lineColor
import org.maplibre.android.style.layers.PropertyFactory.lineWidth
import org.maplibre.android.style.layers.PropertyFactory.visibility
import org.maplibre.android.style.sources.GeoJsonSource
import org.maplibre.geojson.Feature
import org.maplibre.geojson.FeatureCollection
import org.maplibre.geojson.Point
import org.maplibre.geojson.Polygon as GeoPolygon
import java.text.SimpleDateFormat
import java.util.Calendar
import java.util.Locale
import java.util.TimeZone

/**
 * Farm Map - native MapLibre screen.
 *
 * Deliberately gesture-free: corners are added with "Add my position" while
 * the farmer stands at each one. That is more accurate than tapping a small
 * screen and keeps the API surface small.
 */
private fun recentSatelliteDate(): String {
    val calendar = Calendar.getInstance(TimeZone.getTimeZone("UTC")).apply {
        add(Calendar.DAY_OF_YEAR, -3)
    }
    return SimpleDateFormat("yyyy-MM-dd", Locale.US).apply {
        timeZone = TimeZone.getTimeZone("UTC")
    }.format(calendar.time)
}

private fun mapStyleJson(showSatellite: Boolean, date: String): String = """
{
  "version": 8,
  "sources": {
    "base": {
      "type": "raster",
      "tiles": ["https://tile.openstreetmap.org/{z}/{x}/{y}.png"],
      "tileSize": 256,
      "maxzoom": 19,
      "attribution": "OpenStreetMap contributors"
    },
    "satellite": {
      "type": "raster",
      "tiles": ["https://gibs.earthdata.nasa.gov/wmts/epsg3857/best/MODIS_Terra_CorrectedReflectance_TrueColor/default/$date/GoogleMapsCompatible_Level9/{z}/{y}/{x}.jpg"],
      "tileSize": 256,
      "maxzoom": 9,
      "attribution": "NASA EOSDIS Worldview / GIBS - MODIS Terra"
    }
  },
  "layers": [
    { "id": "base", "type": "raster", "source": "base" },
    {
      "id": "satellite-base",
      "type": "raster",
      "source": "satellite",
      "layout": { "visibility": "${if (showSatellite) "visible" else "none"}" }
    }
  ]
}
"""

@Composable
fun MapScreen() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()

    var mapView by remember { mutableStateOf<MapView?>(null) }
    var style by remember { mutableStateOf<Style?>(null) }
    var mapLibre by remember { mutableStateOf<MapLibreMap?>(null) }
    var satelliteEnabled by remember { mutableStateOf(false) }
    var rgbOverlayEnabled by remember { mutableStateOf(false) }
    var rgbVigorByPlot by remember { mutableStateOf<Map<String, Double>>(emptyMap()) }
    val satelliteDate = remember { recentSatelliteDate() }

    var plots by remember { mutableStateOf<List<JSONObject>>(emptyList()) }
    var selectedFarmId by remember { mutableStateOf(0) }
    var selectedPlot by remember { mutableStateOf<JSONObject?>(null) }
    val draft = remember { mutableStateListOf<LatLng>() }
    var status by remember { mutableStateOf("Loading map...") }

    fun hasLocation(): Boolean =
        ContextCompat.checkSelfPermission(ctx, Manifest.permission.ACCESS_FINE_LOCATION) ==
            PackageManager.PERMISSION_GRANTED

    val askLocation = rememberLauncherForActivityResult(
        ActivityResultContracts.RequestPermission()
    ) { granted ->
        if (granted) toast(ctx, "Location enabled")
        else toast(ctx, "Location is needed to record corners")
    }

    // ------------------------------------------------------------ geometry
    /** Convert a GeoJSON Polygon (nested arrays) into a MapLibre Feature. */
    fun featureOf(geom: JSONObject?): Feature? {
        if (geom == null) return null
        val rings: JSONArray = geom.optJSONArray("coordinates") ?: return null
        val ring: JSONArray = rings.optJSONArray(0) ?: return null
        val points = ArrayList<Point>()
        for (i in 0 until ring.length()) {
            val c = ring.optJSONArray(i) ?: continue
            points.add(Point.fromLngLat(c.optDouble(0), c.optDouble(1)))
        }
        if (points.size < 3) return null
        return Feature.fromGeometry(GeoPolygon.fromLngLats(listOf(points)))
    }

    fun draftPoints(): List<LatLng> = draft.toList()

    fun draftFeature(): Feature? {
        if (draft.size < 3) return null
        val pts = draft.map { Point.fromLngLat(it.longitude, it.latitude) }
        val closed = pts + Point.fromLngLat(draft[0].longitude, draft[0].latitude)
        return Feature.fromGeometry(GeoPolygon.fromLngLats(listOf(closed)))
    }

    fun redraw() {
        val s = style ?: return
        runCatching {
            val plotFeatures = plots.mapNotNull { featureOf(it.obj("geometry")) }
            s.getSourceAs<GeoJsonSource>("plots")
                ?.setGeoJson(FeatureCollection.fromFeatures(plotFeatures))
            val healthFeatures = plots.mapNotNull { plot ->
                val value = rgbVigorByPlot[plot.i("id").toString()] ?: return@mapNotNull null
                val feature = featureOf(plot.obj("geometry")) ?: return@mapNotNull null
                feature.also {
                    feature.addNumberProperty("rgbVigor", value)
                }
                feature to value
            }
            s.getSourceAs<GeoJsonSource>("health-low")
                ?.setGeoJson(FeatureCollection.fromFeatures(healthFeatures.filter { it.second < 0.05 }.map { it.first }))
            s.getSourceAs<GeoJsonSource>("health-mid")
                ?.setGeoJson(FeatureCollection.fromFeatures(healthFeatures.filter {
                    val vigor = it.second
                    vigor >= 0.05 && vigor < 0.25
                }.map { it.first }))
            s.getSourceAs<GeoJsonSource>("health-high")
                ?.setGeoJson(FeatureCollection.fromFeatures(healthFeatures.filter { it.second >= 0.25 }.map { it.first }))
            val d = draftFeature()
            s.getSourceAs<GeoJsonSource>("draft")
                ?.setGeoJson(
                    if (d == null) FeatureCollection.fromFeatures(emptyList())
                    else FeatureCollection.fromFeatures(listOf(d))
                )
        }.onFailure { ActivityLog.e("map", "redraw failed", it) }
    }

    fun setupLayers(s: Style) {
        style = s
        runCatching {
            s.addSource(GeoJsonSource("plots", FeatureCollection.fromFeatures(emptyList())))
            s.addLayer(FillLayer("plots-fill", "plots").withProperties(fillColor("#1A3C2E"), fillOpacity(0.18f)))
            listOf(
                Triple("health-low", "#C0392B", "health-low-fill"),
                Triple("health-mid", "#E3B341", "health-mid-fill"),
                Triple("health-high", "#2F855A", "health-high-fill"),
            ).forEach { (sourceId, color, layerId) ->
                s.addSource(GeoJsonSource(sourceId, FeatureCollection.fromFeatures(emptyList())))
                s.addLayer(
                    FillLayer(layerId, sourceId).withProperties(
                        fillColor(color),
                        fillOpacity(0.42f),
                        visibility(if (rgbOverlayEnabled) "visible" else "none"),
                    ),
                )
            }
            s.addLayer(LineLayer("plots-line", "plots").withProperties(lineColor("#1A3C2E"), lineWidth(2f)))

            s.addSource(GeoJsonSource("draft", FeatureCollection.fromFeatures(emptyList())))
            s.addLayer(FillLayer("draft-fill", "draft").withProperties(fillColor("#C8A227"), fillOpacity(0.28f)))
            s.addLayer(LineLayer("draft-line", "draft").withProperties(lineColor("#B8860B"), lineWidth(3f)))
        }.onFailure { ActivityLog.e("map", "layer setup failed", it) }
        redraw()
    }

    fun setSatelliteLayer(enabled: Boolean) {
        val map = mapLibre ?: run {
            status = "Map is still loading."
            return
        }
        val camera = map.cameraPosition
        satelliteEnabled = enabled
        runCatching {
            map.setStyle(Style.Builder().fromJson(mapStyleJson(enabled, satelliteDate))) { s ->
                setupLayers(s)
                map.animateCamera(CameraUpdateFactory.newCameraPosition(camera))
            }
        }.onFailure {
            satelliteEnabled = false
            status = "Could not change map imagery: ${it.message ?: "map style error"}"
            ActivityLog.e("map", "imagery style failed", it)
        }
    }

    @SuppressLint("MissingPermission")
    fun currentLocation(): LatLng? {
        if (!hasLocation()) {
            askLocation.launch(Manifest.permission.ACCESS_FINE_LOCATION)
            return null
        }
        return try {
            val lm = ctx.getSystemService(Context.LOCATION_SERVICE) as LocationManager
            val providers = listOf(LocationManager.GPS_PROVIDER, LocationManager.NETWORK_PROVIDER)
            val best: Location? = providers
                .mapNotNull { p -> runCatching { lm.getLastKnownLocation(p) }.getOrNull() }
                .maxByOrNull { it.time }
            best?.let { LatLng(it.latitude, it.longitude) }
        } catch (e: Throwable) {
            ActivityLog.e("map", "location failed", e)
            null
        }
    }

    fun focusSelected() {
        val map = mapLibre ?: return
        if (draft.isEmpty()) return
        val lat = draft.sumOf { it.latitude } / draft.size
        val lng = draft.sumOf { it.longitude } / draft.size
        runCatching { map.animateCamera(CameraUpdateFactory.newLatLngZoom(LatLng(lat, lng), 16.0)) }
    }

    // -------------------------------------------------------------- loading
    suspend fun loadPlots() {
        if (selectedFarmId <= 0) return
        val r = Api.get("/api/farms/$selectedFarmId/plots", cache = false)
        if (!r.ok) {
            status = r.error ?: "Could not load plots"
            return
        }
        plots = r.list("plots").ifEmpty { r.list("items") }
        val missionResult = Api.get(
            "/api/drone/missions",
            params = mapOf("farm_id" to selectedFarmId),
            cache = false,
        )
        if (missionResult.ok) {
            val scoreLists = mutableMapOf<String, MutableList<Double>>()
            missionResult.list().forEach { mission ->
                val score = mission.obj("rgb_health")?.optDouble("mean_vari") ?: return@forEach
                val plotId = mission.i("plot_id").toString()
                if (plotId != "0") scoreLists.getOrPut(plotId) { mutableListOf() }.add(score)
            }
            rgbVigorByPlot = scoreLists.mapValues { (_, values) -> values.average() }
        } else {
            rgbVigorByPlot = emptyMap()
        }
        selectedPlot = plots.firstOrNull()
        draft.clear()
        selectedPlot?.obj("geometry")?.let { geom ->
            val rings = geom.optJSONArray("coordinates")
            val ring = rings?.optJSONArray(0)
            if (ring != null) {
                for (i in 0 until ring.length()) {
                    val c = ring.optJSONArray(i) ?: continue
                    draft.add(LatLng(c.optDouble(1), c.optDouble(0)))
                }
            }
        }
        status = if (plots.isEmpty()) "No plots on this farm yet" else "${plots.size} plot(s) on this farm"
        redraw()
        focusSelected()
    }

    suspend fun loadFarms() {
        val r = Api.get("/api/farms", cache = false)
        if (!r.ok) {
            status = r.error ?: "Could not load farms"
            return
        }
        val farms = r.list("farms").ifEmpty { r.list("items") }
        if (farms.isEmpty()) {
            status = "No farms yet - create a farm first"
            return
        }
        selectedFarmId = farms.first().i("id")
        loadPlots()
    }

    fun save() {
        val plot = selectedPlot
        if (plot == null) {
            toast(ctx, "Select a plot first")
            return
        }
        if (draft.size < 3) {
            toast(ctx, "Add at least three corners")
            return
        }
        scope.launch {
            val points = JSONArray()
            draft.forEach { points.put(JSONObject().put("lat", it.latitude).put("lng", it.longitude)) }
            val r = Api.put("/api/plots/${plot.i("id")}/geometry", JSONObject().put("points", points))
            if (r.ok) {
                val ha = r.obj.obj("summary")?.optDouble("area_ha", 0.0) ?: geoAreaHa(draftPoints())
                status = "Saved: ${String.format("%.2f", ha)} ha"
                toast(ctx, "Boundary saved")
                loadPlots()
            } else {
                toast(ctx, r.error ?: "Could not save")
            }
        }
    }

    // ------------------------------------------------------------------ view
    AppScaffold("Farm Map", subtitle = "Walk your plot and save the corners") { pad ->
        Column(Modifier.padding(pad).fillMaxSize()) {
            AndroidView(
                modifier = Modifier.weight(1f).fillMaxWidth(),
                factory = { c ->
                    MapView(c).also { mv ->
                        mapView = mv
                        mv.onCreate(null)
                        mv.getMapAsync { map ->
                            mapLibre = map
                            runCatching {
                                map.animateCamera(
                                    CameraUpdateFactory.newLatLngZoom(LatLng(-1.2921, 36.8219), 13.0)
                                )
                            }
                            map.setStyle(Style.Builder().fromJson(mapStyleJson(false, satelliteDate))) { s ->
                                setupLayers(s)
                                scope.launch { loadFarms() }
                            }
                        }
                    }
                },
            )

            Surface(color = MaterialTheme.colorScheme.surface, tonalElevation = 2.dp) {
                Column(Modifier.fillMaxWidth().padding(12.dp)) {
                    Row(verticalAlignment = Alignment.CenterVertically, horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        Text("Map imagery", style = MaterialTheme.typography.labelLarge)
                        FilterChip(
                            selected = !satelliteEnabled,
                            onClick = { if (satelliteEnabled) setSatelliteLayer(false) },
                            label = { Text("Street") },
                        )
                        FilterChip(
                            selected = satelliteEnabled,
                            onClick = { if (!satelliteEnabled) setSatelliteLayer(true) },
                            label = { Text("Satellite") },
                        )
                    }
                    FilterChip(
                        selected = rgbOverlayEnabled,
                        onClick = {
                            rgbOverlayEnabled = !rgbOverlayEnabled
                            listOf("health-low-fill", "health-mid-fill", "health-high-fill").forEach { id ->
                                style?.getLayer(id)?.setProperties(
                                    visibility(if (rgbOverlayEnabled) "visible" else "none"),
                                )
                            }
                        },
                        label = { Text("RGB photo overlay") },
                    )
                    Text(
                        if (rgbOverlayEnabled) {
                            "Plot tint is an RGB greenness proxy from uploaded photos, not NDVI or diagnosis."
                        } else if (satelliteEnabled) {
                            "NASA Terra MODIS, $satelliteDate · about 250 m resolution; delayed and not live."
                        } else {
                            "Street tiles by OpenStreetMap contributors."
                        },
                        style = MaterialTheme.typography.labelSmall,
                        color = MaterialTheme.colorScheme.onSurfaceVariant,
                    )
                    Spacer(Modifier.height(8.dp))
                    Text(status, style = MaterialTheme.typography.bodySmall)
                    Spacer(Modifier.height(8.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        PrimaryButton("Add my position", Modifier.weight(1f), onClick = {
                            val loc = currentLocation()
                            if (loc == null) {
                                toast(ctx, "Waiting for GPS - enable location")
                            } else {
                                draft.add(loc)
                                status = "${draft.size} corner(s) - ${String.format("%.2f", geoAreaHa(draftPoints()))} ha"
                                redraw()
                                if (draft.size == 1) focusSelected()
                            }
                        })
                        MapSecondary("Undo", Modifier.weight(0.55f)) {
                            if (draft.isNotEmpty()) draft.removeAt(draft.size - 1)
                            status = "${draft.size} corner(s)"
                            redraw()
                        }
                    }
                    Spacer(Modifier.height(8.dp))
                    Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                        MapSecondary("Fit", Modifier.weight(0.5f)) { focusSelected() }
                        MapSecondary("Reload", Modifier.weight(0.6f)) { scope.launch { loadPlots() } }
                        PrimaryButton("Save boundary", Modifier.weight(1.4f)) { save() }
                    }
                }
            }
        }
    }

    val lifecycleOwner = LocalLifecycleOwner.current
    DisposableEffect(lifecycleOwner) {
        val observer = LifecycleEventObserver { _, event ->
            val mv = mapView ?: return@LifecycleEventObserver
            when (event) {
                Lifecycle.Event.ON_START -> mv.onStart()
                Lifecycle.Event.ON_RESUME -> mv.onResume()
                Lifecycle.Event.ON_PAUSE -> mv.onPause()
                Lifecycle.Event.ON_STOP -> mv.onStop()
                Lifecycle.Event.ON_DESTROY -> mv.onDestroy()
                else -> {}
            }
        }
        lifecycleOwner.lifecycle.addObserver(observer)
        onDispose {
            lifecycleOwner.lifecycle.removeObserver(observer)
            mapView?.onPause()
            mapView?.onStop()
        }
    }

    LaunchedEffect(Unit) {
        if (!hasLocation()) askLocation.launch(Manifest.permission.ACCESS_FINE_LOCATION)
    }
}

@Composable
private fun MapSecondary(label: String, modifier: Modifier = Modifier, onClick: () -> Unit) {
    Surface(
        modifier = modifier.height(46.dp),
        onClick = onClick,
        color = MaterialTheme.colorScheme.surfaceContainerHigh,
        shape = RoundedCornerShape(12.dp),
    ) {
        Row(
            Modifier.fillMaxWidth(),
            horizontalArrangement = Arrangement.Center,
            verticalAlignment = Alignment.CenterVertically,
        ) {
            Text(label, style = MaterialTheme.typography.labelLarge)
        }
    }
}
