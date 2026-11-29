"""Provider-backed MBC checkout and cash-out helpers.

The wallet ledger remains authoritative. Provider credentials stay in Worker
secrets, and an order is settled only after a provider callback is verified.
"""

from __future__ import annotations

import hashlib
import hmac
import json
import time
import uuid
from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation, ROUND_HALF_UP

from services import coin_service as coin

FX_URL = "https://open.er-api.com/v6/latest/TND"
FX_SOURCE = "ExchangeRate-API Open Access"
MAX_FX_AGE_SECONDS = 48 * 60 * 60
MINOR_UNITS = 100

TOPUP_CURRENCIES = {
    "intasend": ("KES", "USD", "EUR", "GBP", "UGX", "TZS", "RWF"),
    "paystack": ("KES", "USD", "NGN", "GHS", "ZAR"),
}

# Markets are limited to payout rails documented by each provider.
PAYOUT_MARKETS = {
    "intasend": (
        {"country": "KE", "currency": "KES", "method": "MPESA-B2C", "type": "phone"},
        {"country": "UG", "currency": "UGX", "method": "INTASEND-XB", "type": "phone",
         "operators": ({"code": "MTN", "name": "MTN"}, {"code": "AIRTEL", "name": "Airtel"})},
        {"country": "TZ", "currency": "TZS", "method": "INTASEND-XB", "type": "phone",
         "operators": (
             {"code": "VODACOM", "name": "Vodacom"},
             {"code": "AIRTEL", "name": "Airtel"},
             {"code": "TIGO", "name": "Tigo"},
             {"code": "HALOTEL", "name": "Halotel"},
         )},
        {"country": "RW", "currency": "RWF", "method": "INTASEND-XB", "type": "phone",
         "operators": ({"code": "MTN", "name": "MTN"}, {"code": "AIRTEL", "name": "Airtel"})},
    ),
    "paystack": (
        {"country": "KE", "currency": "KES", "method": "mobile_money", "type": "phone",
         "operators": ({"code": "MPESA", "name": "M-Pesa"},)},
        {"country": "GH", "currency": "GHS", "method": "mobile_money", "type": "phone",
         "operators": (
             {"code": "MTN", "name": "MTN"},
             {"code": "ATL", "name": "AirtelTigo"},
             {"code": "VOD", "name": "Vodafone"},
         )},
    ),
}


class PaymentError(coin.CoinError):
    """A payment-specific error that can be returned by the coin routes."""


def _env(env, name: str, default: str = "") -> str:
    value = getattr(env, name, default) if env is not None else default
    return str(value or "").strip()


def provider_configured(env, provider: str, operation: str) -> bool:
    if provider == "intasend":
        if operation == "topup":
            return bool(_env(env, "INTASEND_PUBLISHABLE_KEY") and _env(env, "INTASEND_SECRET_KEY"))
        return bool(_env(env, "INTASEND_SECRET_KEY"))
    if provider == "paystack":
        return bool(_env(env, "PAYSTACK_SECRET_KEY"))
    return False


def payment_options(env) -> dict:
    topups = []
    payouts = []
    for provider, currencies in TOPUP_CURRENCIES.items():
        topups.extend({
            "provider": provider,
            "currency": currency,
            "enabled": provider_configured(env, provider, "topup"),
        } for currency in currencies)
    for provider, markets in PAYOUT_MARKETS.items():
        for market in markets:
            payouts.append({
                **market,
                "provider": provider,
                "enabled": provider_configured(env, provider, "cashout"),
            })
    return {
        "mbc_price_tnd": "1.00",
        "fx_source": FX_SOURCE,
        "topups": topups,
        "cashouts": payouts,
    }


def _as_python(value):
    return value.to_py() if hasattr(value, "to_py") else value


async def _response_json(response) -> dict:
    payload = _as_python(await response.json())
    return payload if isinstance(payload, dict) else {}


async def request_json(fetch, url: str, method: str, headers: dict, payload=None) -> tuple:
    """Return (HTTP status, JSON body); raise on transport failures."""
    options = {"method": method, "headers": headers}
    if payload is not None:
        options["body"] = json.dumps(payload)
    response = await fetch(url, **options)
    return int(response.status), await _response_json(response)


