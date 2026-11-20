package com.marcbantu.africa.ui.screens

import android.content.Intent
import android.net.Uri
import androidx.compose.foundation.background
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.items
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.Logout
import androidx.compose.material.icons.filled.AccountBalanceWallet
import androidx.compose.material.icons.filled.Agriculture
import androidx.compose.material.icons.filled.Map
import androidx.compose.material.icons.filled.BugReport
import androidx.compose.material.icons.filled.Calculate
import androidx.compose.material.icons.filled.DarkMode
import androidx.compose.material.icons.filled.DoneAll
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.Flight
import androidx.compose.material.icons.filled.Language
import androidx.compose.material.icons.filled.Notifications
import androidx.compose.material.icons.filled.NotificationsNone
import androidx.compose.material.icons.filled.OndemandVideo
import androidx.compose.material.icons.filled.Paid
import androidx.compose.material.icons.filled.Person
import androidx.compose.material.icons.filled.School
import androidx.compose.material.icons.filled.Settings
import androidx.compose.material.icons.filled.SmartToy
import androidx.compose.material.icons.filled.Storage
import androidx.compose.material.icons.filled.Sync
import androidx.compose.material.icons.filled.TaskAlt
import androidx.compose.material.icons.filled.Verified
import androidx.compose.material.icons.filled.WbSunny
import androidx.compose.material3.FilterChip
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
import androidx.compose.material3.Tab
import androidx.compose.material3.TabRow
import androidx.compose.material3.Text
import androidx.compose.runtime.Composable
import androidx.compose.runtime.getValue
import androidx.compose.runtime.mutableIntStateOf
import androidx.compose.runtime.mutableStateOf
import androidx.compose.runtime.remember
import androidx.compose.runtime.rememberCoroutineScope
import androidx.compose.runtime.setValue
import androidx.compose.ui.Alignment
import androidx.compose.ui.Modifier
import androidx.compose.ui.graphics.Brush
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.graphics.vector.ImageVector
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.BuildConfig
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.FarmStore
import com.marcbantu.africa.data.Session
import com.marcbantu.africa.data.b
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.money
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import kotlin.math.pow

// ============================================================ More (hub)

private data class MoreItem(val label: String, val desc: String, val icon: ImageVector, val tint: Color, val route: Route)

@Composable
fun MoreScreen() {
    val nav = LocalNav.current
    val sections = listOf(
        "Farm management" to listOf(
            MoreItem("My farms", "Farms, size, location", Icons.Default.Agriculture, GreenMid, Route.Farms),
            MoreItem("Farm map", "Plot boundaries and satellite imagery", Icons.Default.Map, GreenMid, Route.FarmMap),
            MoreItem("Records", "Daily farm activity log", Icons.Default.EditNote, GreenMid, Route.Records),
            MoreItem("Money", "Income, expenses, profit", Icons.Default.AccountBalanceWallet, Success, Route.Finance),
            MoreItem("Tasks", "Plan and track farm work", Icons.Default.TaskAlt, Info, Route.Tasks),
            MoreItem("Decision tools", "Gross margin, break-even, loans", Icons.Default.Calculate, Gold, Route.Decisions),
        ),
        "Drone & machinery" to listOf(
            MoreItem("Drone missions", "Record flights and upload imagery", Icons.Default.Flight, GreenMid, Route.DroneMissions),
            MoreItem("Tractor work planner", "Create operator-reviewed field plans", Icons.Default.Agriculture, Gold, Route.FieldPlanner),
        ),
        "Advice & learning" to listOf(
            MoreItem("Weather", "Forecast and farm advice", Icons.Default.WbSunny, Gold, Route.Weather),
            MoreItem("Pests & diseases", "Diagnose and treat", Icons.Default.BugReport, Danger, Route.Pest),
            MoreItem("Bantu AI", "Ask any farming question", Icons.Default.SmartToy, Gold, Route.Assistant),
            MoreItem("Learning hub", "Courses and community forum", Icons.Default.School, Info, Route.Learning),
            MoreItem("BantuTube", "Farming videos", Icons.Default.OndemandVideo, Danger, Route.Videos),
        ),
        "Account" to listOf(
            MoreItem("Marcbantu Coin", "Send, earn and spend MBC", Icons.Default.Paid, Gold, Route.Wallet),
            MoreItem("Notifications", "Alerts and reminders", Icons.Default.Notifications, Info, Route.Notifications),
            MoreItem("Profile", "Your details", Icons.Default.Person, GreenMid, Route.Profile),
            MoreItem("Settings", "Theme, data and sync", Icons.Default.Settings, TextMuted, Route.Settings),
        ),
    )
    AppScaffold("More", showBack = false) { pad ->
        ScrollColumn(pad) {
            AppCard(onClick = { nav.go(Route.Profile) }) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Avatar(Session.user.s("full_name"), 52.dp)
                    Spacer(Modifier.width(14.dp))
                    Column(Modifier.weight(1f)) {
                        Text(Session.user.s("full_name", default = "Farmer"), style = MaterialTheme.typography.titleMedium)
                        Text(Session.user.s("phone"), color = MaterialTheme.colorScheme.onSurfaceVariant)
                    }
                    Pill(titleCase(Session.user.s("subscription_tier", default = "starter")), Gold)
                }
            }
            sections.forEach { (title, items) ->
                Text(title, style = MaterialTheme.typography.titleSmall, color = MaterialTheme.colorScheme.onSurfaceVariant, modifier = Modifier.padding(top = 8.dp))
                items.chunked(2).forEach { row ->
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        row.forEach { m ->
                            AppCard(Modifier.weight(1f), onClick = { nav.go(m.route) }, padding = 14.dp) {
                                Box {
                                    IconTile(m.icon, m.tint, 40.dp)
                                    if (m.route == Route.Notifications && Badges.notifications > 0)
                                        androidx.compose.material3.Badge(Modifier.align(Alignment.TopEnd)) { Text("${Badges.notifications}") }
                                }
                                Spacer(Modifier.height(10.dp))
                                Text(m.label, style = MaterialTheme.typography.titleSmall)
                                Text(m.desc, style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant, maxLines = 2)
                            }
                        }
                        if (row.size == 1) Spacer(Modifier.weight(1f))
                    }
                }
            }
            Spacer(Modifier.height(80.dp))
        }
    }
}

