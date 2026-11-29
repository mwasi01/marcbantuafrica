-- Durable provider orders for MBC purchases and cash-outs.
-- Provider callbacks are the only path that completes a top-up or cash-out.
CREATE TABLE IF NOT EXISTS coin_payment_orders (
    id TEXT PRIMARY KEY,
    farmer_id INTEGER NOT NULL,
    order_type TEXT NOT NULL CHECK (order_type IN ('topup', 'cashout')),
    provider TEXT NOT NULL CHECK (provider IN ('intasend', 'paystack')),
    status TEXT NOT NULL CHECK (status IN ('pending', 'processing', 'awaiting_approval', 'completed', 'failed', 'reversed')),
    coin_amount INTEGER NOT NULL CHECK (coin_amount > 0),
    currency TEXT NOT NULL,
    amount_minor INTEGER NOT NULL CHECK (amount_minor > 0),
    fx_rate TEXT NOT NULL,
    fx_source TEXT NOT NULL,
    fx_as_of TEXT NOT NULL,
    provider_reference TEXT NOT NULL UNIQUE,
    provider_resource_id TEXT,
    checkout_url TEXT,
    payout_method TEXT,
    payout_operator_code TEXT,
    destination_mask TEXT,
    destination_hash TEXT,
    coin_transaction_id TEXT,
    refund_transaction_id TEXT,
    idempotency_key TEXT NOT NULL,
    created_at TEXT NOT NULL,
    updated_at TEXT NOT NULL,
    FOREIGN KEY (farmer_id) REFERENCES farmers(id) ON DELETE CASCADE,
    FOREIGN KEY (coin_transaction_id) REFERENCES coin_transactions(id),
    FOREIGN KEY (refund_transaction_id) REFERENCES coin_transactions(id),
    UNIQUE (farmer_id, order_type, idempotency_key)
);

CREATE INDEX IF NOT EXISTS idx_coin_payment_orders_farmer
    ON coin_payment_orders(farmer_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_coin_payment_orders_status
    ON coin_payment_orders(status, updated_at);

CREATE TABLE IF NOT EXISTS coin_payment_settlements (
    order_id TEXT NOT NULL,
    outcome TEXT NOT NULL CHECK (outcome IN ('topup', 'cashout_paid', 'cashout_refunded', 'cashout_reversed')),
    created_at TEXT NOT NULL,
    FOREIGN KEY (order_id) REFERENCES coin_payment_orders(id) ON DELETE CASCADE,
    PRIMARY KEY (order_id, outcome)
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_coin_topup_provider_reference
    ON coin_transactions(ref_type, ref_id)
    WHERE kind = 'topup' AND ref_id IS NOT NULL;