async def fx_quote(fetch, currency: str, env=None) -> dict:
    currency = str(currency or "").strip().upper()
    if currency == "TND":
        return {"currency": "TND", "rate": Decimal("1"), "source": FX_SOURCE,
                "as_of": datetime.now(timezone.utc).isoformat()}
    if not currency.isalpha() or len(currency) != 3:
        raise PaymentError("Unsupported payment currency", 400, "UNSUPPORTED_CURRENCY")

    url = _env(env, "MBC_TND_FX_URL", FX_URL)
    status, data = await request_json(fetch, url, "GET", {"Accept": "application/json"})
    if status >= 300 or data.get("result") != "success" or data.get("base_code") != "TND":
        raise PaymentError("The TND exchange-rate feed is unavailable", 503, "FX_UNAVAILABLE")
    updated = data.get("time_last_update_unix")
    try:
        updated_at = int(updated)
        age = int(time.time()) - updated_at
        rate = Decimal(str(data.get("rates", {}).get(currency)))
    except (TypeError, ValueError, InvalidOperation):
        raise PaymentError("The TND exchange-rate feed returned an invalid quote", 503, "FX_INVALID")
    if age < -300 or age > MAX_FX_AGE_SECONDS or not rate.is_finite() or rate <= 0:
        raise PaymentError("The TND exchange-rate quote is stale or invalid", 503, "FX_STALE")
    return {
        "currency": currency,
        "rate": rate,
        "source": FX_SOURCE,
        "as_of": datetime.fromtimestamp(updated_at, timezone.utc).isoformat(),
    }


def amount_minor(coin_amount: int, rate: Decimal) -> int:
    """Convert whole MBC at 1 TND/MBC to the provider currency's minor unit."""
    if isinstance(coin_amount, bool) or not isinstance(coin_amount, int) or coin_amount < 1:
        raise PaymentError("Amount must be a positive whole number of MBC", 400, "INVALID_AMOUNT")
    value = (Decimal(coin_amount) * rate * MINOR_UNITS).quantize(Decimal("1"), rounding=ROUND_HALF_UP)
    if value <= 0:
        raise PaymentError("The converted payment amount is too small", 400, "INVALID_AMOUNT")
    return int(value)


def _money(minor: int) -> str:
    return str((Decimal(minor) / MINOR_UNITS).quantize(Decimal("0.01")))


def format_amount(minor: int) -> str:
    return _money(minor)


def new_order_id() -> str:
    return "mbc_" + uuid.uuid4().hex


def verify_paystack_signature(raw_body: str, signature: str, secret: str) -> bool:
    if not raw_body or not signature or not secret:
        return False
    expected = hmac.new(secret.encode("utf-8"), raw_body.encode("utf-8"), hashlib.sha512).hexdigest()
    return hmac.compare_digest(expected, signature)


def intasend_api_base(env) -> str:
    environment = _env(env, "INTASEND_ENVIRONMENT", "sandbox").lower()
    return "https://api.intasend.com/api/v1" if environment == "production" else "https://sandbox.intasend.com/api/v1"


def destination_mask(account: str) -> str:
    digits = "".join(ch for ch in str(account or "") if ch.isdigit())
    return ("*" * max(0, len(digits) - 4)) + digits[-4:]


def destination_fingerprint(account: str, secret: str) -> str:
    digits = "".join(ch for ch in str(account or "") if ch.isdigit())
    return hmac.new(secret.encode("utf-8"), digits.encode("utf-8"), hashlib.sha256).hexdigest()


def supported_market(provider: str, country: str, currency: str, method: str) -> dict | None:
    for market in PAYOUT_MARKETS.get(provider, ()):
        if (market["country"] == country and market["currency"] == currency
                and market["method"] == method):
            return market
    return None


async def fetch_paystack_transaction(fetch, env, reference: str) -> dict:
    secret = _env(env, "PAYSTACK_SECRET_KEY")
    if not secret:
        raise PaymentError("Paystack is not configured", 503, "PROVIDER_UNAVAILABLE")
    status, data = await request_json(
        fetch, f"https://api.paystack.co/transaction/verify/{reference}", "GET",
        {"Authorization": f"Bearer {secret}", "Accept": "application/json"},
    )
    if status >= 300 or not data.get("status"):
        raise PaymentError("Paystack could not verify this payment", 503, "PAYMENT_VERIFY_FAILED")
    return data.get("data") or {}


