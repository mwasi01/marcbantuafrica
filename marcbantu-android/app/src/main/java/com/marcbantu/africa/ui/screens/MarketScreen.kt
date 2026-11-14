package com.marcbantu.africa.ui.screens

import android.Manifest
import androidx.activity.compose.rememberLauncherForActivityResult
import androidx.activity.result.contract.ActivityResultContracts
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.lazy.items
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.MyLocation
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Storefront
import androidx.compose.material.icons.filled.Sell
import androidx.compose.material3.ExtendedFloatingActionButton
import androidx.compose.material3.HorizontalDivider
import androidx.compose.material3.Icon
import androidx.compose.material3.MaterialTheme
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
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.FarmStore
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.d
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.money
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.shortDate
import com.marcbantu.africa.data.titleCase
import com.marcbantu.africa.data.todayIso
import com.marcbantu.africa.ui.*
import kotlinx.coroutines.launch
import org.json.JSONObject

@Composable
fun MarketScreen() {
    var tab by remember { mutableIntStateOf(0) }
    var showSale by remember { mutableStateOf(false) }
    var salesKey by remember { mutableIntStateOf(0) }
    AppScaffold("Market", showBack = false, fab = {
        if (tab == 2) ExtendedFloatingActionButton(onClick = { showSale = true }, containerColor = Gold, contentColor = GreenDeep,
            icon = { Icon(Icons.Default.Add, null) }, text = { Text("Record sale") })
    }) { pad ->
        Column(Modifier.padding(pad)) {
            TabRow(selectedTabIndex = tab, containerColor = MaterialTheme.colorScheme.surface) {
                listOf("Near me", "All prices", "My sales").forEachIndexed { i, l -> Tab(tab == i, { tab = i }, text = { Text(l) }) }
            }
            when (tab) {
                0 -> NearMe()
                1 -> AllPrices()
                else -> Sales(salesKey)
            }
        }
    }
    if (showSale) SaleForm({ showSale = false }) { salesKey++ }
}

