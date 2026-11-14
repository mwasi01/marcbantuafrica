"""
Marcbantu Africa — Marcbantu Coin routes.

Internal credits (loyalty + platform currency). No customer cash is held
here; top-ups run through the mock rail until a licensed provider is wired
into coin_service.topup().
"""

from utils import (
    success_response, error_response, parse_json, require_auth,
    to_int, paginated_response, _sp,
)
from constants import HTTP, ErrorCode
from db import DB
from services import coin_service as coin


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
    # Clients hide the "add coins" control unless a rail is actually enabled.
    data["topup_enabled"] = coin.mock_rail_enabled(env)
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
# TOP-UP (mock rail)
# ============================================================
async def post_topup(request, env):
    """POST /api/coin/topup  {amount, provider?, reference?}

    Mock rail: the credit is applied immediately. A real provider plug-in
    only needs to verify the payment and pass its receipt as `reference`;
    the ledger, idempotency and balances stay exactly as they are.
    """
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
