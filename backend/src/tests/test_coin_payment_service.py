"""Tests for provider-backed MBC payment boundaries."""

import hashlib
import hmac
import sqlite3
import time
from decimal import Decimal

import pytest

from services import coin_payment_service as payments


class SQLiteD1:
    def __init__(self):
        self.conn = sqlite3.connect(":memory:")
        self.conn.row_factory = sqlite3.Row
        self.conn.execute("PRAGMA foreign_keys = ON")
        self.conn.execute("CREATE TABLE farmers (id INTEGER PRIMARY KEY)")
        from pathlib import Path

        root = Path(__file__).resolve().parents[2]
        self.conn.executescript((root / "migrations" / "018_coin_wallet.sql").read_text())
        self.conn.executescript((root / "migrations" / "031_coin_provider_payments.sql").read_text())
        self.conn.execute("INSERT INTO farmers (id) VALUES (1)")

    async def query_one(self, sql, params):
        row = self.conn.execute(sql, params).fetchone()
        return dict(row) if row else None

    async def execute_many(self, statements):
        with self.conn:
            for sql, params in statements:
                self.conn.execute(sql, params)


async def cashout_fixture(status):
    db = SQLiteD1()
    transaction_status = "completed" if status == "completed" else "pending"
    entry_kind = "cashout" if status == "completed" else "cashout_pending"
    db.conn.execute(
        "INSERT INTO coin_wallets (farmer_id, balance, lifetime_spent) VALUES (1, 900, 100)"
    )
    db.conn.execute(
        "INSERT INTO coin_transactions (id, kind, status, to_farmer, amount) VALUES"
        " ('cashout-tx', 'redeem', ?, 1, 100)",
        [transaction_status],
    )
    db.conn.execute(
        "INSERT INTO coin_entries (transaction_id, farmer_id, delta, balance_after, kind)"
        " VALUES ('cashout-tx', 1, -100, 900, ?)",
        [entry_kind],
    )
    db.conn.execute(
        "INSERT INTO coin_payment_orders (id, farmer_id, order_type, provider, status, coin_amount,"
        " currency, amount_minor, fx_rate, fx_source, fx_as_of, provider_reference, idempotency_key,"
        " created_at, updated_at, coin_transaction_id)"
        " VALUES ('cashout-order', 1, 'cashout', 'paystack', ?, 100, 'KES', 300, '3', 'test',"
        " '2026-01-01T00:00:00Z', 'cashout-ref', 'cashout-key', '2026-01-01T00:00:00Z',"
        " '2026-01-01T00:00:00Z', 'cashout-tx')",
        [status],
    )
    return db, await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", ["cashout-order"])


def test_tnd_quote_converts_whole_mbc_to_provider_minor_units():
    assert payments.amount_minor(2, Decimal("42.705174")) == 8541


def test_amount_minor_rejects_non_whole_or_non_positive_coin_amount():
    for amount in (True, 0, -1, 1.5):
        with pytest.raises(payments.PaymentError):
            payments.amount_minor(amount, Decimal("1"))


def test_payout_markets_require_provider_supported_country_currency_and_method():
    assert payments.supported_market("intasend", "KE", "KES", "MPESA-B2C")
    assert payments.supported_market("paystack", "GH", "GHS", "mobile_money")
    assert payments.supported_market("paystack", "TN", "TND", "mobile_money") is None
    assert payments.supported_market("intasend", "KE", "USD", "MPESA-B2C") is None


def test_paystack_signature_uses_constant_time_hmac_sha512_digest():
    body = '{"event":"charge.success"}'
    secret = "test-provider-secret"
    signature = hmac.new(secret.encode(), body.encode(), hashlib.sha512).hexdigest()

    assert payments.verify_paystack_signature(body, signature, secret)
    assert not payments.verify_paystack_signature(body, "bad", secret)


@pytest.mark.asyncio
async def test_fx_quote_rejects_stale_tnd_feed():
    class Response:
        status = 200

        async def json(self):
            return {
                "result": "success",
                "base_code": "TND",
                "time_last_update_unix": int(time.time()) - payments.MAX_FX_AGE_SECONDS - 1,
                "rates": {"KES": "42.7"},
            }

    async def fetch(*_args, **_kwargs):
        return Response()

    with pytest.raises(payments.PaymentError) as error:
        await payments.fx_quote(fetch, "KES")
    assert error.value.code == "FX_STALE"


@pytest.mark.asyncio
async def test_failed_cashout_refunds_once_even_if_settlement_retries():
    db, order = await cashout_fixture("processing")

    await payments.settle_cashout(db, order, False)
    await payments.settle_cashout(db, order, False)

    wallet = await db.query_one("SELECT * FROM coin_wallets WHERE farmer_id = ?", [1])
    current = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", ["cashout-order"])
    refunds = await db.query_one(
        "SELECT COUNT(*) AS count FROM coin_transactions WHERE ref_type = 'cashout_refund'",
        [],
    )
    assert current["status"] == "failed"
    assert wallet["balance"] == 1000
    assert wallet["lifetime_spent"] == 0
    assert refunds["count"] == 1


@pytest.mark.asyncio
async def test_reversed_paid_cashout_refunds_once():
    db, order = await cashout_fixture("completed")

    await payments.settle_cashout(db, order, False, reversed_payout=True)
    await payments.settle_cashout(db, order, False, reversed_payout=True)

    wallet = await db.query_one("SELECT * FROM coin_wallets WHERE farmer_id = ?", [1])
    current = await db.query_one("SELECT * FROM coin_payment_orders WHERE id = ?", ["cashout-order"])
    refunds = await db.query_one(
        "SELECT COUNT(*) AS count FROM coin_transactions WHERE ref_type = 'cashout_reversal'",
        [],
    )
    original = await db.query_one("SELECT status FROM coin_transactions WHERE id = ?", ["cashout-tx"])
    assert current["status"] == "reversed"
    assert wallet["balance"] == 1000
    assert wallet["lifetime_spent"] == 0
    assert refunds["count"] == 1
    assert original["status"] == "reversed"
