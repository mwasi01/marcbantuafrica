"""
Marcbantu Africa — Marcbantu Coin service (internal credits).

Money-safety rules this module follows
--------------------------------------
1. Integers only. Every amount is a whole coin; no float ever touches a
   balance. (Float money bugs are the most common payment defect there is.)
2. The ledger is append-only. `coin_entries` is the truth; the balance on
   `coin_wallets` is a cached projection written in the same transaction.
3. One transaction = one D1 batch. D1 executes a batch atomically, so a
   transfer can never debit a sender without crediting the recipient.
4. `coin_wallets.balance` has CHECK (balance >= 0). An overdraw makes the
   batch fail and roll back instead of producing a negative balance.
5. Idempotency. Every transfer may carry an `idempotency_key` with a UNIQUE
   index, so a mobile retry (flaky network, queued offline write) cannot
   double-spend.
6. Transfers are balanced: the two ledger entries sum to zero. Earn/topup
   mint from the platform treasury (single positive entry); redeem burns
   (single negative entry).

This module deliberately imports nothing from `utils`/`js` so it can be
unit-tested outside the Workers runtime.
"""

from __future__ import annotations

import uuid
from datetime import datetime, timezone
from decimal import Decimal, InvalidOperation

# ---------------------------------------------------------------- config
COIN_NAME = "Marcbantu Coin"
COIN_SYMBOL = "MBC"
MIN_TRANSFER = 1
MAX_TRANSFER = 50_000
DAILY_SEND_LIMIT = 100_000
MAX_REDEEM = 100_000
WALLET_HISTORY_LIMIT = 20


class CoinError(Exception):
    """A caller-facing failure: message + HTTP status + machine code."""

    def __init__(self, message: str, status: int = 400, code: str = "COIN_ERROR"):
        super().__init__(message)
        self.message = message
        self.status = status
        self.code = code


# ---------------------------------------------------------------- policy
# Codes a signed-in farmer may claim directly from a client. Everything
# else (lesson, course, sale, referral, ...) must be awarded server-side
# from the event that justifies it, never on request. Once MBC is
# withdrawable this whitelist is a money boundary, not a preference.
CLIENT_CLAIMABLE = ("welcome_bonus", "daily_login")


def mock_rail_enabled(env) -> bool:
    """True only when the mock top-up rail is explicitly allowed.

    Coins will become withdrawable, so a mock top-up mints real value.
    It is therefore refused unless the environment asks for it AND is not
    production. Default is off.
    """
    if env is None:
        return False
    flag = str(getattr(env, "COIN_MOCK_RAIL", "") or "").strip().lower()
    environment = str(getattr(env, "ENVIRONMENT", "") or "").strip().lower()
    return flag in ("true", "1", "yes") and environment != "production"



def _now() -> str:
    return datetime.now(timezone.utc).strftime("%Y-%m-%dT%H:%M:%SZ")


def _txn_id() -> str:
    return "mbc_" + uuid.uuid4().hex


def _changes(result) -> int:
    """D1 returns a response object; be tolerant of shapes across bindings."""
    meta = getattr(result, "meta", None)
    if meta is None:
        return 0
    return getattr(meta, "changes", 0) or 0


def _amount(value) -> int:
    """Strictly parse a whole-coin amount.

    `int(2.5)` silently truncates to 2, which is exactly how payment systems
    lose money. Anything that is not a whole number is rejected here instead
    of being quietly rounded.
    """
    if isinstance(value, bool):
        raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")
    if isinstance(value, int):
        return value
    if isinstance(value, float):
        if not value.is_integer():
            raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")
        return int(value)
    if isinstance(value, str):
        text = value.strip().replace(",", "").replace("_", "")
        if not text:
            raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")
        try:
            dec = Decimal(text)
        except InvalidOperation:
            raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")
        if dec != dec.to_integral_value():
            raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")
        return int(dec)
    raise CoinError("Amount must be a whole number of coins", 400, "INVALID_AMOUNT")


