package com.marcbantu.africa.ui.screens

import android.Manifest
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.Canvas
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.automirrored.filled.TrendingDown
import androidx.compose.material.icons.automirrored.filled.TrendingUp
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Agriculture
import androidx.compose.material.icons.filled.CheckCircle
import androidx.compose.material.icons.filled.EditNote
import androidx.compose.material.icons.filled.MyLocation
import androidx.compose.material.icons.filled.RadioButtonUnchecked
import androidx.compose.material.icons.filled.Savings
import androidx.compose.material.icons.filled.TaskAlt
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.FilterChip
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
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
import androidx.compose.ui.geometry.CornerRadius
import androidx.compose.ui.geometry.Offset
import androidx.compose.ui.geometry.Size
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.text.style.TextDecoration
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.FarmStore
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.money
import com.marcbantu.africa.data.obj
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.data.todayIso
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch

/** Farm ids are integers server-side. */
fun farmIdOf(id: String): Any = id.toIntOrNull() ?: id

@Composable
private fun NeedFarm() {
    val nav = LocalNav.current
    EmptyState("Add a farm first", "Records, money and tasks are linked to a farm.", Icons.Default.Agriculture) {
        GoldButton("Add farm") { nav.go(Route.Farms) }
    }
}

// ============================================================ farms

@Composable
fun FarmsScreen() {
    var adding by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    val state = rememberLoad("farms", key) { FarmStore.refresh() }
    AppScaffold("My farms", fab = {
        ExtendedFloatingActionButton(onClick = { adding = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Add farm") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            Loaded(state) {
                val farms = FarmStore.farms
                if (farms.isEmpty()) EmptyState("No farms yet", "Add your farm to unlock records, finance, tasks and local advice.", Icons.Default.Agriculture)
                else ListColumn {
                    items(farms) { f ->
                        AppCard {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                IconTile(Icons.Default.Agriculture, GreenMid)
                                Spacer(Modifier.width(12.dp))
                                Column(Modifier.weight(1f)) {
                                    Text(f.s("name"), style = MaterialTheme.typography.titleMedium)
                                    Text(listOf(
                                        if (f.d("size_acres") > 0) "${f.d("size_acres")} acres" else "",
                                        titleCase(f.s("irrigation_type")), f.s("soil_type"),
                                    ).filter { it.isNotBlank() }.joinToString(" · "), style = MaterialTheme.typography.bodySmall,
                                        color = MaterialTheme.colorScheme.onSurfaceVariant)
                                }
                                if (FarmStore.selected?.s("id") == f.s("id")) Pill("Active", Success)
                                else OutlinedButton(onClick = { FarmStore.selectedId = f.s("id") }) { Text("Use") }
                            }
                            Spacer(Modifier.height(10.dp))
                            Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                                Pill("${f.i("plot_count")} plots"); Pill("${f.i("enterprise_count")} enterprises"); Pill("${f.i("record_count")} records")
                            }
                        }
                    }
                }
            }
        }
    }
    if (adding) FarmForm({ adding = false }) { key++ }
}

@Composable
private fun FarmForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var name by remember { mutableStateOf("") }
    var size by remember { mutableStateOf("") }
    var soil by remember { mutableStateOf("") }
    var irrigation by remember { mutableStateOf("rain-fed") }
    var water by remember { mutableStateOf("") }
    var notes by remember { mutableStateOf("") }
    var lat by remember { mutableStateOf<Double?>(null) }
    var lon by remember { mutableStateOf<Double?>(null) }
    var busy by remember { mutableStateOf(false) }
    val perm = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) {
        lastKnownLocation(ctx)?.let { lat = it.latitude; lon = it.longitude } ?: toast(ctx, "Location unavailable – turn on GPS and try again")
    }
    FormSheet("Add farm", onDismiss) {
        Field(name, { name = it }, "Farm name")
        Field(size, { size = it }, "Size (acres)", keyboard = KeyboardType.Decimal)
        Field(soil, { soil = it }, "Soil type (e.g. loam, clay)")
        Dropdown("Irrigation", opts("rain-fed", "drip", "sprinkler", "furrow", "borehole", "other"), irrigation, { irrigation = it })
        Field(water, { water = it }, "Water source (optional)")
        Field(notes, { notes = it }, "Notes (optional)", singleLine = false, minLines = 2)
        OutlinedButton(onClick = { perm.launch(arrayOf(Manifest.permission.ACCESS_FINE_LOCATION, Manifest.permission.ACCESS_COARSE_LOCATION)) }, Modifier.fillMaxWidth()) {
            Icon(Icons.Default.MyLocation, null); Spacer(Modifier.width(8.dp))
            Text(if (lat != null) String.format("📍 %.4f, %.4f", lat, lon) else "Use my current location (GPS)")
        }
        PrimaryButton("Save farm", loading = busy, enabled = name.isNotBlank()) {
            scope.launch {
                busy = true
                val r = Api.post("/api/farms", jsonOf("name" to name.trim(), "size_acres" to size.toDoubleOrNull(), "soil_type" to soil.trim(),
                    "irrigation_type" to irrigation, "water_source" to water.trim(), "notes" to notes.trim(), "latitude" to lat, "longitude" to lon))
                busy = false
                reportSave(ctx, r, "Farm added")
                if (r.ok) { r.obj?.s("id")?.let { FarmStore.selectedId = it }; onSaved(); onDismiss() }
            }
        }
    }
}