async def fetch_intasend_payment(fetch, env, invoice_id: str) -> dict:
    secret = _env(env, "INTASEND_SECRET_KEY")
    if not secret:
        raise PaymentError("IntaSend verification is not configured", 503, "PROVIDER_UNAVAILABLE")
    status, data = await request_json(
        fetch, f"{intasend_api_base(env)}/payment/status/", "POST",
        {"Authorization": f"Bearer {secret}", "Content-Type": "application/json"},
        {"invoice_id": invoice_id},
    )
    if status >= 300:
        raise PaymentError("IntaSend could not verify this payment", 503, "PAYMENT_VERIFY_FAILED")
    return data.get("invoice") or {}


async def fetch_paystack_transfer(fetch, env, reference: str) -> dict:
    secret = _env(env, "PAYSTACK_SECRET_KEY")
    if not secret:
        raise PaymentError("Paystack verification is not configured", 503, "PROVIDER_UNAVAILABLE")
    status, data = await request_json(
        fetch, f"https://api.paystack.co/transfer/verify/{reference}", "GET",
        {"Authorization": f"Bearer {secret}", "Accept": "application/json"},
    )
    if status >= 300 or not data.get("status"):
        raise PaymentError("Paystack could not verify this transfer", 503, "PAYOUT_VERIFY_FAILED")
    return data.get("data") or {}


async def fetch_intasend_payout(fetch, env, tracking_id: str) -> dict:
    secret = _env(env, "INTASEND_SECRET_KEY")
    if not secret:
        raise PaymentError("IntaSend verification is not configured", 503, "PROVIDER_UNAVAILABLE")
    status, data = await request_json(
        fetch, f"{intasend_api_base(env)}/send-money/status/", "POST",
        {"Authorization": f"Bearer {secret}", "Content-Type": "application/json"},
        {"tracking_id": tracking_id},
    )
    if status >= 300:
        raise PaymentError("IntaSend could not verify this payout", 503, "PAYOUT_VERIFY_FAILED")
    return data