# ---------------------------------------------------------------- wallets
async def ensure_wallet(db, farmer_id: int) -> dict:
    """Return the farmer's wallet, creating it on first use."""
    wallet = await db.query_one("SELECT * FROM coin_wallets WHERE farmer_id = ?", [farmer_id])
    if wallet:
        return wallet
    await db.execute(
        "INSERT OR IGNORE INTO coin_wallets (farmer_id, balance, lifetime_earned, lifetime_spent, created_at, updated_at)"
        " VALUES (?, 0, 0, 0, ?, ?)",
        [farmer_id, _now(), _now()],
    )
    wallet = await db.query_one("SELECT * FROM coin_wallets WHERE farmer_id = ?", [farmer_id])
    if not wallet:
        raise CoinError("Could not open a wallet for this farmer", 500, "WALLET_ERROR")
    return wallet


def _require_active(wallet: dict) -> None:
    if wallet.get("status") != "active":
        raise CoinError("This wallet is not active", 403, "WALLET_INACTIVE")


async def wallet_summary(db, farmer_id: int) -> dict:
    wallet = await ensure_wallet(db, farmer_id)
    entries = await db.query(
        "SELECT e.id, e.delta, e.balance_after, e.kind, e.created_at,"
        "       t.note, t.ref_type, t.ref_id, t.from_farmer, t.to_farmer,"
        "       f.full_name AS counterparty"
        "  FROM coin_entries e"
        "  LEFT JOIN coin_transactions t ON t.id = e.transaction_id"
        "  LEFT JOIN farmers f ON f.id = CASE WHEN t.from_farmer = ? THEN t.to_farmer ELSE t.from_farmer END"
        " WHERE e.farmer_id = ?"
        " ORDER BY e.id DESC LIMIT ?",
        [farmer_id, farmer_id, WALLET_HISTORY_LIMIT],
    )
    rewards = await db.query(
        "SELECT code, label, description, amount, daily_limit FROM coin_rewards WHERE active = 1 ORDER BY amount DESC"
    )
    return {
        "farmer_id": farmer_id,
        "balance": wallet["balance"],
        "lifetime_earned": wallet["lifetime_earned"],
        "lifetime_spent": wallet["lifetime_spent"],
        "status": wallet["status"],
        "currency": {"name": COIN_NAME, "symbol": COIN_SYMBOL},
        "recent": entries,
        "rewards": rewards,
    }


async def list_transactions(db, farmer_id: int, page: int = 1, page_size: int = 25) -> dict:
    sql = (
        "SELECT * FROM coin_transactions"
        " WHERE from_farmer = ? OR to_farmer = ?"
        " ORDER BY created_at DESC, rowid DESC"
    )
    return await db.paginate(sql, [farmer_id, farmer_id], page=page, page_size=page_size)


# ---------------------------------------------------------------- transfers
async def _spent_today(db, farmer_id: int) -> int:
    row = await db.query_one(
        "SELECT COALESCE(SUM(amount), 0) AS spent FROM coin_transactions"
        " WHERE from_farmer = ? AND kind = 'transfer' AND status = 'completed'"
        "   AND created_at >= date('now')",
        [farmer_id],
    )
    return int((row or {}).get("spent") or 0)


