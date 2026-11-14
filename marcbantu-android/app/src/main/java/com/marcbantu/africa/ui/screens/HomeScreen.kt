package com.marcbantu.africa.ui.screens

import android.Manifest
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.horizontalScroll
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxSize
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.statusBarsPadding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.rememberScrollState
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.foundation.verticalScroll
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.TrendingDown
import androidx.compose.material.icons.automirrored.filled.TrendingUp
import androidx.compose.material.icons.filled.Agriculture
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.BugReport
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.OndemandVideo
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.Savings
import androidx.compose.material.icons.filled.SmartToy
import androidx.compose.material.icons.filled.TaskAlt
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.Badge
import androidx.compose.material3.BadgedBox
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
import androidx.compose.material3.pulltorefresh.PullToRefreshBox
import androidx.compose.material3.ExperimentalMaterial3Api
import androidx.compose.runtime.Composable
import androidx.compose.runtime.LaunchedEffect
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.draw.clip
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.style.TextAlign
import androidx.compose.ui.text.style.TextOverflow
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.ApiResult
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.b
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.money
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import java.util.Calendar

@OptIn(ExperimentalMaterial3Api::class)
@Composable
fun HomeScreen() {
    val nav = LocalNav.current
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val dash = rememberLoad("dash") { Api.get("/api/farmers/dashboard") }
    var weather by remember { mutableStateOf<ApiResult?>(null) }

    suspend fun loadWeather() {
        val loc = lastKnownLocation(ctx)
        weather = Api.get("/api/weather", mapOf("lat" to loc?.latitude, "lon" to loc?.longitude, "days" to 3))
    }
    val perm = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        scope.launch { loadWeather() }
    }
    LaunchedEffect(Unit) {
        perm.launch(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION, Manifest.permission.ACCESS_FINE_LOCATION))
    }

    PullToRefreshBox(isRefreshing = dash.refreshing, onRefresh = {
        scope.launch { dash.load(pull = true); loadWeather(); Badges.refresh() }
    }) {
        Column(Modifier.fillMaxSize().verticalScroll(rememberScrollState())) {
            Header()
            val d = dash.result?.obj
            Column(Modifier.padding(horizontal = 16.dp).padding(top = 4.dp, bottom = 32.dp), verticalArrangement = Arrangement.spacedBy(12.dp)) {
                when {
                    dash.loading && d == null -> LoadingBox(Modifier.fillMaxWidth().height(200.dp))
                    dash.result?.ok == false -> ErrorState(dash.result?.error ?: "Error") { scope.launch { dash.load() } }
                    else -> {
                        if (dash.result?.fromCache == true) OfflineBanner()
                        WeatherCard(weather) { nav.go(Route.Weather) }
                        QuickActions()
                        if (d.b("needs_setup")) SetupCard { nav.go(Route.Farms) } else DashboardBody(d)
                    }
                }
            }
        }
    }
}

@Composable
private fun Header() {
    val nav = LocalNav.current
    val hour = Calendar.getInstance().get(Calendar.HOUR_OF_DAY)
    val greet = when { hour < 12 -> "Good morning"; hour < 17 -> "Good afternoon"; else -> "Good evening" }
    Box(
        Modifier.fillMaxWidth()
            .background(Brush.verticalGradient(listOf(GreenDeep, GreenMid)), RoundedCornerShape(bottomStart = 28.dp, bottomEnd = 28.dp))
            .statusBarsPadding().padding(start = 20.dp, end = 8.dp, top = 12.dp, bottom = 24.dp)
    ) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Column(Modifier.weight(1f)) {
                Text("$greet,", color = Color.White.copy(alpha = .8f), style = MaterialTheme.typography.bodyLarge)
                Text("${Session.firstName} 👋", color = Color.White, style = MaterialTheme.typography.headlineSmall)
                val county = Session.user.s("county", "location")
                if (county.isNotBlank()) Text("📍 $county", color = Gold, style = MaterialTheme.typography.labelLarge)
            }
            IconButton(onClick = { nav.go(Route.Notifications) }) {
                BadgedBox(badge = { if (Badges.notifications > 0) Badge { Text("${Badges.notifications}") } }) {
                    Icon(Icons.Default.Notifications, "Notifications", tint = Color.White)
                }
            }
            IconButton(onClick = { nav.go(Route.Profile) }) { Icon(Icons.Default.Person, "Profile", tint = Color.White) }
        }
    }
}