// ============================================================ notifications

@Composable
fun NotificationsScreen() {
    val scope = rememberCoroutineScope()
    var key by remember { mutableIntStateOf(0) }
    val state = rememberLoad("notifs", key) { Api.get("/api/notifications", mapOf("limit" to 100), cache = true) }
    AppScaffold("Notifications", actions = {
        IconButton(onClick = {
            scope.launch { Api.post("/api/notifications/read-all"); Badges.refresh(); key++ }
        }) { Icon(Icons.Default.DoneAll, "Mark all read") }
    }) { pad ->
        Box(Modifier.padding(pad)) {
            Loaded(state) { r ->
                val list = r.list("notifications")
                if (list.isEmpty()) EmptyState("You're all caught up", "Weather, market and farm alerts will show here.", Icons.Default.NotificationsNone)
                else ListColumn {
                    items(list, key = { it.s("id") }) { n ->
                        val unread = n.s("read_at").isBlank()
                        ListRow(
                            n.s("title"), n.s("message") + "\n" + timeAgo(n.s("created_at")),
                            leading = { IconTile(notifIcon(n.s("type")), priorityColor(n.s("priority"))) },
                            trailing = { if (unread) Box(Modifier.width(10.dp).height(10.dp).background(Gold, RoundedCornerShape(50))) },
                            onClick = { if (unread) scope.launch { Api.post("/api/notifications/${n.s("id")}/read"); Badges.refresh(); key++ } },
                        )
                    }
                }
            }
        }
    }
}

private fun notifIcon(type: String): ImageVector = when (type) {
    "weather" -> Icons.Default.WbSunny
    "market" -> Icons.Default.AccountBalanceWallet
    "pest" -> Icons.Default.BugReport
    "learning" -> Icons.Default.School
    "finance" -> Icons.Default.AccountBalanceWallet
    "reminder" -> Icons.Default.TaskAlt
    else -> Icons.Default.Notifications
}

// ============================================================ profile

