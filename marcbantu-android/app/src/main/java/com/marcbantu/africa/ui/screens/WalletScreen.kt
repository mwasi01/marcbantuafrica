package com.marcbantu.africa.ui.screens

import android.content.Intent
import android.net.Uri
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
import androidx.compose.material.icons.filled.Paid
import androidx.compose.material.icons.filled.Refresh
import androidx.compose.material.icons.filled.Search
import androidx.compose.material3.Icon
import androidx.compose.material3.IconButton
import androidx.compose.material3.MaterialTheme
import androidx.compose.material3.OutlinedButton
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
    var showCashout by remember { mutableStateOf(false) }
    var paymentOptions by remember { mutableStateOf<JSONObject?>(null) }
    var pendingPaymentId by remember { mutableStateOf<String?>(null) }
    var paymentStatus by remember { mutableStateOf<String?>(null) }

    suspend fun load() {
        val r = Api.get("/api/coin/wallet", cache = false)
        if (r.ok) {
            wallet = r.obj
            error = null
            ActivityLog.d("coin", "wallet balance=${r.obj?.i("balance")} earned=${r.obj?.i("lifetime_earned")}")
        } else {
            error = r.error ?: "Could not load your wallet"
            ActivityLog.d("coin", "wallet load failed: $error")
        }
        loading = false
    }

    LaunchedEffect(Unit) {
        load()
        val options = Api.get("/api/coin/payment-options", cache = false)
        if (options.ok) paymentOptions = options.obj
    }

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
                        PrimaryButton("Add coins", Modifier.weight(1f), onClick = { showTopup = true })
                    }
                    Row(horizontalArrangement = Arrangement.spacedBy(10.dp), modifier = Modifier.fillMaxWidth()) {
                        OutlinedButton(onClick = { showCashout = true }, modifier = Modifier.fillMaxWidth()) {
                            Icon(Icons.Default.Paid, contentDescription = null)
                            Spacer(Modifier.width(8.dp))
                            Text("Cash out")
                        }
                    }
                    pendingPaymentId?.let { orderId ->
                        AppCard(padding = 12.dp) {
                            Column {
                                Text(paymentStatus ?: "Payment pending", fontWeight = FontWeight.SemiBold)
                                Text(
                                    "Order $orderId",
                                    style = MaterialTheme.typography.labelSmall,
                                    color = MaterialTheme.colorScheme.onSurfaceVariant,
                                )
                                OutlinedButton(onClick = {
                                    scope.launch {
                                        val status = Api.get("/api/coin/payments/$orderId", cache = false)
                                        val order = status.obj
                                        if (status.ok && order != null) {
                                            val value = order.s("status")
                                            paymentStatus = "Payment $value"
                                            if (value == "completed") {
                                                toast(ctx, "MBC top-up received")
                                                pendingPaymentId = null
                                                load()
                                            } else if (value == "failed") {
                                                pendingPaymentId = null
                                                toast(ctx, "Payment was not completed")
                                            }
                                        } else {
                                            toast(ctx, status.error ?: "Could not check payment")
                                        }
                                    }
                                }) { Text("Check payment") }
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
            options = paymentOptions?.arr("topups").orEmpty(),
            onDismiss = { showTopup = false },
            onCreated = { order ->
                pendingPaymentId = order.s("id")
                paymentStatus = "Payment ${order.s("status", default = "pending")}"
                scope.launch { load() }
            },
            onError = { msg -> toast(ctx, msg) },
        )
    }
    if (showCashout) {
        CashoutSheet(
            options = paymentOptions?.arr("cashouts").orEmpty(),
            onDismiss = { showCashout = false },
            onDone = { msg -> toast(ctx, msg); scope.launch { load() } },
            onError = { msg -> toast(ctx, msg) },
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
private fun TopupSheet(
    options: List<JSONObject>,
    onDismiss: () -> Unit,
    onCreated: (JSONObject) -> Unit,
    onError: (String) -> Unit,
) {
    val ctx = LocalContext.current
    val scope = rememberCoroutineScope()
    var amount by remember { mutableStateOf("") }
    var busy by remember { mutableStateOf(false) }
    val available = options.filter { it.optBoolean("enabled") }
    var selected by remember(available) { mutableStateOf(available.firstOrNull()) }

    FormSheet("Add Marcbantu Coins", onDismiss) {
        Text(
            "1 MBC is priced at 1.00 TND. The server converts the amount using its current TND FX quote. " +
                "Coins are credited only after the provider confirms payment.",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (available.isEmpty()) {
            Text(
                "Online checkout is not configured yet. Contact support to enable IntaSend or Paystack.",
                color = MaterialTheme.colorScheme.error,
            )
        }
        available.forEach { option ->
            OutlinedButton(
                onClick = { selected = option },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(
                    "${option.s("provider").replaceFirstChar { it.uppercase() }} · ${option.s("currency")}" +
                        if (selected == option) " ✓" else "",
                )
            }
        }
        Field(amount, { amount = it.filter { ch -> ch.isDigit() } }, "Amount (whole MBC)", keyboard = KeyboardType.Number)
        PrimaryButton(
            "Continue to payment",
            loading = busy,
            enabled = selected != null && (amount.toIntOrNull() ?: 0) > 0,
        ) {
            val value = amount.toIntOrNull() ?: 0
            val option = selected ?: return@PrimaryButton
            val orderKey = UUID.randomUUID().toString()
            scope.launch {
                busy = true
                val r = Api.post(
                    "/api/coin/topup",
                    jsonOf(
                        "amount" to value,
                        "provider" to option.s("provider"),
                        "currency" to option.s("currency"),
                        "idempotency_key" to orderKey,
                    ),
                )
                busy = false
                val order = r.obj
                val checkout = order?.s("checkout_url").orEmpty()
                val trustedHost = when (option.s("provider")) {
                    "intasend" -> Uri.parse(checkout).host in setOf("intasend.com", "sandbox.intasend.com")
                    "paystack" -> Uri.parse(checkout).host == "checkout.paystack.com"
                    else -> false
                }
                if (r.ok && order != null && checkout.startsWith("https://") && trustedHost) {
                    onDismiss()
                    onCreated(order)
                    runCatching { ctx.startActivity(Intent(Intent.ACTION_VIEW, Uri.parse(checkout))) }
                        .onFailure { onError("Could not open the payment page: ${it.message}") }
                } else {
                    onError(if (!r.ok) r.error ?: "Top-up checkout failed" else "Provider returned an unsafe checkout URL")
                }
            }
        }
    }
}

@Composable
private fun CashoutSheet(
    options: List<JSONObject>,
    onDismiss: () -> Unit,
    onDone: (String) -> Unit,
    onError: (String) -> Unit,
) {
    val scope = rememberCoroutineScope()
    var selected by remember(options) { mutableStateOf(options.firstOrNull { it.optBoolean("enabled") }) }
    var amount by remember { mutableStateOf("") }
    var account by remember { mutableStateOf("") }
    var operator by remember(selected) { mutableStateOf(selected?.arr("operators")?.firstOrNull()) }
    var busy by remember { mutableStateOf(false) }
    val available = options.filter { it.optBoolean("enabled") }

    FormSheet("Cash out MBC", onDismiss) {
        Text(
            "1 MBC is priced at 1.00 TND and converted using the server’s current TND FX quote. " +
                "Your MBC is reserved while the provider processes the payout.",
            style = MaterialTheme.typography.bodySmall,
            color = MaterialTheme.colorScheme.onSurfaceVariant,
        )
        if (available.isEmpty()) {
            Text(
                "No supported payout market is configured for this account yet.",
                color = MaterialTheme.colorScheme.error,
            )
        }
        available.forEach { option ->
            OutlinedButton(
                onClick = { selected = option },
                modifier = Modifier.fillMaxWidth(),
            ) {
                Text(
                    "${option.s("provider").replaceFirstChar { it.uppercase() }} · " +
                        "${option.s("country")} · ${option.s("currency")}" +
                        if (selected == option) " ✓" else "",
                )
            }
        }
        selected?.let { market ->
            val operators = market.arr("operators")
            operators.forEach { item ->
                OutlinedButton(
                    onClick = { operator = item },
                    modifier = Modifier.fillMaxWidth(),
                ) {
                    Text("${item.s("name")}${if (operator == item) " ✓" else ""}")
                }
            }
            Field(
                account,
                { account = it.filter(Char::isDigit).take(24) },
                if (market.s("type") == "phone") "Mobile money number" else "Payout account",
                keyboard = KeyboardType.Phone,
                placeholder = "Digits only",
            )
        }
        Field(amount, { amount = it.filter(Char::isDigit) }, "Amount (whole MBC)", keyboard = KeyboardType.Number)
        PrimaryButton(
            "Request cash-out",
            loading = busy,
            enabled = selected != null && account.length >= 9 &&
                (selected?.arr("operators").isNullOrEmpty() || operator != null) &&
                (amount.toIntOrNull() ?: 0) > 0,
        ) {
            val market = selected ?: return@PrimaryButton
            val requestKey = UUID.randomUUID().toString()
            val body = jsonOf(
                "amount" to amount.toIntOrNull(),
                "provider" to market.s("provider"),
                "country" to market.s("country"),
                "currency" to market.s("currency"),
                "method" to market.s("method"),
                "account" to account,
                "bank_code" to if (market.s("provider") == "paystack") operator?.s("code") else null,
                "operator_code" to if (market.s("provider") == "intasend") operator?.s("code") else null,
                "idempotency_key" to requestKey,
            )
            scope.launch {
                busy = true
                val result = Api.post("/api/coin/cashout", body)
                busy = false
                val order = result.obj
                if (result.ok && order != null) {
                    onDismiss()
                    onDone("Cash-out ${order.s("status")}. ${order.s("coin_amount")} MBC reserved.")
                } else {
                    onError(result.error ?: "Cash-out request failed")
                }
            }
        }
    }
}

/** End of wallet screen. */