@Composable
private fun WeatherCard(r: ApiResult?, onClick: () -> Unit) {
    val w = r?.obj
    val cur = w.obj("current")
    AppCard(onClick = onClick) {
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(weatherEmoji(cur.s("icon", "condition")), style = MaterialTheme.typography.displaySmall)
            Spacer(Modifier.width(14.dp))
            Column(Modifier.weight(1f)) {
                if (cur == null) {
                    Text("Weather", style = MaterialTheme.typography.titleMedium)
                    Text(if (r == null) "Loading forecast…" else "Tap to view forecast", color = MaterialTheme.colorScheme.onSurfaceVariant)
                } else {
                    Text("${cur.d("temperature").toInt()}°C · ${cur.s("condition")}", style = MaterialTheme.typography.titleMedium)
                    Text("${w.obj("location").s("name", default = "Your area")} · Humidity ${cur.i("humidity")}%",
                        color = MaterialTheme.colorScheme.onSurfaceVariant, style = MaterialTheme.typography.bodySmall)
                }
            }
        }
        w.arr("advice").firstOrNull()?.let { a ->
            Spacer(Modifier.height(10.dp))
            Row(Modifier.fillMaxWidth().clip(RoundedCornerShape(10.dp)).background(priorityColor(a.s("priority")).copy(alpha = .1f)).padding(10.dp)) {
                Text("💡 " + a.s("message"), style = MaterialTheme.typography.bodySmall, maxLines = 3, overflow = TextOverflow.Ellipsis)
            }
        }
    }
}

@Composable
private fun QuickActions() {
    val nav = LocalNav.current
    val items = listOf(
        Triple("Record", Icons.Default.EditNote, Route.Records),
        Triple("Money", Icons.Default.AccountBalanceWallet, Route.Finance),
        Triple("Tasks", Icons.Default.TaskAlt, Route.Tasks),
        Triple("Pest scan", Icons.Default.BugReport, Route.Pest),
        Triple("Ask AI", Icons.Default.SmartToy, Route.Assistant),
        Triple("BantuTube", Icons.Default.OndemandVideo, Route.Videos),
        Triple("Weather", Icons.Default.WbSunny, Route.Weather),
        Triple("Farms", Icons.Default.Agriculture, Route.Farms),
    )
    Row(Modifier.horizontalScroll(rememberScrollState()), horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        items.forEach { (label, icon, route) -> QuickAction(label, icon) { nav.go(route) } }
    }
}

@Composable
fun QuickAction(label: String, icon: ImageVector, onClick: () -> Unit) {
    Column(Modifier.width(74.dp).clip(RoundedCornerShape(14.dp)).clickable(onClick = onClick).padding(vertical = 6.dp),
        horizontalAlignment = Alignment.CenterHorizontally) {
        Box(Modifier.size(52.dp).clip(RoundedCornerShape(16.dp)).background(MaterialTheme.colorScheme.secondaryContainer),
            contentAlignment = Alignment.Center) {
            Icon(icon, null, tint = MaterialTheme.colorScheme.primary)
        }
        Spacer(Modifier.height(6.dp))
        Text(label, style = MaterialTheme.typography.labelSmall, textAlign = TextAlign.Center, maxLines = 1)
    }
}

@Composable
private fun SetupCard(onClick: () -> Unit) {
    AppCard {
        Text("🌱 Let's set up your farm", style = MaterialTheme.typography.titleMedium)
        Spacer(Modifier.height(6.dp))
        Text("Add your first farm to start tracking records, money, tasks and get tailored advice.",
            color = MaterialTheme.colorScheme.onSurfaceVariant)
        Spacer(Modifier.height(12.dp))
        GoldButton("Add my farm", onClick = onClick)
    }
}