@Composable
fun ProfileScreen() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    val nav = LocalNav.current
    val state = rememberLoad("me") { Api.get("/api/farmers/me").also { r -> r.obj?.let { Session.updateUser(it) } } }
    var editing by remember { mutableStateOf(false) }
    var confirmLogout by remember { mutableStateOf(false) }
    AppScaffold("Profile") { pad ->
        Box(Modifier.padding(pad)) {
            Loaded(state) { r ->
                val u = r.obj ?: Session.user
                ScrollColumn {
                    Box(Modifier.fillMaxWidth().background(Brush.linearGradient(listOf(GreenDeep, GreenMid)), RoundedCornerShape(24.dp)).padding(20.dp)) {
                        Column(horizontalAlignment = Alignment.CenterHorizontally, modifier = Modifier.fillMaxWidth()) {
                            Avatar(u.s("full_name"), 80.dp, Gold)
                            Spacer(Modifier.height(10.dp))
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                Text(u.s("full_name"), style = MaterialTheme.typography.titleLarge, color = Color.White)
                                if (u.b("verified")) { Spacer(Modifier.width(6.dp)); Icon(Icons.Default.Verified, "Verified", tint = Gold) }
                            }
                            Text(u.s("phone"), color = Color.White.copy(alpha = .8f))
                            Spacer(Modifier.height(8.dp))
                            Pill("${titleCase(u.s("subscription_tier", default = "starter"))} plan", Gold)
                        }
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                        StatCard("Farms", u.i("farm_count").toString(), Icons.Default.Agriculture, GreenMid, Modifier.weight(1f))
                        StatCard("Records", u.i("record_count").toString(), Icons.Default.EditNote, Info, Modifier.weight(1f))
                        StatCard("Enterprises", u.i("enterprise_count").toString(), Icons.Default.Storage, Gold, Modifier.weight(1f))
                    }
                    AppCard {
                        KeyValue("Email", u.s("email", default = "—"))
                        KeyValue("County", u.s("county", default = "—"))
                        KeyValue("Location", u.s("location", default = "—"))
                        KeyValue("Country", u.s("country", default = "—"))
                        KeyValue("Language", when (u.s("language")) { "sw" -> "Kiswahili"; "fr" -> "Français"; "am" -> "Amharic"; else -> "English" })
                        KeyValue("Member since", shortDate(u.s("created_at")))
                    }
                    PrimaryButton("Edit profile") { editing = true }
                    OutlinedButton(onClick = { nav.go(Route.Settings) }, Modifier.fillMaxWidth()) { Text("Settings") }
                    OutlinedButton(onClick = { confirmLogout = true }, Modifier.fillMaxWidth()) {
                        Icon(Icons.AutoMirrored.Filled.Logout, null, tint = Danger); Spacer(Modifier.width(8.dp)); Text("Log out", color = Danger)
                    }
                }
                if (editing && u != null) EditProfile(u, { editing = false }) { scope.launch { state.load(pull = true) } }
            }
        }
    }
    if (confirmLogout) ConfirmDialog("Log out?", "Unsynced offline changes on this device will be discarded.", "Log out", { confirmLogout = false }) {
        scope.launch { runCatching { Api.post("/api/auth/logout") } }
        Session.signOut(); FarmStore.clear(); Api.clearCache(); Api.clearQueue()
        toast(ctx, "Logged out")
    }
}

@Composable
private fun EditProfile(u: org.json.JSONObject, onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var name by remember { mutableStateOf(u.s("full_name")) }
    var email by remember { mutableStateOf(u.s("email")) }
    var county by remember { mutableStateOf(u.s("county")) }
    var location by remember { mutableStateOf(u.s("location")) }
    var language by remember { mutableStateOf(u.s("language", default = "en")) }
    var busy by remember { mutableStateOf(false) }
    FormSheet("Edit profile", onDismiss) {
        Field(name, { name = it }, "Full name")
        Field(email, { email = it }, "Email", keyboard = KeyboardType.Email)
        Field(county, { county = it }, "County")
        Field(location, { location = it }, "Village / location")
        Dropdown("Language", listOf("en" to "English", "sw" to "Kiswahili", "fr" to "Français", "am" to "Amharic"), language, { language = it })
        PrimaryButton("Save", loading = busy, enabled = name.trim().length >= 2) {
            scope.launch {
                busy = true
                val r = Api.put("/api/farmers/me", jsonOf("full_name" to name.trim(), "email" to email.trim(), "county" to county.trim(),
                    "location" to location.trim(), "language" to language))
                busy = false
                reportSave(ctx, r, "Profile updated")
                if (r.ok) { r.obj?.let { Session.updateUser(it) }; onSaved(); onDismiss() }
            }
        }
    }
}

// ============================================================ settings