async def transfer(db, sender_id: int, recipient_id: int, amount, note: str = None,
                   idempotency_key: str = None) -> dict:
    """Move coins between two farmers, atomically and idempotently."""
    amount = _amount(amount)

    if amount < MIN_TRANSFER:
        raise CoinError(f"Minimum transfer is {MIN_TRANSFER} {COIN_SYMBOL}", 400, "INVALID_AMOUNT")
    if amount > MAX_TRANSFER:
        raise CoinError(f"Maximum transfer is {MAX_TRANSFER} {COIN_SYMBOL}", 400, "INVALID_AMOUNT")
    if sender_id == recipient_id:
        raise CoinError("You cannot send coins to yourself", 400, "SELF_TRANSFER")

    if idempotency_key:
        existing = await db.query_one(
            "SELECT * FROM coin_transactions WHERE idempotency_key = ?", [idempotency_key]
        )
        if existing:
            return {**existing, "idempotent_replay": True}

    recipient = await db.query_one(
        "SELECT id, full_name FROM farmers WHERE id = ?", [recipient_id]
    )
    if not recipient:
        raise CoinError("That farmer could not be found", 404, "RECIPIENT_NOT_FOUND")

    sender_wallet = await ensure_wallet(db, sender_id)
    _require_active(sender_wallet)
    await ensure_wallet(db, recipient_id)

    if int(sender_wallet["balance"]) < amount:
        raise CoinError(
            f"Not enough {COIN_SYMBOL}. You have {sender_wallet['balance']}.",
            400,
            "INSUFFICIENT_COINS",
        )

    spent = await _spent_today(db, sender_id)
    if spent + amount > DAILY_SEND_LIMIT:
        raise CoinError(
            f"Daily sending limit of {DAILY_SEND_LIMIT} {COIN_SYMBOL} reached",
            429,
            "DAILY_LIMIT",
        )

    txn_id, now = _txn_id(), _now()
    statements = [
        (
            "INSERT INTO coin_transactions"
            " (id, kind, status, from_farmer, to_farmer, amount, note, idempotency_key, created_by, created_at)"
            " VALUES (?, 'transfer', 'completed', ?, ?, ?, ?, ?, ?, ?)",
            [txn_id, sender_id, recipient_id, amount, note, idempotency_key, sender_id, now],
        ),
        (
            "UPDATE coin_wallets SET balance = balance - ?, lifetime_spent = lifetime_spent + ?,"
            " updated_at = ? WHERE farmer_id = ?",
            [amount, amount, now, sender_id],
        ),
        (
            "UPDATE coin_wallets SET balance = balance + ?, lifetime_earned = lifetime_earned + ?,"
            " updated_at = ? WHERE farmer_id = ?",
            [amount, amount, now, recipient_id],
        ),
        (
            "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
            " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'transfer_out', ?)",
            [txn_id, sender_id, -amount, sender_id, now],
        ),
        (
            "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
            " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'transfer_in', ?)",
            [txn_id, recipient_id, amount, recipient_id, now],
        ),
    ]

    try:
        await db.execute_many(statements)
    except Exception as exc:  # constraint aborts the whole batch
        text = str(exc)
        if "UNIQUE" in text.upper() and idempotency_key:
            existing = await db.query_one(
                "SELECT * FROM coin_transactions WHERE idempotency_key = ?", [idempotency_key]
            )
            if existing:
                return {**existing, "idempotent_replay": True}
        if "CHECK" in text.upper() or "balance >= 0" in text:
            raise CoinError(f"Not enough {COIN_SYMBOL}", 400, "INSUFFICIENT_COINS")
        raise

    wallet = await ensure_wallet(db, sender_id)
    return {
        "id": txn_id,
        "kind": "transfer",
        "status": "completed",
        "amount": amount,
        "from_farmer": sender_id,
        "to_farmer": recipient_id,
        "to_name": recipient.get("full_name"),
        "note": note,
        "created_at": now,
        "balance_after": wallet["balance"],
    }


