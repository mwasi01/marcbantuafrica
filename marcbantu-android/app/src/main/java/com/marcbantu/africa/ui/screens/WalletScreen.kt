package com.marcbantu.africa.ui.screens

import androidx.compose.foundation.background
import androidx.compose.foundation.clickable
import androidx.compose.foundation.layout.Arrangement
import androidx.compose.foundation.layout.Box
import androidx.compose.foundation.layout.Column
import androidx.compose.foundation.layout.Row
import androidx.compose.foundation.layout.Spacer
import androidx.compose.foundation.layout.fillMaxWidth
import androidx.compose.foundation.layout.height
import androidx.compose.foundation.layout.padding
import androidx.compose.foundation.layout.size
import androidx.compose.foundation.layout.width
import androidx.compose.foundation.shape.RoundedCornerShape
import androidx.compose.material.icons.Icons
import androidx.compose.material.icons.filled.Add
import androidx.compose.material.icons.filled.Paid
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Search
import androidx.compose.material.icons.filled.Send
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.Text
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
import androidx.compose.ui.graphics.Color
import androidx.compose.ui.platform.LocalContext
import androidx.compose.ui.text.font.FontWeight
import androidx.compose.ui.text.input.KeyboardType
import androidx.compose.ui.unit.dp
import com.marcbantu.africa.data.ActivityLog
import com.marcbantu.africa.data.Api
import com.marcbantu.africa.data.arr
import com.marcbantu.africa.data.i
import com.marcbantu.africa.data.jsonOf
import com.marcbantu.africa.data.s
import com.marcbantu.africa.data.timeAgo
import com.marcbantu.africa.ui.AppCard
import com.marcbantu.africa.ui.AppScaffold
import com.marcbantu.africa.ui.Avatar
import com.marcbantu.africa.ui.ErrorState
import com.marcbantu.africa.ui.Field
import com.marcbantu.africa.ui.FormSheet
import com.marcbantu.africa.ui.Gold
import com.marcbantu.africa.ui.LoadingBox
import com.marcbantu.africa.ui.Pill
import com.marcbantu.africa.ui.PrimaryButton
import com.marcbantu.africa.ui.ScrollColumn
import com.marcbantu.africa.ui.SectionTitle
import com.marcbantu.africa.ui.Success
import com.marcbantu.africa.ui.Danger
import com.marcbantu.africa.ui.toast
import kotlinx.coroutines.launch
import org.json.JSONObject
import java.util.UUID

/**
 * Marcbantu Coin wallet — internal credits (MBC).
 *
 * Send / top-up / earn / ledger. Amounts are whole coins; the server rejects
 * fractional values, insufficient balances and replayed requests.
 */