// ============================================================ records

private val RECORD_TYPES = listOf("crop_activity", "livestock", "poultry", "input", "harvest", "sale", "expense", "observation", "other")

@Composable
fun RecordsScreen() {
    var adding by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    var type by remember { mutableStateOf("") }
    val state = rememberLoad("records", key, type) { Api.get("/api/records", mapOf("type" to type, "page_size" to 100)) }
    AppScaffold("Farm records", fab = {
        if (FarmStore.farms.isNotEmpty()) ExtendedFloatingActionButton(onClick = { adding = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Add record") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            if (FarmStore.loaded && FarmStore.farms.isEmpty()) { NeedFarm(); return@Column }
            androidx.compose.foundation.lazy.LazyRow(contentPadding = androidx.compose.foundation.layout.PaddingValues(horizontal = 16.dp, vertical = 8.dp),
                horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                item { FilterChip(type == "", { type = "" }, { Text("All") }) }
                items(RECORD_TYPES) { t -> FilterChip(type == t, { type = t }, { Text(titleCase(t)) }) }
            }
            Loaded(state) { r ->
                val list = r.list("records")
                if (list.isEmpty()) EmptyState("No records", "Log planting, spraying, feeding, harvests and more. Works offline too.", Icons.Default.EditNote)
                else ListColumn {
                    items(list) { rec ->
                        ListRow(
                            rec.s("activity", "description", default = titleCase(rec.s("record_type"))),
                            listOf(titleCase(rec.s("record_type")), rec.s("farm_name"), rec.s("enterprise_name"), shortDate(rec.s("record_date")))
                                .filter { it.isNotBlank() }.joinToString(" · ") + rec.s("notes", "description").let { if (it.isBlank() || it == rec.s("activity")) "" else "\n$it" },
                            leading = { IconTile(Icons.Default.EditNote, GreenMid) },
                            trailing = {
                                Column(horizontalAlignment = Alignment.End) {
                                    if (rec.d("quantity") > 0) Text("${fmtNum(rec.d("quantity"))} ${rec.s("unit")}", fontWeight = FontWeight.SemiBold)
                                    if (rec.d("cost") > 0) Text("−" + money(rec.d("cost")), color = Danger, style = MaterialTheme.typography.labelMedium)
                                    if (rec.d("revenue") > 0) Text("+" + money(rec.d("revenue")), color = Success, style = MaterialTheme.typography.labelMedium)
                                }
                            },
                        )
                    }
                }
            }
        }
    }
    if (adding) RecordForm({ adding = false }) { key++ }
}

fun fmtNum(v: Double) = if (v % 1.0 == 0.0) v.toLong().toString() else String.format("%.2f", v)

@Composable
private fun RecordForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var farm by remember { mutableStateOf(FarmStore.selected?.s("id").orEmpty()) }
    var type by remember { mutableStateOf("crop_activity") }
    var activity by remember { mutableStateOf("") }
    var qty by remember { mutableStateOf("") }
    var unit by remember { mutableStateOf("") }
    var cost by remember { mutableStateOf("") }
    var revenue by remember { mutableStateOf("") }
    var date by remember { mutableStateOf(todayIso()) }
    var notes by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    FormSheet("New farm record", onDismiss) {
        Dropdown("Farm", FarmStore.options, farm, { farm = it })
        Dropdown("Record type", opts(*RECORD_TYPES.toTypedArray()), type, { type = it })
        Field(activity, { activity = it }, "Activity (e.g. Planting, Spraying, Milking)")
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(qty, { qty = it }, "Quantity", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(unit, { unit = it }, "Unit", Modifier.weight(1f), placeholder = "kg, litres…")
        }
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(cost, { cost = it }, "Cost (KES)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Field(revenue, { revenue = it }, "Revenue (KES)", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
        }
        DateField(date, { date = it })
        Field(notes, { notes = it }, "Notes", singleLine = false, minLines = 2)
        if (!Api.online) Text("You're offline – this record will be saved and synced automatically.", color = Info, style = MaterialTheme.typography.bodySmall)
        PrimaryButton("Save record", loading = busy, enabled = farm.isNotBlank()) {
            scope.launch {
                busy = true
                val loc = lastKnownLocation(ctx)
                val r = Api.postOrQueue("/api/records", jsonOf("farm_id" to farmIdOf(farm), "record_type" to type, "record_date" to date,
                    "activity" to activity.trim(), "quantity" to qty.toDoubleOrNull(), "unit" to unit.trim(), "cost" to cost.toDoubleOrNull(),
                    "revenue" to revenue.toDoubleOrNull(), "notes" to notes.trim(), "latitude" to loc?.latitude, "longitude" to loc?.longitude,
                    "client_id" to "android-${System.currentTimeMillis()}"))
                busy = false
                reportSave(ctx, r, "Record saved")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}

// ============================================================ finance

private val INCOME_CATS = listOf("milk_sales", "crop_sales", "poultry_sales", "livestock_sales", "vegetable_sales", "other_income")
private val EXPENSE_CATS = listOf("seeds", "fertilizer", "chemicals", "feeds", "labour", "vet", "transport", "equipment", "fuel", "water", "electricity", "rent", "other_expense")

@Composable
fun FinanceScreen() {
    var adding by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    val dash = rememberLoad("fin", key) { Api.get("/api/finance/dashboard") }
    val tx = rememberLoad("tx", key) { Api.get("/api/finance/transactions", mapOf("page_size" to 50)) }
    val scope = rememberCoroutineScope()
    AppScaffold("Money", subtitle = "Income, expenses & profit", fab = {
        if (FarmStore.farms.isNotEmpty()) ExtendedFloatingActionButton(onClick = { adding = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Add") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            if (FarmStore.loaded && FarmStore.farms.isEmpty()) { NeedFarm(); return@Column }
            Loaded(dash) { r ->
                val d = r.obj
                val m = d.obj("this_month"); val all = d.obj("all_time")
                ListColumn {
                    item {
                        Row(horizontalArrangement = Arrangement.spacedBy(10.dp)) {
                            StatCard("Income (month)", money(m.d("income")), Icons.AutoMirrored.Filled.TrendingUp, Success, Modifier.weight(1f))
                            StatCard("Expenses (month)", money(m.d("expenses")), Icons.AutoMirrored.Filled.TrendingDown, Danger, Modifier.weight(1f))
                        }
                    }
                    item {
                        AppCard {
                            Row(verticalAlignment = Alignment.CenterVertically) {
                                IconTile(Icons.Default.Savings, Gold)
                                Spacer(Modifier.width(12.dp))
                                Column(Modifier.weight(1f)) {
                                    Text("Profit this month", color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    Text(money(m.d("profit")), style = MaterialTheme.typography.headlineSmall, color = if (m.d("profit") >= 0) Success else Danger)
                                }
                                Column(horizontalAlignment = Alignment.End) {
                                    Text("All time", style = MaterialTheme.typography.labelSmall)
                                    Text(money(all.d("profit")), fontWeight = FontWeight.Bold)
                                }
                            }
                        }
                    }
                    val trend = d.arr("monthly_trend").takeLast(6)
                    if (trend.isNotEmpty()) item {
                        AppCard {
                            Text("Last ${trend.size} months", style = MaterialTheme.typography.titleSmall)
                            Spacer(Modifier.height(4.dp))
                            Row { Pill("Income", Success); Spacer(Modifier.width(6.dp)); Pill("Expenses", Danger) }
                            Spacer(Modifier.height(10.dp))
                            TrendBars(trend.map { it.d("income") to it.d("expenses") })
                            Row(Modifier.fillMaxWidth()) {
                                trend.forEach { Text(it.s("month").takeLast(2).let { mm -> monthName(mm) }, Modifier.weight(1f),
                                    style = MaterialTheme.typography.labelSmall, textAlign = androidx.compose.ui.text.style.TextAlign.Center) }
                            }
                        }
                    }
                    val top = d.arr("top_expenses")
                    if (top.isNotEmpty()) item {
                        AppCard {
                            Text("Where your money goes", style = MaterialTheme.typography.titleSmall)
                            val max = top.maxOf { it.d("total") }.coerceAtLeast(1.0)
                            top.take(5).forEach { e ->
                                Spacer(Modifier.height(8.dp))
                                Row { Text(titleCase(e.s("category")), Modifier.weight(1f)); Text(money(e.d("total")), fontWeight = FontWeight.SemiBold) }
                                androidx.compose.material3.LinearProgressIndicator(progress = { (e.d("total") / max).toFloat() },
                                    Modifier.fillMaxWidth().height(6.dp), color = Gold, trackColor = MaterialTheme.colorScheme.surfaceContainerHigh)
                            }
                        }
                    }
                    item { SectionTitle("Transactions") }
                    val list = tx.result?.list("transactions").orEmpty()
                    if (tx.loading) item { LoadingBox(Modifier.fillMaxWidth()) }
                    else if (list.isEmpty()) item { Text("No transactions yet.", color = MaterialTheme.colorScheme.onSurfaceVariant) }
                    items(list) { t -> TransactionRow(t) }
                }
            }
        }
    }
    if (adding) TransactionForm({ adding = false }) { key++; scope.launch { } }
}

private fun monthName(mm: String) = listOf("Jan", "Feb", "Mar", "Apr", "May", "Jun", "Jul", "Aug", "Sep", "Oct", "Nov", "Dec")
    .getOrElse((mm.toIntOrNull() ?: 1) - 1) { mm }

@Composable
private fun TrendBars(data: List<Pair<Double, Double>>) {
    val max = data.maxOfOrNull { maxOf(it.first, it.second) }?.coerceAtLeast(1.0) ?: 1.0
    Canvas(Modifier.fillMaxWidth().height(130.dp)) {
        val slot = size.width / data.size
        val barW = slot * .3f
        data.forEachIndexed { i, (inc, exp) ->
            val x = i * slot + slot * .15f
            val hi = (inc / max * size.height).toFloat()
            val he = (exp / max * size.height).toFloat()
            drawRoundRect(Success, Offset(x, size.height - hi), Size(barW, hi), CornerRadius(6f))
            drawRoundRect(Danger, Offset(x + barW + slot * .05f, size.height - he), Size(barW, he), CornerRadius(6f))
        }
    }
}

@Composable
private fun TransactionForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var farm by remember { mutableStateOf(FarmStore.selected?.s("id").orEmpty()) }
    var type by remember { mutableStateOf("expense") }
    var category by remember { mutableStateOf("seeds") }
    var amount by remember { mutableStateOf("") }
    var desc by remember { mutableStateOf("") }
    var method by remember { mutableStateOf("mpesa") }
    var ref by remember { mutableStateOf("") }
    var date by remember { mutableStateOf(todayIso()) }
    var busy by remember { mutableStateOf(false) }
    FormSheet("Add transaction", onDismiss) {
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            FilterChip(type == "income", { type = "income"; category = INCOME_CATS.first() }, { Text("💰 Money in") })
            FilterChip(type == "expense", { type = "expense"; category = EXPENSE_CATS.first() }, { Text("💸 Money out") })
        }
        Dropdown("Farm", FarmStore.options, farm, { farm = it })
        Dropdown("Category", opts(*(if (type == "income") INCOME_CATS else EXPENSE_CATS).toTypedArray()), category, { category = it })
        Field(amount, { amount = it }, "Amount (KES)", keyboard = KeyboardType.Decimal)
        Field(desc, { desc = it }, "Description")
        Dropdown("Paid via", listOf("mpesa" to "M-Pesa", "cash" to "Cash", "airtel" to "Airtel Money", "bank" to "Bank", "cheque" to "Cheque", "credit" to "Credit", "other" to "Other"), method, { method = it })
        Field(ref, { ref = it }, "Reference / M-Pesa code (optional)")
        DateField(date, { date = it })
        PrimaryButton("Save", loading = busy, enabled = farm.isNotBlank() && (amount.toDoubleOrNull() ?: 0.0) > 0) {
            scope.launch {
                busy = true
                val r = Api.postOrQueue("/api/finance/transactions", jsonOf("farm_id" to farmIdOf(farm), "type" to type, "category" to category,
                    "amount" to amount.toDouble(), "transaction_date" to date, "description" to desc.trim(), "payment_method" to method, "reference" to ref.trim()))
                busy = false
                reportSave(ctx, r, "Transaction saved")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}

// ============================================================ tasks

@Composable
fun TasksScreen() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var adding by remember { mutableStateOf(false) }
    var key by remember { mutableIntStateOf(0) }
    var filter by remember { mutableStateOf("pending") }
    val state = rememberLoad("tasks", key, filter) {
        Api.get("/api/tasks", if (filter == "overdue") mapOf("overdue" to "true") else mapOf("status" to filter))
    }
    AppScaffold("Tasks", fab = {
        if (FarmStore.farms.isNotEmpty()) ExtendedFloatingActionButton(onClick = { adding = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("New task") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            if (FarmStore.loaded && FarmStore.farms.isEmpty()) { NeedFarm(); return@Column }
            Row(Modifier.padding(horizontal = 16.dp, vertical = 8.dp), horizontalArrangement = Arrangement.spacedBy(8.dp)) {
                listOf("pending" to "To do", "in_progress" to "In progress", "overdue" to "Overdue", "completed" to "Done").forEach { (v, l) ->
                    FilterChip(filter == v, { filter = v }, { Text(l) })
                }
            }
            Loaded(state) { r ->
                val list = r.list("tasks")
                if (list.isEmpty()) EmptyState("Nothing here", "Plan farm work and never miss spraying, vaccination or harvest dates.", Icons.Default.TaskAlt)
                else ListColumn {
                    items(list, key = { it.s("id") }) { t ->
                        val done = t.s("status") == "completed"
                        ListRow(
                            t.s("title"),
                            listOf(t.s("description"), t.s("farm_name"), t.s("due_date").let { if (it.isBlank()) "" else "Due ${shortDate(it)}" },
                                t.s("assigned_to_name").let { if (it.isBlank()) "" else "👤 $it" }).filter { it.isNotBlank() }.joinToString(" · "),
                            leading = {
                                IconButton(enabled = !done, onClick = {
                                    scope.launch {
                                        val res = Api.post("/api/tasks/${t.s("id")}/complete")
                                        toast(ctx, if (res.ok) "Task completed ✅" else res.error ?: "Failed")
                                        if (res.ok) key++
                                    }
                                }) {
                                    Icon(if (done) Icons.Default.CheckCircle else Icons.Default.RadioButtonUnchecked, "Complete",
                                        tint = if (done) Success else MaterialTheme.colorScheme.outline)
                                }
                            },
                            trailing = { Pill(titleCase(t.s("priority")), priorityColor(t.s("priority"))) },
                        )
                    }
                }
            }
        }
    }
    if (adding) TaskForm({ adding = false }) { key++ }
}

@Composable
private fun TaskForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var farm by remember { mutableStateOf(FarmStore.selected?.s("id").orEmpty()) }
    var title by remember { mutableStateOf("") }
    var desc by remember { mutableStateOf("") }
    var priority by remember { mutableStateOf("medium") }
    var due by remember { mutableStateOf(todayIso()) }
    var busy by remember { mutableStateOf(false) }
    FormSheet("New task", onDismiss) {
        Dropdown("Farm", FarmStore.options, farm, { farm = it })
        Field(title, { title = it }, "Task (e.g. Spray tomatoes)")
        Field(desc, { desc = it }, "Details (optional)", singleLine = false, minLines = 2)
        Dropdown("Priority", opts("low", "medium", "high", "urgent"), priority, { priority = it })
        DateField(due, { due = it }, "Due date")
        PrimaryButton("Create task", loading = busy, enabled = farm.isNotBlank() && title.isNotBlank()) {
            scope.launch {
                busy = true
                val r = Api.postOrQueue("/api/tasks", jsonOf("farm_id" to farmIdOf(farm), "title" to title.trim(), "description" to desc.trim(),
                    "priority" to priority, "due_date" to due))
                busy = false
                reportSave(ctx, r, "Task created")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}