@Composable
private fun NearMe() {
    val ctx = LocalContext.current
    var granted by remember { mutableIntStateOf(0) }
    val perm = rememberLauncherForActivityResult(ActivityResultContracts.RequestMultiplePermissions()) { granted++ }
    LaunchedEffect(Unit) { perm.launch(arrayOf(Manifest.permission.ACCESS_COARSE_LOCATION, Manifest.permission.ACCESS_FINE_LOCATION)) }
    val state = rememberLoad("near", granted) {
        val loc = lastKnownLocation(ctx)
        val farm = FarmStore.selected
        when {
            loc != null -> Api.get("/api/market/prices/near-me", mapOf("lat" to loc.latitude, "lon" to loc.longitude, "radius_km" to 300, "limit" to 10))
            farm != null && farm.d("latitude") != 0.0 -> Api.get("/api/market/prices/near-me", mapOf("farm_id" to farm.s("id"), "radius_km" to 300, "limit" to 10))
            else -> Api.get("/api/market/prices/near-me", mapOf("lat" to -1.286389, "lon" to 36.817223, "radius_km" to 300, "limit" to 10))
        }
    }
    Loaded(state) { r ->
        val markets = r.obj.arr("markets")
        if (markets.isEmpty()) EmptyState("No markets nearby", "Turn on location, or check the All prices tab.", Icons.Default.MyLocation)
        else ListColumn {
            item {
                Text(if (lastKnownLocation(ctx) != null) "📍 Markets closest to you" else "📍 Showing markets near Nairobi (enable location for yours)",
                    style = MaterialTheme.typography.labelLarge, color = MaterialTheme.colorScheme.onSurfaceVariant)
            }
            items(markets) { m ->
                AppCard {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        IconTile(Icons.Default.Storefront, GreenMid)
                        Spacer(Modifier.width(12.dp))
                        Column(Modifier.weight(1f)) {
                            Text(m.s("name"), style = MaterialTheme.typography.titleMedium)
                            Text(listOf(m.s("county_or_region"), m.s("country")).filter { it.isNotBlank() }.joinToString(", "),
                                style = MaterialTheme.typography.bodySmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                        Pill(String.format("%.0f km", m.d("distance_km")), Gold)
                    }
                    val prices = m.arr("prices")
                    if (prices.isNotEmpty()) HorizontalDivider(Modifier.padding(vertical = 10.dp))
                    prices.forEach { p -> PriceLine(p, m.s("currency", default = "KES")) }
                }
            }
        }
    }
}

@Composable
private fun PriceLine(p: JSONObject, currency: String = p.s("currency", default = "KES")) {
    Row(Modifier.fillMaxWidth().padding(vertical = 5.dp), verticalAlignment = Alignment.CenterVertically) {
        Text(titleCase(p.s("crop")), Modifier.weight(1f), fontWeight = FontWeight.Medium)
        val t = p.d("trend_7d_pct")
        if (t != 0.0) Text(String.format("%s%.1f%%  ", if (t > 0) "▲" else "▼", kotlin.math.abs(t)),
            color = if (t > 0) Success else Danger, style = MaterialTheme.typography.labelMedium)
        Text("${money(p.d("price"), currency)}/${p.s("unit", default = "kg")}", fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.primary)
    }
}

@Composable
private fun AllPrices() {
    var q by remember { mutableStateOf("") }
    var query by remember { mutableStateOf("") }
    val state = rememberLoad("prices", query) { Api.get("/api/market/prices", mapOf("crop" to query)) }
    LaunchedEffect(q) { kotlinx.coroutines.delay(500); query = q.trim() }
    Column {
        Field(q, { q = it }, "Search crop (e.g. maize, beans)", Modifier.fillMaxWidth().padding(16.dp, 12.dp, 16.dp, 0.dp), leading = Icons.Default.Search)
        Loaded(state) { r ->
            val list = r.list("prices")
            if (list.isEmpty()) EmptyState("No prices found", "Try another crop name.")
            else ListColumn {
                items(list) { p ->
                    ListRow(titleCase(p.s("crop")) + p.s("variety").let { if (it.isBlank()) "" else " ($it)" },
                        "${p.s("market")}, ${p.s("county")} · ${shortDate(p.s("price_date"))}",
                        leading = { IconTile(Icons.Default.Sell, Gold) },
                        trailing = {
                            Column(horizontalAlignment = Alignment.End) {
                                Text(money(p.d("price"), p.s("currency", default = "KES")), fontWeight = FontWeight.Bold, color = MaterialTheme.colorScheme.primary)
                                Text("per ${p.s("unit", default = "kg")}", style = MaterialTheme.typography.labelSmall)
                            }
                        })
                }
            }
        }
    }
}

@Composable
private fun Sales(key: Int) {
    val state = rememberLoad("sales", key) { Api.get("/api/market/sales") }
    Loaded(state) { r ->
        val list = r.list("sales")
        if (list.isEmpty()) EmptyState("No sales recorded", "Track what you sell, who bought it and whether you've been paid.", Icons.Default.Sell)
        else ListColumn {
            items(list) { s ->
                ListRow(
                    "${titleCase(s.s("product"))} · ${s.d("quantity").let { if (it % 1 == 0.0) it.toInt() else it }} ${s.s("unit")}",
                    listOf(s.s("buyer_name"), shortDate(s.s("sale_date"))).filter { it.isNotBlank() }.joinToString(" · "),
                    leading = { IconTile(Icons.Default.Sell, Success) },
                    trailing = {
                        Column(horizontalAlignment = Alignment.End) {
                            Text(money(s.d("total"), s.s("currency", default = "KES")), fontWeight = FontWeight.Bold)
                            Pill(titleCase(s.s("payment_status")), priorityColor(s.s("payment_status")))
                        }
                    })
            }
        }
    }
}

@Composable
private fun SaleForm(onDismiss: () -> Unit, onSaved: () -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var farm by remember { mutableStateOf(FarmStore.selected?.s("id").orEmpty()) }
    var product by remember { mutableStateOf("") }
    var qty by remember { mutableStateOf("") }
    var unit by remember { mutableStateOf("kg") }
    var price by remember { mutableStateOf("") }
    var status by remember { mutableStateOf("paid") }
    var method by remember { mutableStateOf("mpesa") }
    var date by remember { mutableStateOf(todayIso()) }
    var busy by remember { mutableStateOf(false) }
    FormSheet("Record a sale", onDismiss) {
        if (FarmStore.farms.isEmpty()) Text("Add a farm first (More → My farms).", color = MaterialTheme.colorScheme.error)
        else Dropdown("Farm", FarmStore.options, farm, { farm = it })
        Field(product, { product = it }, "Product (e.g. Maize)")
        Row(horizontalArrangement = Arrangement.spacedBy(8.dp)) {
            Field(qty, { qty = it }, "Quantity", Modifier.weight(1f), keyboard = KeyboardType.Decimal)
            Dropdown("Unit", opts("kg", "bags", "litres", "crates", "trays", "pieces", "tonnes", "heads"), unit, { unit = it }, Modifier.weight(1f))
        }
        Field(price, { price = it }, "Price per unit (KES)", keyboard = KeyboardType.Decimal)
        val total = (qty.toDoubleOrNull() ?: 0.0) * (price.toDoubleOrNull() ?: 0.0)
        if (total > 0) Text("Total: ${money(total)}", style = MaterialTheme.typography.titleMedium, color = Success)
        Dropdown("Payment status", opts("paid", "pending", "partial"), status, { status = it })
        Dropdown("Payment method", listOf("mpesa" to "M-Pesa", "cash" to "Cash", "airtel" to "Airtel Money", "bank" to "Bank", "credit" to "Credit", "other" to "Other"), method, { method = it })
        DateField(date, { date = it }, "Sale date")
        PrimaryButton("Save sale", loading = busy, enabled = farm.isNotBlank() && product.isNotBlank() && (qty.toDoubleOrNull() ?: 0.0) > 0) {
            scope.launch {
                busy = true
                val r = Api.postOrQueue("/api/market/sales", jsonOf("farm_id" to farmIdOf(farm), "product" to product.trim(),
                    "quantity" to qty.toDouble(), "unit" to unit, "unit_price" to (price.toDoubleOrNull() ?: 0.0),
                    "sale_date" to date, "payment_status" to status, "payment_method" to method,
                    "amount_paid" to if (status == "paid") total else null))
                busy = false
                reportSave(ctx, r, "Sale recorded")
                if (r.ok) { onSaved(); onDismiss() }
            }
        }
    }
}