@Composable
private fun DashboardBody(d: org.json.JSONObject?) {
    val nav = LocalNav.current
    val f = d.obj("finance")
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        StatCard("Income this month", money(f.d("this_month_income")), Icons.AutoMirrored.Filled.TrendingUp, Success, Modifier.weight(1f),
            sub = pct(f.d("income_change_pct")), onClick = { nav.go(Route.Finance) })
        StatCard("Expenses this month", money(f.d("this_month_expenses")), Icons.AutoMirrored.Filled.TrendingDown, Danger, Modifier.weight(1f),
            sub = pct(f.d("expense_change_pct")), onClick = { nav.go(Route.Finance) })
    }
    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
        StatCard("Profit this month", money(f.d("this_month_profit")), Icons.Default.Savings, Gold, Modifier.weight(1f), onClick = { nav.go(Route.Finance) })
        StatCard("Pending tasks", d.i("pending_tasks").toString(), Icons.Default.TaskAlt, Info, Modifier.weight(1f),
            sub = "${d.i("farms")} farm(s) · ${d.i("enterprises")} enterprise(s)", onClick = { nav.go(Route.Tasks) })
    }

    val prices = d.arr("market_prices")
    if (prices.isNotEmpty()) {
        SectionTitle("Market prices", "See all") { nav.go(Route.Market) }
        AppCard(padding = 12.dp) {
            prices.take(5).forEach { p ->
                Row(Modifier.fillMaxWidth().padding(vertical = 6.dp), verticalAlignment = Alignment.CenterVertically) {
                    Column(Modifier.weight(1f)) {
                        Text(titleCase(p.s("crop")), fontWeight = FontWeight.SemiBold)
                        Text(p.s("market"), style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    Text("${money(p.d("price"))}/${p.s("unit", default = "kg")}", fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.primary)
                }
            }
        }
    }

    val records = d.arr("recent_records")
    SectionTitle("Recent records", "View all") { nav.go(Route.Records) }
    if (records.isEmpty()) Text("No records yet – tap Record above to log farm activity.", color = MaterialTheme.colorScheme.onSurfaceVariant)
    records.take(4).forEach { r ->
        ListRow(r.s("activity", "description", default = titleCase(r.s("record_type"))),
            "${titleCase(r.s("record_type"))} · ${shortDate(r.s("record_date"))}",
            leading = { IconTile(Icons.Default.EditNote, GreenMid) },
            trailing = { if (r.d("quantity") > 0) Text("${r.d("quantity").let { if (it % 1 == 0.0) it.toInt().toString() else it.toString() }} ${r.s("unit")}") })
    }

    val tx = d.arr("recent_transactions")
    if (tx.isNotEmpty()) {
        SectionTitle("Recent transactions", "View all") { nav.go(Route.Finance) }
        tx.take(4).forEach { t -> TransactionRow(t) }
    }
}

private fun pct(v: Double): String? = if (v == 0.0) null else (if (v > 0) "▲ " else "▼ ") + String.format("%.0f%% vs last month", kotlin.math.abs(v))

@Composable
fun TransactionRow(t: org.json.JSONObject) {
    val income = t.s("type") == "income"
    ListRow(
        t.s("description", default = titleCase(t.s("category"))),
        "${titleCase(t.s("category"))} · ${shortDate(t.s("transaction_date"))}",
        leading = { IconTile(if (income) Icons.AutoMirrored.Filled.TrendingUp else Icons.AutoMirrored.Filled.TrendingDown, if (income) Success else Danger) },
        trailing = {
            Text((if (income) "+" else "−") + money(t.d("amount")), color = if (income) Success else Danger, fontWeight = FontWeight.Bold)
        },
    )
}

fun weatherEmoji(code: String): String {
    val c = code.lowercase()
    return when {
        "thunder" in c || "storm" in c -> "⛈️"
        "rain" in c || "drizzle" in c || "shower" in c -> "🌧️"
        "snow" in c -> "❄️"
        "fog" in c || "mist" in c -> "🌫️"
        "partly" in c || "few" in c -> "⛅"
        "cloud" in c || "overcast" in c -> "☁️"
        "clear" in c || "sun" in c -> "☀️"
        else -> "🌤️"
    }
}