async def start_topup(fetch, db, env, farmer: dict, provider: str, currency: str,
                      amount, idempotency_key: str) -> dict:
    provider = str(provider or "").strip().lower()
    currency = str(currency or "").strip().upper()
    try:
        amount = coin._amount(amount)
    except coin.CoinError as exc:
        raise PaymentError(exc.message, exc.status, exc.code)
    if amount < 1 or amount > 1_000_000:
        raise PaymentError("Top-up must be between 1 and 1,000,000 MBC", 400, "INVALID_AMOUNT")
    if provider not in TOPUP_CURRENCIES or currency not in TOPUP_CURRENCIES[provider]:
        raise PaymentError("This provider does not support the selected currency", 400, "UNSUPPORTED_MARKET")
    if not provider_configured(env, provider, "topup"):
        raise PaymentError(f"{provider.title()} top-ups are not configured", 503, "PROVIDER_UNAVAILABLE")
    idempotency_key = str(idempotency_key or "").strip()[:120]
    if not idempotency_key:
        raise PaymentError("idempotency_key is required", 400, "MISSING_FIELD")

    existing = await db.query_one(
        "SELECT * FROM coin_payment_orders WHERE farmer_id = ? AND order_type = 'topup' AND idempotency_key = ?",
        [farmer["id"], idempotency_key],
    )
    if existing:
        if (existing["provider"] != provider or existing["currency"] != currency
                or int(existing["coin_amount"]) != amount):
            raise PaymentError("Idempotency key was already used for a different order", 409, "IDEMPOTENCY_CONFLICT")
        if existing["status"] == "failed":
            raise PaymentError("This checkout failed. Start a new payment attempt.", 409, "PAYMENT_FAILED")
        if existing["status"] == "completed" or existing.get("checkout_url"):
            return existing

    email = str(farmer.get("email") or "").strip()
    if not email:
        raise PaymentError("Add an email address to your profile before paying", 400, "EMAIL_REQUIRED")
    if existing:
        quote = {
            "rate": Decimal(str(existing["fx_rate"])),
            "source": existing["fx_source"],
            "as_of": existing["fx_as_of"],
        }
        minor = int(existing["amount_minor"])
    else:
        quote = await fx_quote(fetch, currency, env)
        minor = amount_minor(amount, quote["rate"])
    if provider == "paystack":
        minimum_minor_units = {"KES": 300, "USD": 200, "NGN": 5000, "GHS": 10, "ZAR": 100}
        minimum = minimum_minor_units[currency]
    else:
        minimum_units = {
            "KES": Decimal("0.10"), "USD": Decimal("0.10"),
            "EUR": Decimal("0.10"), "GBP": Decimal("0.10"),
            "UGX": Decimal("500"), "TZS": Decimal("500"), "RWF": Decimal("0.10"),
        }
        minimum = int(minimum_units[currency] * MINOR_UNITS)
    if minor < minimum:
        raise PaymentError("The converted amount is below the provider's minimum",
                           400, "BELOW_PROVIDER_MINIMUM")
    order_id = existing["id"] if existing else new_order_id()
    now = datetime.now(timezone.utc).isoformat()
    if not existing:
        try:
            await db.insert("coin_payment_orders", {
                "id": order_id, "farmer_id": farmer["id"], "order_type": "topup", "provider": provider,
                "status": "pending", "coin_amount": amount, "currency": currency, "amount_minor": minor,
                "fx_rate": str(quote["rate"]), "fx_source": quote["source"], "fx_as_of": quote["as_of"],
                "provider_reference": order_id, "idempotency_key": idempotency_key,
                "created_at": now, "updated_at": now,
            })
        except Exception as exc:
            if "UNIQUE" not in str(exc).upper():
                raise
            existing = await db.query_one(
                "SELECT * FROM coin_payment_orders WHERE farmer_id = ? AND order_type = 'topup' AND idempotency_key = ?",
                [farmer["id"], idempotency_key],
            )
            if not existing:
                raise
            if (existing["provider"] != provider or existing["currency"] != currency
                    or int(existing["coin_amount"]) != amount):
                raise PaymentError("Idempotency key was already used for a different order", 409, "IDEMPOTENCY_CONFLICT")
            if existing.get("checkout_url"):
                return existing
            order_id = existing["id"]

    if provider == "intasend":
        names = str(farmer.get("full_name") or "Farmer").split(maxsplit=1)
        payload = {
            "amount": _money(minor), "currency": currency, "email": email,
            "first_name": names[0][:45], "last_name": (names[1] if len(names) > 1 else names[0])[:45],
            "phone_number": str(farmer.get("phone") or "").lstrip("+"),
            "api_ref": order_id, "unique_api_ref": True, "channel": "MOBILE", "is_mobile": True,
            "redirect_url": _env(env, "FRONTEND_URL", "https://marcbantuafrica.com").rstrip("/") + "/wallet.html?payment=" + order_id,
        }
        url = f"{intasend_api_base(env)}/checkout/"
        headers = {"X-IntaSend-Public-API-Key": _env(env, "INTASEND_PUBLISHABLE_KEY"),
                   "Content-Type": "application/json"}
    else:
        if not email:
            raise PaymentError("Paystack requires an email address", 400, "EMAIL_REQUIRED")
        payload = {
            "email": email, "amount": minor, "currency": currency, "reference": order_id,
            "callback_url": _env(env, "FRONTEND_URL", "https://marcbantuafrica.com").rstrip("/") + "/wallet.html?payment=" + order_id,
            "metadata": {"mbc_order_id": order_id, "mbc_amount": amount},
        }
        url = "https://api.paystack.co/transaction/initialize"
        headers = {"Authorization": f"Bearer {_env(env, 'PAYSTACK_SECRET_KEY')}",
                   "Content-Type": "application/json"}

    try:
        status, response = await request_json(fetch, url, "POST", headers, payload)
    except Exception as exc:
        await db.update("coin_payment_orders", {"status": "processing", "updated_at": now},
                        "id = ?", [order_id])
        raise PaymentError("Payment initialization could not be confirmed; refresh payment status before retrying",
                           503, "PAYMENT_INIT_UNKNOWN") from exc

    if 400 <= status < 500 or (provider == "paystack" and not response.get("status") and status < 500):
        await db.update("coin_payment_orders", {"status": "failed", "updated_at": now},
                        "id = ?", [order_id])
        raise PaymentError("The payment provider rejected the checkout request", 503, "PAYMENT_INIT_FAILED")
    if status >= 500 or (provider == "paystack" and not response.get("status")):
        await db.update("coin_payment_orders", {"status": "processing", "updated_at": now},
                        "id = ?", [order_id])
        raise PaymentError(
            "The provider response was inconclusive; retry with the same idempotency key before starting another checkout",
            503, "PAYMENT_INIT_UNKNOWN",
        )
    data = response.get("data", {}) if provider == "paystack" else response
    checkout_url = data.get("authorization_url") if provider == "paystack" else data.get("url")
    resource_id = data.get("reference") if provider == "paystack" else data.get("id")
    if not checkout_url or not str(checkout_url).startswith("https://"):
        await db.update("coin_payment_orders", {"status": "processing", "updated_at": now},
                        "id = ?", [order_id])
        raise PaymentError("Provider created an order without a valid checkout URL", 503, "CHECKOUT_URL_MISSING")
    await db.update("coin_payment_orders", {
        "provider_resource_id": str(resource_id or order_id),
        "checkout_url": str(checkout_url),
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }, "id = ?", [order_id])
    return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order_id])