@Composable
fun SettingsScreen() {
    val ctx = LocalContext.current
    val nav = LocalNav.current
    val scope = rememberCoroutineScope()
    AppScaffold("Settings") { pad ->
        ScrollColumn(pad) {
            AppCard {
                Row(verticalAlignment = Alignment.CenterVertically) { Icon(Icons.Default.DarkMode, null); Spacer(Modifier.width(10.dp)); Text("Appearance", style = MaterialTheme.typography.titleSmall) }
                Spacer(Modifier.height(10.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    listOf("system" to "System", "light" to "Light", "dark" to "Dark").forEach { (v, l) ->
                        FilterChip(Session.themeMode == v, { Session.setTheme(v) }, { Text(l) })
                    }
                }
            }
            AppCard {
                Row(verticalAlignment = Alignment.CenterVertically) { Icon(Icons.Default.Sync, null); Spacer(Modifier.width(10.dp)); Text("Offline & sync", style = MaterialTheme.typography.titleSmall) }
                Spacer(Modifier.height(6.dp))
                KeyValue("Connection", if (Api.online) "Online" else "Offline")
                KeyValue("Changes waiting to sync", Api.pendingSync.toString())
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(onClick = { scope.launch { val n = Api.flushQueue(); toast(ctx, "Synced $n change(s)") } }) { Text("Sync now") }
                    OutlinedButton(onClick = { Api.clearCache(); toast(ctx, "Offline cache cleared") }) { Text("Clear cache") }
                }
            }
            AppCard {
                Row(verticalAlignment = Alignment.CenterVertically) { Icon(Icons.Default.BugReport, null); Spacer(Modifier.width(10.dp)); Text("Diagnostics", style = MaterialTheme.typography.titleSmall) }
                Spacer(Modifier.height(6.dp))
                KeyValue("Log lines captured", ActivityLog.entries.size.toString())
                KeyValue("Log file", ActivityLog.logFile()?.let { "${it.name} (${it.length() / 1024} KB)" } ?: "not initialised")
                Spacer(Modifier.height(8.dp))
                Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                    OutlinedButton(onClick = { nav.go(Route.Logs) }) { Text("Open activity log") }
                    OutlinedButton(onClick = { ActivityLog.clear(); toast(ctx, "Activity log cleared") }) { Text("Clear log") }
                }
                Spacer(Modifier.height(4.dp))
                Text(
                    "Every API call, parse failure, crash and sync event is recorded here. Share it when something looks wrong.",
                    style = MaterialTheme.typography.labelSmall,
                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                )
            }
            AppCard {
                Row(verticalAlignment = Alignment.CenterVertically) { Icon(Icons.Default.Language, null); Spacer(Modifier.width(10.dp)); Text("About", style = MaterialTheme.typography.titleSmall) }
                Spacer(Modifier.height(6.dp))
                KeyValue("Version", BuildConfig.VERSION_NAME)
                KeyValue("Server", Api.BASE.removePrefix("https://"))
                HorizontalDivider(Modifier.padding(vertical = 8.dp))
                listOf("Website" to BuildConfig.WEB_BASE, "Privacy policy" to "${BuildConfig.WEB_BASE}/privacy.html",
                    "Terms of service" to "${BuildConfig.WEB_BASE}/terms.html", "Contact us" to "${BuildConfig.WEB_BASE}/contact.html").forEach { (l, url) ->
                    androidx.compose.material3.TextButton(onClick = { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(url))) }) { Text(l) }
                }
            }
        }
    }
}

// ============================================================ decision tools (work fully offline)

@Composable
fun DecisionsScreen() {
    var tab by remember { mutableIntStateOf(0) }
    AppScaffold("Decision tools", subtitle = "Works offline") { pad ->
        Column(Modifier.padding(pad)) {
            TabRow(selectedTabIndex = tab, containerColor = MaterialTheme.colorScheme.surface) {
                listOf("Gross margin", "Break-even", "Loan").forEachIndexed { i, l -> Tab(tab == i, { tab = i }, text = { Text(l) }) }
            }
            when (tab) { 0 -> GrossMargin(); 1 -> BreakEven(); else -> Loan() }
        }
    }
}

private fun String.num() = replace(",", "").toDoubleOrNull() ?: 0.0

