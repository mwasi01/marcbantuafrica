"""
Marcbantu Africa — Marcbantu Coin routes.

Internal credits (loyalty + platform currency). No customer cash is held
here; provider-backed top-ups and cash-outs are recorded in durable orders
and settled only after verified provider notifications.
"""

import json
from datetime import datetime, timezone

from utils import (
    success_response, error_response, parse_json, require_auth,
    to_int, paginated_response, _sp, _get_header, log_event,
)
from constants import HTTP, ErrorCode
from db import DB
from services import coin_service as coin
from services import coin_payment_service as payments


def _coin_error(exc: coin.CoinError):
    return error_response(exc.message, status=exc.status, code=exc.code)


# ============================================================
# WALLET
# ============================================================
async def get_wallet(request, env):
    """GET /api/coin/wallet — balance, lifetime totals, recent ledger, rewards."""
    user, err = require_auth(request, env)
    if err:
        return err
    data = await coin.wallet_summary(DB(env), user['id'])
    options = payments.payment_options(env)
    data["topup_enabled"] = any(item["enabled"] for item in options["topups"])
    data["cashout_enabled"] = any(item["enabled"] for item in options["cashouts"])
    return success_response(data)


async def get_transactions(request, env):
    """GET /api/coin/transactions?page=1&page_size=25"""
    user, err = require_auth(request, env)
    if err:
        return err
    url = _sp(request)
    page = to_int(url.search_params.get('page', 1), 1)
    page_size = to_int(url.search_params.get('page_size', 25), 25)
    result = await coin.list_transactions(DB(env), user['id'], page, page_size)
    return paginated_response(result, message="Coin transactions")