async def prepare_cashout(db, farmer_id: int, provider: str, country: str, currency: str,
                          method: str, amount, idempotency_key: str, quote: dict,
                          account: str, operator_code: str, fingerprint: str) -> dict:
    try:
        amount = coin._amount(amount)
    except coin.CoinError as exc:
        raise PaymentError(exc.message, exc.status, exc.code)
    if amount < 1 or amount > 100_000:
        raise PaymentError("Cash-out must be between 1 and 100,000 MBC", 400, "INVALID_AMOUNT")
    market = supported_market(provider, country, currency, method)
    if not market:
        raise PaymentError("Cash-out market or method is not supported by this provider", 400, "UNSUPPORTED_MARKET")
    account = "".join(ch for ch in str(account or "") if ch.isdigit())
    if len(account) < 9 or len(account) > 24:
        raise PaymentError("Enter a valid payout account or mobile number", 400, "INVALID_DESTINATION")
    idempotency_key = str(idempotency_key or "").strip()[:120]
    if not idempotency_key:
        raise PaymentError("idempotency_key is required", 400, "MISSING_FIELD")
    minor = amount_minor(amount, quote["rate"])
    existing = await db.query_one(
        "SELECT * FROM coin_payment_orders WHERE farmer_id = ? AND order_type = 'cashout' AND idempotency_key = ?",
        [farmer_id, idempotency_key],
    )
    if existing:
        if (existing["provider"] != provider or existing["currency"] != currency
                or existing["payout_method"] != method or int(existing["coin_amount"]) != amount
                or existing["destination_hash"] != fingerprint
                or (existing.get("payout_operator_code") or "") != operator_code):
            raise PaymentError("Idempotency key was already used for a different order", 409, "IDEMPOTENCY_CONFLICT")
        return existing

    wallet = await coin.ensure_wallet(db, farmer_id)
    coin._require_active(wallet)
    if int(wallet["balance"]) < amount:
        raise PaymentError("Not enough MBC for this cash-out", 400, "INSUFFICIENT_COINS")
    order_id = new_order_id()
    txn_id = "mbc_" + uuid.uuid4().hex
    now = datetime.now(timezone.utc).isoformat()
    try:
        await db.execute_many([
            (
                "INSERT INTO coin_transactions (id, kind, status, from_farmer, amount, note, ref_type, ref_id,"
                " idempotency_key, created_by, created_at) VALUES (?, 'redeem', 'pending', ?, ?, ?, 'cashout', ?, ?, ?, ?)",
                [txn_id, farmer_id, amount, f"Cash-out via {provider}", order_id,
                 "cashout_" + order_id, farmer_id, now],
            ),
            (
                "UPDATE coin_wallets SET balance = balance - ?, lifetime_spent = lifetime_spent + ?,"
                " updated_at = ? WHERE farmer_id = ?",
                [amount, amount, now, farmer_id],
            ),
            (
                "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
                " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'cashout_pending', ?)",
                [txn_id, farmer_id, -amount, farmer_id, now],
            ),
            (
                "INSERT INTO coin_payment_orders (id, farmer_id, order_type, provider, status, coin_amount,"
                " currency, amount_minor, fx_rate, fx_source, fx_as_of, provider_reference, payout_method,"
                " payout_operator_code, destination_mask, destination_hash, coin_transaction_id,"
                " idempotency_key, created_at, updated_at)"
                " VALUES (?, ?, 'cashout', ?, 'pending', ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)",
                [order_id, farmer_id, provider, amount, currency, minor, str(quote["rate"]),
                 quote["source"], quote["as_of"], order_id, method, operator_code,
                 destination_mask(account), fingerprint,
                 txn_id, idempotency_key, now, now],
            ),
        ])
    except Exception as exc:
        if "CHECK" in str(exc).upper() or "balance >= 0" in str(exc):
            raise PaymentError("Not enough MBC for this cash-out", 400, "INSUFFICIENT_COINS") from exc
        if "UNIQUE" in str(exc).upper():
            existing = await db.query_one(
                "SELECT * FROM coin_payment_orders WHERE farmer_id = ? AND order_type = 'cashout' AND idempotency_key = ?",
                [farmer_id, idempotency_key],
            )
            if existing:
                return existing
        raise
    return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order_id])