@Composable
private fun GrossMargin() {
    var area by remember { mutableStateOf("1") }
    var yieldPer by remember { mutableStateOf("") }
    var price by remember { mutableStateOf("") }
    var seed by remember { mutableStateOf("") }
    var fert by remember { mutableStateOf("") }
    var chem by remember { mutableStateOf("") }
    var labour by remember { mutableStateOf("") }
    var other by remember { mutableStateOf("") }
    val revenue = area.num() * yieldPer.num() * price.num()
    val costs = (seed.num() + fert.num() + chem.num() + labour.num() + other.num()) * area.num()
    val gm = revenue - costs
    ScrollColumn {
        Text("Is this crop worth it? Enter values per acre.", color = MaterialTheme.colorScheme.onSurfaceVariant)
        Field(area, { area = it }, "Acres", keyboard = KeyboardType.Decimal)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(yieldPer, { yieldPer = it }, "Yield / acre (kg)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(price, { price = it }, "Price / kg", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
        }
        Text("Variable costs per acre (KES)", style = MaterialTheme.typography.titleSmall)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(seed, { seed = it }, "Seed", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(fert, { fert = it }, "Fertilizer", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(chem, { chem = it }, "Chemicals", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(labour, { labour = it }, "Labour", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
        }
        Field(other, { other = it }, "Other (transport, bags…)", keyboard = KeyboardType.Decimal)
        ResultCard(listOf("Total revenue" to money(revenue), "Total variable costs" to money(costs),
            "Gross margin per acre" to money(if (area.num() > 0) gm / area.num() else 0.0),
            "Return on costs" to if (costs > 0) String.format("%.0f%%", gm / costs * 100) else "—"),
            headline = "Gross margin", value = money(gm), good = gm >= 0)
    }
}

@Composable
private fun BreakEven() {
    var fixed by remember { mutableStateOf("") }
    var price by remember { mutableStateOf("") }
    var variable by remember { mutableStateOf("") }
    var expected by remember { mutableStateOf("") }
    val margin = price.num() - variable.num()
    val units = if (margin > 0) fixed.num() / margin else 0.0
    ScrollColumn {
        Text("How much must you sell to cover your costs?", color = MaterialTheme.colorScheme.onSurfaceVariant)
        Field(fixed, { fixed = it }, "Fixed costs (KES) – rent, equipment, housing", keyboard = KeyboardType.Decimal)
        Field(price, { price = it }, "Selling price per unit", keyboard = KeyboardType.Decimal)
        Field(variable, { variable = it }, "Variable cost per unit", keyboard = KeyboardType.Decimal)
        Field(expected, { expected = it }, "Expected units sold (optional)", keyboard = KeyboardType.Decimal)
        val profit = expected.num() * margin - fixed.num()
        ResultCard(buildList {
            add("Contribution per unit" to money(margin))
            add("Break-even sales value" to money(units * price.num()))
            if (expected.num() > 0) {
                add("Profit at expected sales" to money(profit))
                add("Margin of safety" to if (expected.num() > 0) String.format("%.0f%%", (expected.num() - units) / expected.num() * 100) else "—")
            }
        }, headline = "Break-even point", value = if (margin > 0) "${fmtNum(kotlin.math.ceil(units))} units" else "Price must exceed cost",
            good = margin > 0 && (expected.num() == 0.0 || profit >= 0))
    }
}

@Composable
private fun Loan() {
    var principal by remember { mutableStateOf("") }
    var rate by remember { mutableStateOf("14") }
    var months by remember { mutableStateOf("12") }
    var income by remember { mutableStateOf("") }
    val p = principal.num(); val n = months.num().toInt().coerceAtLeast(1); val r = rate.num() / 100 / 12
    val payment = if (r > 0) p * r * (1 + r).pow(n) / ((1 + r).pow(n) - 1) else p / n
    val total = payment * n
    val ratio = if (income.num() > 0) payment / income.num() else 0.0
    ScrollColumn {
        Text("Can you afford this loan?", color = MaterialTheme.colorScheme.onSurfaceVariant)
        Field(principal, { principal = it }, "Loan amount (KES)", keyboard = KeyboardType.Decimal)
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(rate, { rate = it }, "Interest % / year", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(months, { months = it }, "Months", Modifier.weight(1f), keyboard = KeyboardType.Number)
        }
        Field(income, { income = it }, "Your monthly farm profit (KES)", keyboard = KeyboardType.Decimal)
        ResultCard(buildList {
            add("Total repayment" to money(total))
            add("Total interest" to money(total - p))
            if (ratio > 0) add("Share of monthly profit" to String.format("%.0f%%", ratio * 100))
        }, headline = "Monthly repayment", value = money(if (p > 0) payment else 0.0), good = ratio == 0.0 || ratio <= .4,
            note = when {
                ratio == 0.0 -> null
                ratio <= .3 -> "✅ Comfortable – repayment is under 30% of your profit."
                ratio <= .5 -> "⚠️ Tight – consider a longer term or a smaller amount."
                else -> "❌ Risky – repayment takes more than half of your profit."
            })
    }
}

@Composable
private fun ResultCard(rows: List<Pair<String, String>>, headline: String, value: String, good: Boolean, note: String? = null) {
    AppCard {
        Text(headline, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Text(value, style = MaterialTheme.typography.headlineMedium, color = if (good) Success else Danger, fontWeight = FontWeight.Bold)
        HorizontalDivider(Modifier.padding(vertical = 8.dp))
        rows.forEach { (k, v) -> KeyValue(k, v) }
        if (note != null) { Spacer(Modifier.height(8.dp)); Text(note) }
    }
}