# ---------------------------------------------------------------- earn
async def earn(db, farmer_id: int, code: str, ref_id: str = None) -> dict:
    """Award a reward from the catalogue, respecting claim uniqueness + limits."""
    reward = await db.query_one(
        "SELECT * FROM coin_rewards WHERE code = ? AND active = 1", [code]
    )
    if not reward:
        raise CoinError(f"Unknown reward '{code}'", 400, "UNKNOWN_REWARD")

    if ref_id is not None:
        already = await db.query_one(
            "SELECT id FROM coin_reward_claims WHERE farmer_id = ? AND reward_code = ? AND ref_id = ?",
            [farmer_id, code, ref_id],
        )
        if already:
            raise CoinError("This reward has already been claimed", 409, "ALREADY_CLAIMED")
    else:
        already = await db.query_one(
            "SELECT id FROM coin_reward_claims WHERE farmer_id = ? AND reward_code = ? AND ref_id IS NULL",
            [farmer_id, code],
        )
        if already and reward.get("daily_limit") in (None, 1):
            raise CoinError("This reward has already been claimed", 409, "ALREADY_CLAIMED")

    daily_limit = reward.get("daily_limit")
    if daily_limit:
        row = await db.query_one(
            "SELECT COUNT(*) AS n FROM coin_reward_claims"
            " WHERE farmer_id = ? AND reward_code = ? AND created_at >= date('now')",
            [farmer_id, code],
        )
        if int((row or {}).get("n") or 0) >= int(daily_limit):
            raise CoinError("Daily limit reached for this reward", 429, "DAILY_LIMIT")

    wallet = await ensure_wallet(db, farmer_id)
    _require_active(wallet)

    amount = int(reward["amount"])
    txn_id, now = _txn_id(), _now()
    statements = [
        (
            "INSERT INTO coin_transactions"
            " (id, kind, status, to_farmer, amount, note, ref_type, ref_id, created_by, created_at)"
            " VALUES (?, 'earn', 'completed', ?, ?, ?, ?, ?, ?, ?)",
            [txn_id, farmer_id, amount, reward["label"], code, ref_id, farmer_id, now],
        ),
        (
            "UPDATE coin_wallets SET balance = balance + ?, lifetime_earned = lifetime_earned + ?,"
            " updated_at = ? WHERE farmer_id = ?",
            [amount, amount, now, farmer_id],
        ),
        (
            "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
            " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'earn', ?)",
            [txn_id, farmer_id, amount, farmer_id, now],
        ),
        (
            "INSERT INTO coin_reward_claims (farmer_id, reward_code, ref_id, amount, transaction_id, created_at)"
            " VALUES (?, ?, ?, ?, ?, ?)",
            [farmer_id, code, ref_id, amount, txn_id, now],
        ),
    ]
    try:
        await db.execute_many(statements)
    except Exception as exc:
        if "UNIQUE" in str(exc).upper():
            raise CoinError("This reward has already been claimed", 409, "ALREADY_CLAIMED")
        raise

    wallet = await ensure_wallet(db, farmer_id)
    return {
        "id": txn_id, "kind": "earn", "code": code, "label": reward["label"],
        "amount": amount, "balance_after": wallet["balance"], "created_at": now,
    }


# ---------------------------------------------------------------- redeem
async def redeem(db, farmer_id: int, amount, note: str = None, ref_type: str = None,
                 ref_id: str = None) -> dict:
    """Spend coins inside the platform (inputs, services, premiums)."""
    amount = _amount(amount)
    if amount < 1:
        raise CoinError("Amount must be at least 1", 400, "INVALID_AMOUNT")
    if amount > MAX_REDEEM:
        raise CoinError(f"Maximum redemption is {MAX_REDEEM} {COIN_SYMBOL}", 400, "INVALID_AMOUNT")

    wallet = await ensure_wallet(db, farmer_id)
    _require_active(wallet)
    if int(wallet["balance"]) < amount:
        raise CoinError(f"Not enough {COIN_SYMBOL}", 400, "INSUFFICIENT_COINS")

    txn_id, now = _txn_id(), _now()
    statements = [
        (
            "INSERT INTO coin_transactions"
            " (id, kind, status, from_farmer, amount, note, ref_type, ref_id, created_by, created_at)"
            " VALUES (?, 'redeem', 'completed', ?, ?, ?, ?, ?, ?, ?)",
            [txn_id, farmer_id, amount, note, ref_type, ref_id, farmer_id, now],
        ),
        (
            "UPDATE coin_wallets SET balance = balance - ?, lifetime_spent = lifetime_spent + ?,"
            " updated_at = ? WHERE farmer_id = ?",
            [amount, amount, now, farmer_id],
        ),
        (
            "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
            " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'redeem', ?)",
            [txn_id, farmer_id, -amount, farmer_id, now],
        ),
    ]
    try:
        await db.execute_many(statements)
    except Exception as exc:
        if "CHECK" in str(exc).upper():
            raise CoinError(f"Not enough {COIN_SYMBOL}", 400, "INSUFFICIENT_COINS")
        raise

    wallet = await ensure_wallet(db, farmer_id)
    return {
        "id": txn_id, "kind": "redeem", "amount": amount,
        "balance_after": wallet["balance"], "note": note, "created_at": now,
    }