@Composable
fun WalletScreen() {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()

    var wallet by remember { mutableStateOf<JSONObject?>(null) }
    var loading by remember { mutableStateOf(true) }
    var error by remember { mutableStateOf<String?>(null) }
    var showSend by remember { mutableStateOf(false) }
    var showTopup by remember { mutableStateOf(false) }
    var topupEnabled by remember { mutableStateOf(false) }

    suspend fun load() {
        val r = Api.get("/api/coin/wallet", cache = false)
        if (r.ok) {
            wallet = r.obj
            topupEnabled = r.obj?.optBoolean("topup_enabled") == true
            error = null
            ActivityLog.d("coin", "wallet balance=${r.obj?.i("balance")} earned=${r.obj?.i("lifetime_earned")}")
        } else {
            error = r.error ?: "Could not load your wallet"
            ActivityLog.d("coin", "wallet load failed: $error")
        }
        loading = false
    }

    LaunchedEffect(Unit) { load() }

    AppScaffold(
        "Marcbantu Coin",
        subtitle = "Internal credits · MBC",
        actions = {
            IconButton(onClick = { scope.launch { loading = true; load() } }) {
                Icon(Icons.Default.Refresh, "Refresh")
            }
        },
    ) { pad ->
        when {
            loading && wallet == null -> LoadingBox()
            wallet == null -> ErrorState(error ?: "Could not load your wallet") {
                scope.launch { loading = true; load() }
            }
            else -> {
                val w = wallet!!
                ScrollColumn(pad) {
                    HeroCard(w)
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                        PrimaryButton("Send coins", Modifier.weight(1f), onClick = { showSend = true })
                        if (topupEnabled) {
                            Box(Modifier.weight(1f)) {
                                PrimaryButton("Add coins", Modifier.fillMaxWidth(), onClick = { showTopup = true })
                            }
                        }
                    }

                    SectionTitle("Ways to earn")
                    val rewards = w.arr("rewards")
                    if (rewards.isEmpty()) {
                        Text("No rewards configured yet.", color = MaterialTheme.colorScheme.onSurfaceVariant)
                    } else {
                        rewards.take(6).forEach { r ->
                            AppCard(padding = 12.dp) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Pill("+${r.i("amount")}", Gold)
                                    Spacer(Modifier.width(10.dp))
                                    Column(Modifier.weight(1f)) {
                                        Text(r.s("label"), fontWeight = FontWeight.SemiBold)
                                        Text(
                                            r.s("description"),
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        )
                                    }
                                    r.optInt("daily_limit", 0).takeIf { it > 0 }?.let {
                                        Text("max $it/day", style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant)
                                    }
                                }
                            }
                        }
                    }

                    SectionTitle("Recent activity")
                    val recent = w.arr("recent")
                    if (recent.isEmpty()) {
                        AppCard {
                            Text("No activity yet. Log a record, finish a lesson or claim your welcome bonus.",
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    } else {
                        recent.forEach { e ->
                            val delta = e.i("delta")
                            val positive = delta >= 0
                            AppCard(padding = 12.dp) {
                                Row(verticalAlignment = Alignment.CenterVertically) {
                                    Avatar(e.s("counterparty", default = "M"), 36.dp)
                                    Spacer(Modifier.width(10.dp))
                                    Column(Modifier.weight(1f)) {
                                        Text(
                                            e.s("counterparty").ifBlank { e.s("note", "ref_type", default = e.s("kind", default = "Entry")) },
                                            fontWeight = FontWeight.SemiBold,
                                        )
                                        Text(
                                            "${e.s("kind")} · ${timeAgo(e.s("created_at"))}",
                                            style = MaterialTheme.typography.labelSmall,
                                            color = MaterialTheme.colorScheme.onSurfaceVariant,
                                        )
                                    }
                                    Text(
                                        (if (positive) "+" else "") + delta + " MBC",
                                        fontWeight = FontWeight.Bold,
                                        color = if (positive) Success else Danger,
                                    )
                                }
                            }
                        }
                    }
                    Spacer(Modifier.height(16.dp))
                }
            }
        }
    }

    if (showSend) {
        SendSheet(
            onDismiss = { showSend = false },
            onSent = { msg -> toast(ctx, msg); scope.launch { load() } },
        )
    }
    if (showTopup) {
        TopupSheet(
            onDismiss = { showTopup = false },
            onDone = { msg -> toast(ctx, msg); scope.launch { load() } },
        )
    }
}