async def dispatch_cashout(fetch, env, farmer: dict, order: dict, market: dict,
                           account: str, operator_code: str = "") -> dict:
    amount = _money(int(order["amount_minor"]))
    if order["provider"] == "intasend":
        secret = _env(env, "INTASEND_SECRET_KEY")
        requires_approval = "NO" if _env(env, "INTASEND_PAYOUT_AUTO_APPROVE").lower() in ("1", "true", "yes") else "YES"
        body = {
            "currency": order["currency"], "country": market["country"],
            "provider": market["method"], "requires_approval": requires_approval,
            "batch_reference": order["provider_reference"],
            "transactions": [{
                "name": str(farmer.get("full_name") or "Farmer")[:240],
                "account": "".join(ch for ch in str(account) if ch.isdigit()),
                "amount": amount,
                "narrative": "Marcbantu Coin cash-out",
                "idempotency_key": order["provider_reference"],
                **({"operator_code": operator_code} if operator_code else {}),
            }],
        }
        status, data = await request_json(
            fetch, f"{intasend_api_base(env)}/send-money/initiate/", "POST",
            {"Authorization": f"Bearer {secret}", "Content-Type": "application/json"}, body,
        )
        if status >= 300 or not data.get("tracking_id"):
            return {"accepted": False, "definitive": 400 <= status < 500,
                    "message": str(data.get("detail") or data.get("message") or "IntaSend rejected the payout")}
        return {"accepted": True, "resource_id": str(data["tracking_id"]),
                "status": "awaiting_approval" if requires_approval == "YES" else "processing"}

    secret = _env(env, "PAYSTACK_SECRET_KEY")
    recipient_payload = {
        "type": "mobile_money", "name": str(farmer.get("full_name") or "Farmer")[:100],
        "account_number": "".join(ch for ch in str(account) if ch.isdigit()),
        "bank_code": operator_code, "currency": order["currency"],
    }
    status, recipient = await request_json(
        fetch, "https://api.paystack.co/transferrecipient", "POST",
        {"Authorization": f"Bearer {secret}", "Content-Type": "application/json"}, recipient_payload,
    )
    recipient_data = recipient.get("data", {})
    if status >= 300 or not recipient.get("status") or not recipient_data.get("recipient_code"):
        return {"accepted": False, "definitive": status < 500,
                "message": str(recipient.get("message") or "Paystack rejected the payout destination")}
    status, transfer = await request_json(
        fetch, "https://api.paystack.co/transfer", "POST",
        {"Authorization": f"Bearer {secret}", "Content-Type": "application/json"},
        {
            "source": "balance", "amount": int(order["amount_minor"]),
            "currency": order["currency"], "reference": order["provider_reference"],
            "recipient": recipient_data["recipient_code"], "reason": "Marcbantu Coin cash-out",
        },
    )
    transfer_data = transfer.get("data", {})
    if status >= 300 or not transfer.get("status"):
        return {"accepted": False, "definitive": status < 500,
                "message": str(transfer.get("message") or "Paystack rejected the transfer")}
    return {"accepted": True, "resource_id": str(transfer_data.get("transfer_code") or order["provider_reference"]),
            "status": "processing"}