# ============================================================
# TRANSFER
# ============================================================
async def post_transfer(request, env):
    """POST /api/coin/transfer  {to_farmer_id, amount, note?, idempotency_key?}"""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    recipient = to_int(data.get('to_farmer_id'))
    if not recipient:
        return error_response("to_farmer_id is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)
    if data.get('amount') is None:
        return error_response("amount is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)

    note = (data.get('note') or '').strip()[:200] or None
    key = (data.get('idempotency_key') or '').strip()[:120] or None

    try:
        txn = await coin.transfer(DB(env), user['id'], recipient, data.get('amount'),
                                  note=note, idempotency_key=key)
    except coin.CoinError as exc:
        return _coin_error(exc)
    return success_response(txn, message="Coins sent")


# ============================================================
# EARN
# ============================================================
async def post_earn(request, env):
    """POST /api/coin/earn  {code, ref_id?} — claim a reward from the catalogue."""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    code = (data.get('code') or '').strip()
    if not code:
        return error_response("code is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)
    # Money boundary: a farmer may only claim self-service rewards here.
    # Lesson, course, sale and referral rewards are granted server-side from
    # the event that justifies them, so they cannot be farmed by calling this.
    if code not in coin.CLIENT_CLAIMABLE:
        return error_response(
            "This reward is granted automatically and cannot be claimed",
            status=HTTP.FORBIDDEN, code="REWARD_NOT_CLAIMABLE")
    ref_id = data.get('ref_id')
    ref_id = str(ref_id)[:120] if ref_id is not None else None

    try:
        result = await coin.earn(DB(env), user['id'], code, ref_id=ref_id)
    except coin.CoinError as exc:
        return _coin_error(exc)
    return success_response(result, message="Reward credited")


# ============================================================
# REDEEM
# ============================================================
async def post_redeem(request, env):
    """POST /api/coin/redeem  {amount, note?, ref_type?, ref_id?}"""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    if data.get('amount') is None:
        return error_response("amount is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)

    try:
        result = await coin.redeem(
            DB(env), user['id'], data.get('amount'),
            note=(data.get('note') or '').strip()[:200] or None,
            ref_type=data.get('ref_type'), ref_id=data.get('ref_id'),
        )
    except coin.CoinError as exc:
        return _coin_error(exc)
    return success_response(result, message="Coins redeemed")


# ============================================================
# PAYMENT PROVIDERS
# ============================================================
def _provider_fetch():
    from js import fetch
    return fetch


def _order_view(order: dict) -> dict:
    return {
        "id": order["id"],
        "type": order["order_type"],
        "provider": order["provider"],
        "status": order["status"],
        "coin_amount": int(order["coin_amount"]),
        "currency": order["currency"],
        "amount_minor": int(order["amount_minor"]),
        "amount": payments.format_amount(int(order["amount_minor"])),
        "fx_rate": order["fx_rate"],
        "fx_source": order["fx_source"],
        "fx_as_of": order["fx_as_of"],
        "checkout_url": order.get("checkout_url"),
        "destination_mask": order.get("destination_mask"),
        "created_at": order["created_at"],
    }


async def get_payment_options(request, env):
    user, err = require_auth(request, env)
    if err:
        return err
    return success_response(payments.payment_options(env))


async def post_topup(request, env):
    """POST /api/coin/topup {amount, provider, currency, idempotency_key}."""
    user, err = require_auth(request, env)
    if err:
        return err
    data = await parse_json(request)
    if data.get("amount") is None:
        return error_response("amount is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)
    farmer = await DB(env).query_one("SELECT id, email, full_name, phone FROM farmers WHERE id = ?", [user["id"]])
    if not farmer:
        return error_response("Farmer account was not found", status=HTTP.NOT_FOUND,
                              code=ErrorCode.NOT_FOUND)
    try:
        order = await payments.start_topup(
            _provider_fetch(), DB(env), env, farmer,
            data.get("provider"), data.get("currency"), data.get("amount"),
            data.get("idempotency_key"),
        )
    except payments.PaymentError as exc:
        return _coin_error(exc)
    return success_response(_order_view(order), message="Payment checkout created", status=HTTP.CREATED)


async def post_cashout(request, env):
    """POST /api/coin/cashout {amount, provider, country, currency, method, account, bank_code?, idempotency_key}."""
    user, err = require_auth(request, env)
    if err:
        return err
    data = await parse_json(request)
    provider = str(data.get("provider") or "").strip().lower()
    country = str(data.get("country") or "").strip().upper()
    currency = str(data.get("currency") or "").strip().upper()
    method = str(data.get("method") or "").strip()
    market = payments.supported_market(provider, country, currency, method)
    if not market:
        return error_response("Cash-out market or method is not supported by this provider",
                              status=HTTP.BAD_REQUEST, code="UNSUPPORTED_MARKET")
    if not payments.provider_configured(env, provider, "cashout"):
        return error_response(f"{provider.title()} cash-outs are not configured",
                              status=HTTP.SERVICE_UNAVAILABLE, code="PROVIDER_UNAVAILABLE")
    if data.get("amount") is None:
        return error_response("amount is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)

    db = DB(env)
    farmer = await db.query_one("SELECT id, full_name FROM farmers WHERE id = ?", [user["id"]])
    if not farmer:
        return error_response("Farmer account was not found", status=HTTP.NOT_FOUND,
                              code=ErrorCode.NOT_FOUND)
    account = str(data.get("account") or "")
    bank_code = ""
    operator_code = ""
    if provider == "paystack":
        bank_code = str(data.get("bank_code") or "").strip().upper()
        allowed = {item["code"] for item in market.get("operators", ())}
        if bank_code not in allowed:
            return error_response("Choose a supported mobile-money operator",
                                  status=HTTP.BAD_REQUEST, code="UNSUPPORTED_OPERATOR")
    elif market.get("operators"):
        operator_code = str(data.get("operator_code") or "").strip().upper()
        allowed = {item["code"] for item in market["operators"]}
        if operator_code not in allowed:
            return error_response("Choose a supported mobile-money operator",
                                  status=HTTP.BAD_REQUEST, code="UNSUPPORTED_OPERATOR")
    try:
        quote = await payments.fx_quote(_provider_fetch(), currency, env)
        order = await payments.prepare_cashout(
            db, user["id"], provider, country, currency, method,
            data.get("amount"), data.get("idempotency_key"), quote, account,
            bank_code if provider == "paystack" else operator_code,
            payments.destination_fingerprint(
                account, str(getattr(env, "JWT_SECRET", "") or "")
            ),
        )
    except payments.PaymentError as exc:
        return _coin_error(exc)

    if order["status"] in ("awaiting_approval", "completed", "failed") or (
        order["status"] == "processing" and order.get("provider_resource_id")
    ):
        return success_response(_order_view(order), message="Cash-out status")
    try:
        result = await payments.dispatch_cashout(
            _provider_fetch(), env, farmer, order, market, account,
            bank_code if provider == "paystack" else operator_code,
        )
    except Exception as exc:
        log_event("coin_cashout_dispatch_uncertain", {
            "order_id": order["id"], "provider": provider, "error_type": type(exc).__name__,
        })
        await db.update("coin_payment_orders", {
            "status": "processing",
            "updated_at": datetime.now(timezone.utc).isoformat(),
        }, "id = ?", [order["id"]])
        latest = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
        return success_response(_order_view(latest), message="Cash-out is being reconciled", status=HTTP.ACCEPTED)

    if not result["accepted"]:
        if result["definitive"]:
            order = await payments.settle_cashout(db, order, False)
            return error_response(
                f"{result['message']}. Your MBC has been returned to your wallet.",
                status=HTTP.SERVICE_UNAVAILABLE, code="CASHOUT_REJECTED",
            )
        await db.update("coin_payment_orders", {
            "status": "processing",
            "updated_at": datetime.now(timezone.utc).isoformat(),
        }, "id = ?", [order["id"]])
        latest = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
        return success_response(_order_view(latest), message="Cash-out is being reconciled", status=HTTP.ACCEPTED)

    await db.update("coin_payment_orders", {
        "status": result["status"],
        "provider_resource_id": result["resource_id"],
        "updated_at": datetime.now(timezone.utc).isoformat(),
    }, "id = ?", [order["id"]])
    latest = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", [order["id"]])
    return success_response(_order_view(latest), message="Cash-out submitted", status=HTTP.ACCEPTED)


async def get_payment_order(request, env, order_id):
    user, err = require_auth(request, env)
    if err:
        return err
    order = await DB(env).query_one(
        "SELECT * FROM coin_payment_orders WHERE id = ? AND farmer_id = ?",
        [str(order_id), user["id"]],
    )
    if not order:
        return error_response("Payment order was not found", status=HTTP.NOT_FOUND,
                              code=ErrorCode.NOT_FOUND)
    return success_response(_order_view(order), message="Payment order status")


async def paystack_webhook(request, env):
    """POST /api/coin/webhooks/paystack — verify signed events before settlement."""
    secret = str(getattr(env, "PAYSTACK_SECRET_KEY", "") or "")
    if not secret:
        return error_response("Payment webhook is not configured", status=HTTP.SERVICE_UNAVAILABLE,
                              code="PROVIDER_UNAVAILABLE")
    try:
        raw_body = await request.text()
        event = json.loads(raw_body)
    except Exception:
        return error_response("Invalid webhook payload", status=HTTP.BAD_REQUEST, code="INVALID_WEBHOOK")
    signature = _get_header(request, "x-paystack-signature")
    if not payments.verify_paystack_signature(raw_body, signature, secret):
        return error_response("Invalid provider signature", status=HTTP.UNAUTHORIZED, code="INVALID_SIGNATURE")
    event_type = event.get("event")
    data = event.get("data") or {}
    db = DB(env)
    fetch = _provider_fetch()

    if event_type == "charge.success":
        reference = str(data.get("reference") or "")
        order = await db.query_one(
            "SELECT * FROM coin_payment_orders WHERE provider = 'paystack' AND order_type = 'topup'"
            " AND provider_reference = ?",
            [reference],
        )
        if not order:
            return error_response("Payment order was not found", status=HTTP.NOT_FOUND, code="ORDER_NOT_FOUND")
        try:
            verified = await payments.fetch_paystack_transaction(fetch, env, reference)
            if (verified.get("status") != "success"
                    or str(verified.get("currency") or "").upper() != order["currency"]
                    or int(verified.get("amount") or 0) != int(order["amount_minor"])):
                return error_response("Payment amount or currency did not match the order",
                                      status=HTTP.BAD_REQUEST, code="PAYMENT_MISMATCH")
            await payments.complete_topup(db, order, str(verified.get("id") or reference))
        except payments.PaymentError as exc:
            return _coin_error(exc)
        return success_response({"accepted": True})

    if event_type in ("transfer.success", "transfer.failed", "transfer.reversed"):
        reference = str(data.get("reference") or "")
        order = await db.query_one(
            "SELECT * FROM coin_payment_orders WHERE provider = 'paystack' AND order_type = 'cashout'"
            " AND provider_reference = ?",
            [reference],
        )
        if not order:
            return error_response("Cash-out order was not found", status=HTTP.NOT_FOUND, code="ORDER_NOT_FOUND")
        try:
            verified = await payments.fetch_paystack_transfer(fetch, env, reference)
            if (str(verified.get("currency") or "").upper() != order["currency"]
                    or int(verified.get("amount") or 0) != int(order["amount_minor"])):
                return error_response("Payout amount or currency did not match the order",
                                      status=HTTP.BAD_REQUEST, code="PAYOUT_MISMATCH")
            status = str(verified.get("status") or "").lower()
            if status == "success" and event_type == "transfer.success":
                await payments.settle_cashout(db, order, True, str(verified.get("transfer_code") or ""))
            elif status == "reversed" or event_type == "transfer.reversed":
                await payments.settle_cashout(
                    db, order, False, str(verified.get("transfer_code") or ""),
                    reversed_payout=True,
                )
            elif status == "failed":
                await payments.settle_cashout(db, order, False, str(verified.get("transfer_code") or ""))
        except payments.PaymentError as exc:
            return _coin_error(exc)
        return success_response({"accepted": True})

    return success_response({"ignored": True})


async def intasend_webhook(request, env):
    """POST /api/coin/webhooks/intasend — validate challenge and reconcile provider state."""
    challenge = str(getattr(env, "INTASEND_WEBHOOK_CHALLENGE", "") or "")
    if not challenge:
        return error_response("Payment webhook is not configured", status=HTTP.SERVICE_UNAVAILABLE,
                              code="PROVIDER_UNAVAILABLE")
    data = await parse_json(request)
    import hmac
    if not hmac.compare_digest(str(data.get("challenge") or ""), challenge):
        return error_response("Invalid provider challenge", status=HTTP.UNAUTHORIZED, code="INVALID_SIGNATURE")
    topic = str(data.get("topic") or "")
    db = DB(env)
    fetch = _provider_fetch()

    if topic == "collection_event":
        order_ref = str(data.get("api_ref") or "")
        order = await db.query_one(
            "SELECT * FROM coin_payment_orders WHERE provider = 'intasend' AND order_type = 'topup'"
            " AND provider_reference = ?",
            [order_ref],
        )
        if not order:
            return error_response("Payment order was not found", status=HTTP.NOT_FOUND, code="ORDER_NOT_FOUND")
        try:
            invoice = await payments.fetch_intasend_payment(fetch, env, str(data.get("invoice_id") or ""))
            try:
                invoice_minor = int(
                    (payments.Decimal(str(invoice.get("value"))) * payments.MINOR_UNITS)
                    .quantize(payments.Decimal("1"))
                )
            except (TypeError, ValueError, payments.InvalidOperation):
                invoice_minor = -1
            if (invoice.get("state") == "COMPLETE"
                    and str(invoice.get("api_ref") or "") == order["provider_reference"]
                    and str(invoice.get("currency") or "").upper() == order["currency"]
                    and invoice_minor == int(order["amount_minor"])):
                await payments.complete_topup(db, order, str(invoice.get("invoice_id") or ""))
        except payments.PaymentError as exc:
            return _coin_error(exc)
        return success_response({"accepted": True})

    if topic == "send_money_event":
        reference = str(data.get("batch_reference") or "")
        order = await db.query_one(
            "SELECT * FROM coin_payment_orders WHERE provider = 'intasend' AND order_type = 'cashout'"
            " AND provider_reference = ?",
            [reference],
        )
        if not order:
            return error_response("Cash-out order was not found", status=HTTP.NOT_FOUND, code="ORDER_NOT_FOUND")
        tracking_id = str(data.get("tracking_id") or order.get("provider_resource_id") or "")
        if not tracking_id:
            return success_response({"accepted": True})
        try:
            batch = await payments.fetch_intasend_payout(fetch, env, tracking_id)
            transactions = batch.get("transactions") or []
            if (str(batch.get("batch_reference") or "") != order["provider_reference"]
                    or (order.get("provider_resource_id")
                        and str(order["provider_resource_id"]) != tracking_id)):
                return error_response("Payout batch did not match the cash-out order",
                                      status=HTTP.BAD_REQUEST, code="PAYOUT_MISMATCH")
            if len(transactions) == 1:
                transaction = transactions[0]
                code = str(transaction.get("status_code") or "")
                try:
                    transaction_amount = payments.Decimal(str(transaction.get("amount")))
                    expected_amount = payments.Decimal(int(order["amount_minor"])) / payments.MINOR_UNITS
                except (TypeError, ValueError, payments.InvalidOperation):
                    transaction_amount = payments.Decimal("-1")
                    expected_amount = payments.Decimal("0")
                if (str(transaction.get("idempotency_key") or "") != order["provider_reference"]
                        or str(transaction.get("currency") or "").upper() != order["currency"]
                        or transaction_amount != expected_amount):
                    return error_response("Payout transaction did not match the cash-out order",
                                          status=HTTP.BAD_REQUEST, code="PAYOUT_MISMATCH")
                if code == "TS100":
                    await payments.settle_cashout(db, order, True, tracking_id)
                elif code in ("TF103", "TF105", "TF106", "TC108"):
                    await payments.settle_cashout(db, order, False, tracking_id)
        except payments.PaymentError as exc:
            return _coin_error(exc)
        return success_response({"accepted": True})

    return success_response({"ignored": True})


# ============================================================
# LEGACY MOCK TOP-UP (non-production opt-in only)
# ============================================================
async def post_mock_topup(request, env):
    """Legacy mock rail retained for explicit non-production tests only."""
    user, err = require_auth(request, env)
    if err:
        return err

    data = await parse_json(request)
    if data.get('amount') is None:
        return error_response("amount is required", status=HTTP.BAD_REQUEST,
                              code=ErrorCode.MISSING_FIELD)

    # Coins are redeemable, so the mock rail mints real value. Refuse it
    # unless the environment explicitly opts in outside production.
    if not coin.mock_rail_enabled(env):
        return error_response(
            "Top-ups are not available yet. A payment provider must be connected.",
            status=HTTP.FORBIDDEN, code="RAIL_DISABLED")

    provider = (data.get('provider') or 'mock').strip()[:40]
    reference = data.get('reference')
    reference = str(reference)[:120] if reference is not None else None

    try:
        result = await coin.topup(DB(env), user['id'], data.get('amount'),
                                  provider=provider, reference=reference)
    except coin.CoinError as exc:
        return _coin_error(exc)
    return success_response(result, message="Top-up credited")


# ============================================================
# INSIGHTS
# ============================================================
async def leaderboard(request, env):
    """GET /api/coin/leaderboard?limit=10"""
    user, err = require_auth(request, env)
    if err:
        return err
    url = _sp(request)
    limit = to_int(url.search_params.get('limit', 10), 10)
    rows = await coin.leaderboard(DB(env), limit)
    me = user['id']
    for i, row in enumerate(rows, start=1):
        row['rank'] = i
        row['is_me'] = row.get('farmer_id') == me
    return success_response(rows)


async def stats(request, env):
    """GET /api/coin/stats — platform-wide supply figures."""
    user, err = require_auth(request, env)
    if err:
        return err
    return success_response(await coin.stats(DB(env)))