@Composable
private fun HeroCard(w: JSONObject) {
    AppCard(padding = 20.dp) {
        Text("Balance", style = MaterialTheme.typography.labelMedium, color = MaterialTheme.colorScheme.onSurfaceVariant)
        Row(verticalAlignment = Alignment.CenterVertically) {
            Text(
                "${w.i("balance")}",
                style = MaterialTheme.typography.displaySmall,
                fontWeight = FontWeight.Bold,
            )
            Spacer(Modifier.width(8.dp))
            Box(
                Modifier.clip(RoundedCornerShape(8.dp)).background(Gold.copy(alpha = .18f))
                    .padding(horizontal = 8.dp, vertical = 4.dp),
            ) { Text("MBC", style = MaterialTheme.typography.labelMedium, color = Gold, fontWeight = FontWeight.Bold) }
        }
        Spacer(Modifier.height(10.dp))
        Row(horizontalArrangement = Arrangement.spacedBy(16.dp)) {
            Column {
                Text("Earned", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text("${w.i("lifetime_earned")}", fontWeight = FontWeight.SemiBold)
            }
            Column {
                Text("Spent", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text("${w.i("lifetime_spent")}", fontWeight = FontWeight.SemiBold)
            }
            Column {
                Text("Status", style = MaterialTheme.typography.labelSmall, color = MaterialTheme.colorScheme.onSurfaceVariant)
                Text(w.s("status", default = "active").uppercase(), fontWeight = FontWeight.SemiBold)
            }
        }
    }
}

@Composable
private fun SendSheet(onDismiss: () -> Unit, onSent: (String) -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var query by remember { mutableStateOf("") }
    var results by remember { mutableStateOf(listOf<JSONObject>()) }
    var recipientId by remember { mutableStateOf("") }
    var recipientName by remember { mutableStateOf("") }
    var amount by remember { mutableStateOf("") }
    var note by remember { mutableStateOf("") }
    var sending by remember { mutableStateOf(false) }

    LaunchedEffect(query) {
        if (query.trim().length < 2) { results = emptyList(); return@LaunchedEffect }
        kotlinx.coroutines.delay(350)
        results = Api.get("/api/messages/search-farmers", mapOf("q" to query.trim()), cache = false).list("farmers")
    }

    FormSheet("Send Marcbantu Coins", onDismiss) {
        if (recipientId.isBlank()) {
            Field(query, { query = it }, "Search farmer", leading = Icons.Default.Search, placeholder = "Name")
            results.take(5).forEach { f ->
                AppCard(onClick = {
                    recipientId = f.s("id")
                    recipientName = f.s("full_name", default = "Farmer")
                    results = emptyList()
                }, padding = 10.dp) {
                    Row(verticalAlignment = Alignment.CenterVertically) {
                        Avatar(f.s("full_name"), 34.dp)
                        Spacer(Modifier.width(10.dp))
                        Column {
                            Text(f.s("full_name", default = "Farmer"), fontWeight = FontWeight.SemiBold)
                            Text(f.s("county"), style = MaterialTheme.typography.labelSmall,
                                color = MaterialTheme.colorScheme.onSurfaceVariant)
                        }
                    }
                }
            }
        } else {
            AppCard(padding = 12.dp) {
                Row(verticalAlignment = Alignment.CenterVertically) {
                    Avatar(recipientName, 34.dp)
                    Spacer(Modifier.width(10.dp))
                    Text("Sending to $recipientName", fontWeight = FontWeight.SemiBold, modifier = Modifier.weight(1f))
                    Text("Change", style = MaterialTheme.typography.labelMedium,
                        color = MaterialTheme.colorScheme.primary,
                        modifier = Modifier.padding(4.dp).clickable {
                            recipientId = ""; recipientName = ""
                        })
                }
            }
        }

        Field(amount, { amount = it.filter { ch -> ch.isDigit() } }, "Amount (whole coins)",
            keyboard = KeyboardType.Number, placeholder = "e.g. 25")
        Field(note, { note = it }, "Note (optional)", placeholder = "e.g. for seedlings")

        PrimaryButton(
            text = "Send",
            loading = sending,
            enabled = recipientId.isNotBlank() && (amount.toIntOrNull() ?: 0) > 0,
        ) {
            val value = amount.toIntOrNull() ?: 0
            scope.launch {
                sending = true
                val r = Api.post(
                    "/api/coin/transfer",
                    jsonOf(
                        "to_farmer_id" to recipientId.toIntOrNull(),
                        "amount" to value,
                        "note" to note.ifBlank { null },
                        // Retry-safe: replays can never double-spend.
                        "idempotency_key" to UUID.randomUUID().toString(),
                    ),
                )
                sending = false
                if (r.ok) {
                    ActivityLog.d("coin", "sent $value to ${recipientId}")
                    onDismiss()
                    onSent("Sent $value MBC to $recipientName")
                } else {
                    toast(ctx, r.error ?: "Transfer failed")
                }
            }
        }
    }
}

@Composable
private fun TopupSheet(onDismiss: () -> Unit, onDone: (String) -> Unit) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var amount by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }

    FormSheet("Add coins (mock rail)", onDismiss) {
        Text(
            "No payment provider is connected yet, so this credits coins immediately and charges nothing. " +
                "When M-Pesa or an aggregator is wired in, the same ledger applies and the payment receipt " +
                "prevents double-crediting.",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        Field(amount, { amount = it.filter { ch -> ch.isDigit() } }, "Amount", keyboard = KeyboardType.Number)
        PrimaryButton("Add coins", loading = busy, enabled = (amount.toIntOrNull() ?: 0) > 0) {
            val value = amount.toIntOrNull() ?: 0
            scope.launch {
                busy = true
                val r = Api.post(
                    "/api/coin/topup",
                    jsonOf("amount" to value, "provider" to "mock",
                        "reference" to "android-${UUID.randomUUID()}"),
                )
                busy = false
                if (r.ok) { onDismiss(); onDone("Added $value MBC") } else toast(ctx, r.error ?: "Top-up failed")
            }
        }
    }
}

/** End of wallet screen. */