async def settle_cashout(db, order: dict, succeeded: bool, provider_resource_id: str = None,
                         reversed_payout: bool = False) -> dict:
    current = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
    if not current:
        raise PaymentError("Cash-out order was not found", 404, "ORDER_NOT_FOUND")
    order = current
    if order.get("status") in ("failed", "reversed") or (
        order.get("status") == "completed" and not reversed_payout
    ):
        return order
    if reversed_payout and order.get("status") != "completed":
        return order
    now = datetime.now(timezone.utc).isoformat()
    if succeeded:
        try:
            await db.execute_many([
                ("INSERT INTO coin_payment_settlements (order_id, outcome, created_at) VALUES (?, 'cashout_paid', ?)",
                 [order["id"], now]),
                ("UPDATE coin_payment_orders SET status = 'completed', provider_resource_id = COALESCE(?, provider_resource_id),"
                 " updated_at = ? WHERE id = ? AND status IN ('pending', 'processing', 'awaiting_approval')",
                 [provider_resource_id, now, order["id"]]),
                ("UPDATE coin_transactions SET status = 'completed' WHERE id = ? AND status = 'pending'",
                 [order["coin_transaction_id"]]),
                ("UPDATE coin_entries SET kind = 'cashout' WHERE transaction_id = ? AND kind = 'cashout_pending'",
                 [order["coin_transaction_id"]]),
            ])
        except Exception as exc:
            if "UNIQUE" in str(exc).upper():
                return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
            raise
        return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])

    refund_id = "mbc_" + uuid.uuid4().hex
    settlement_outcome = "cashout_reversed" if reversed_payout else "cashout_refunded"
    refund_ref_type = "cashout_reversal" if reversed_payout else "cashout_refund"
    refund_note = "Reversed cash-out refund" if reversed_payout else "Failed cash-out refund"
    try:
        await db.execute_many([
            ("INSERT INTO coin_payment_settlements (order_id, outcome, created_at) VALUES (?, ?, ?)",
             [order["id"], settlement_outcome, now]),
            (
                "INSERT INTO coin_transactions (id, kind, status, to_farmer, amount, note, ref_type, ref_id,"
                " idempotency_key, created_by, created_at) VALUES (?, 'adjustment', 'completed', ?, ?, ?,"
                " ?, ?, ?, ?, ?)",
                [refund_id, order["farmer_id"], order["coin_amount"], refund_note, refund_ref_type,
                 order["id"], settlement_outcome + "_" + order["id"], order["farmer_id"], now],
            ),
            (
                "UPDATE coin_wallets SET balance = balance + ?, lifetime_spent = MAX(0, lifetime_spent - ?),"
                " updated_at = ? WHERE farmer_id = ?",
                [order["coin_amount"], order["coin_amount"], now, order["farmer_id"]],
            ),
            (
                "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
                " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), ?, ?)",
                [refund_id, order["farmer_id"], order["coin_amount"], order["farmer_id"],
                 "cashout_reversal" if reversed_payout else "cashout_refund", now],
            ),
            ("UPDATE coin_transactions SET status = 'reversed' WHERE id = ? AND status = ?",
             [order["coin_transaction_id"], "completed" if reversed_payout else "pending"]),
            (
                "UPDATE coin_payment_orders SET status = ?, refund_transaction_id = ?,"
                " provider_resource_id = COALESCE(?, provider_resource_id), updated_at = ?"
                " WHERE id = ? AND status IN ('pending', 'processing', 'awaiting_approval', 'completed')",
                ["reversed" if reversed_payout else "failed", refund_id, provider_resource_id, now, order["id"]],
            ),
        ])
    except Exception as exc:
        if "UNIQUE" in str(exc).upper():
            return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
        raise
    return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])


async def complete_topup(db, order: dict, provider_reference: str) -> dict:
    if order.get("status") == "completed":
        return order
    try:
        transaction = await coin.topup(
            db, order["farmer_id"], order["coin_amount"],
            provider=order["provider"], reference=order["provider_reference"],
        )
    except coin.CoinError as exc:
        if exc.code != "DUPLICATE_REFERENCE":
            raise
        transaction = await db.query_one(
            "SELECT id FROM coin_transactions WHERE kind = 'topup' AND ref_id = ?",
            [order["provider_reference"]],
        )
        if not transaction:
            raise
    except Exception as exc:
        if "UNIQUE" not in str(exc).upper():
            raise
        transaction = await db.query_one(
            "SELECT id FROM coin_transactions WHERE kind = 'topup' AND ref_id = ?",
            [order["provider_reference"]],
        )
        if not transaction:
            raise
    await db.execute(
        "UPDATE coin_payment_orders SET status = 'completed', coin_transaction_id = ?,"
        " provider_resource_id = ?, updated_at = ? WHERE id = ? AND status != 'completed'",
        [transaction["id"], str(provider_reference), datetime.now(timezone.utc).isoformat(), order["id"]],
    )
    return await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