# ---------------------------------------------------------------- top-up
async def topup(db, farmer_id: int, amount, provider: str = "mock", reference: str = None) -> dict:
    """Credit coins bought with real money.

    Until a payment rail is connected this runs in `mock` mode: the credit is
    immediate and the provider/reference are recorded on the transaction. When
    M-Pesa (or an aggregator) is wired in, the only change is that `provider`
    is the rail's name and `reference` is its receipt — the ledger stays the
    same, and the UNIQUE reference prevents a replayed webhook double-crediting.
    """
    amount = _amount(amount)
    if amount < 1:
        raise CoinError("Amount must be at least 1", 400, "INVALID_AMOUNT")
    if amount > 1_000_000:
        raise CoinError("Top-up too large", 400, "INVALID_AMOUNT")

    wallet = await ensure_wallet(db, farmer_id)
    _require_active(wallet)

    if reference:
        dup = await db.query_one(
            "SELECT id FROM coin_transactions WHERE kind = 'topup' AND ref_id = ?", [reference]
        )
        if dup:
            raise CoinError("This payment was already credited", 409, "DUPLICATE_REFERENCE")

    txn_id, now = _txn_id(), _now()
    statements = [
        (
            "INSERT INTO coin_transactions"
            " (id, kind, status, to_farmer, amount, note, ref_type, ref_id, created_by, created_at)"
            " VALUES (?, 'topup', 'completed', ?, ?, ?, ?, ?, ?, ?)",
            [txn_id, farmer_id, amount, f"Top-up via {provider}",
             provider, reference, farmer_id, now],
        ),
        (
            "UPDATE coin_wallets SET balance = balance + ?, lifetime_earned = lifetime_earned + ?,"
            " updated_at = ? WHERE farmer_id = ?",
            [amount, amount, now, farmer_id],
        ),
        (
            "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind, created_at)"
            " VALUES (?, ?, ?, (SELECT balance FROM coin_wallets WHERE farmer_id = ?), 'topup', ?)",
            [txn_id, farmer_id, amount, farmer_id, now],
        ),
    ]
    await db.execute_many(statements)

    wallet = await ensure_wallet(db, farmer_id)
    return {
        "id": txn_id, "kind": "topup", "amount": amount, "provider": provider,
        "reference": reference, "balance_after": wallet["balance"], "created_at": now,
    }


# ---------------------------------------------------------------- awards
async def try_award(db, farmer_id: int, code: str, ref_id: str = None):
    """Award a reward from a server-side event; never raise for the caller.

    Used by hooks such as "lesson completed". Returns the award dict, or
    None when the reward was already claimed, the daily cap was hit, or the
    code is unknown. Idempotency comes from coin_reward_claims:
    UNIQUE(farmer_id, reward_code, ref_id) means a replayed event cannot pay
    twice, which matters because these coins are redeemable for cash.
    """
    try:
        return await earn(db, farmer_id, code, ref_id=ref_id)
    except CoinError as exc:
        if exc.code in ("ALREADY_CLAIMED", "DAILY_LIMIT", "UNKNOWN_REWARD", "WALLET_INACTIVE"):
            return None
        raise


# ---------------------------------------------------------------- insights
async def leaderboard(db, limit: int = 10) -> list:
    """Top earners — social proof for the earn side of the economy."""
    limit = max(1, min(int(limit or 10), 50))
    return await db.query(
        "SELECT w.farmer_id, w.lifetime_earned, f.full_name, f.county"
        "  FROM coin_wallets w JOIN farmers f ON f.id = w.farmer_id"
        " WHERE w.lifetime_earned > 0"
        " ORDER BY w.lifetime_earned DESC, w.farmer_id ASC LIMIT ?",
        [limit],
    )


async def stats(db) -> dict:
    row = await db.query_one(
        "SELECT COUNT(*) AS wallets, COALESCE(SUM(balance), 0) AS in_circulation,"
        "       COALESCE(SUM(lifetime_earned), 0) AS earned,"
        "       COALESCE(SUM(lifetime_spent), 0) AS spent"
        "  FROM coin_wallets"
    )
    return {
        "wallets": int((row or {}).get("wallets") or 0),
        "in_circulation": int((row or {}).get("in_circulation") or 0),
        "lifetime_earned": int((row or {}).get("earned") or 0),
        "lifetime_spent": int((row or {}).get("spent") or 0),
        "currency": {"name": COIN_NAME, "symbol": COIN_SYMBOL},
    }
