-- ============================================================
-- Migration 018 — Marcbantu Coin (internal credits)
-- ============================================================
-- Design
--   * Units are whole coins (INTEGER). No floats anywhere.
--   * coin_entries is the append-only ledger and the source of truth.
--   * coin_wallets.balance is a cached projection, updated in the same
--     transaction as the entries that justify it.
--   * CHECK (balance >= 0) turns an overdraw into a transaction failure
--     instead of a silently corrupted balance.
--   * idempotency_key UNIQUE makes a retried request harmless.
--
-- Backing model: internal credits / loyalty points. There is no customer
-- cash custody here. A payment rail (M-Pesa, aggregator, bank) can later
-- mint coins through coin_service.topup() without changing this schema.
--
-- Safe to re-run: every statement is IF NOT EXISTS / INSERT OR IGNORE.

CREATE TABLE IF NOT EXISTS coin_wallets (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    farmer_id INTEGER NOT NULL UNIQUE,
    balance INTEGER NOT NULL DEFAULT 0 CHECK (balance >= 0),
    lifetime_earned INTEGER NOT NULL DEFAULT 0,
    lifetime_spent INTEGER NOT NULL DEFAULT 0,
    status TEXT NOT NULL DEFAULT 'active' CHECK (status IN ('active', 'frozen', 'closed')),
    created_at TEXT DEFAULT (datetime('now')),
    updated_at TEXT DEFAULT (datetime('now')),
    FOREIGN KEY (farmer_id) REFERENCES farmers(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_coin_wallets_farmer ON coin_wallets(farmer_id);

CREATE TABLE IF NOT EXISTS coin_transactions (
    id TEXT PRIMARY KEY,
    kind TEXT NOT NULL CHECK (kind IN ('transfer', 'earn', 'redeem', 'topup', 'bonus', 'adjustment')),
    status TEXT NOT NULL DEFAULT 'completed' CHECK (status IN ('pending', 'completed', 'failed', 'reversed')),
    from_farmer INTEGER,
    to_farmer INTEGER,
    amount INTEGER NOT NULL CHECK (amount > 0),
    fee INTEGER NOT NULL DEFAULT 0,
    note TEXT,
    ref_type TEXT,
    ref_id TEXT,
    idempotency_key TEXT UNIQUE,
    created_by INTEGER,
    created_at TEXT DEFAULT (datetime('now')),
    FOREIGN KEY (from_farmer) REFERENCES farmers(id) ON DELETE SET NULL,
    FOREIGN KEY (to_farmer) REFERENCES farmers(id) ON DELETE SET NULL
);

CREATE INDEX IF NOT EXISTS idx_coin_tx_from ON coin_transactions(from_farmer, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_coin_tx_to ON coin_transactions(to_farmer, created_at DESC);

CREATE TABLE IF NOT EXISTS coin_entries (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    transaction_id TEXT NOT NULL,
    farmer_id INTEGER NOT NULL,
    delta INTEGER NOT NULL,
    balance_after INTEGER NOT NULL,
    kind TEXT NOT NULL,
    created_at TEXT DEFAULT (datetime('now')),
    FOREIGN KEY (transaction_id) REFERENCES coin_transactions(id) ON DELETE CASCADE,
    FOREIGN KEY (farmer_id) REFERENCES farmers(id) ON DELETE CASCADE
);

CREATE INDEX IF NOT EXISTS idx_coin_entries_farmer ON coin_entries(farmer_id, id DESC);
CREATE INDEX IF NOT EXISTS idx_coin_entries_tx ON coin_entries(transaction_id);

CREATE TABLE IF NOT EXISTS coin_rewards (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    code TEXT NOT NULL UNIQUE,
    label TEXT NOT NULL,
    description TEXT,
    amount INTEGER NOT NULL CHECK (amount > 0),
    daily_limit INTEGER,
    active INTEGER NOT NULL DEFAULT 1
);

CREATE TABLE IF NOT EXISTS coin_reward_claims (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    farmer_id INTEGER NOT NULL,
    reward_code TEXT NOT NULL,
    ref_id TEXT,
    amount INTEGER NOT NULL,
    transaction_id TEXT,
    created_at TEXT DEFAULT (datetime('now')),
    UNIQUE (farmer_id, reward_code, ref_id)
);

CREATE INDEX IF NOT EXISTS idx_coin_claims_farmer ON coin_reward_claims(farmer_id, created_at DESC);

-- ------------------------------------------------------------
-- Earn catalogue. Tuned for smallholder behaviour: reward the actions
-- that make the platform (and the farmer's records) more valuable.
-- ------------------------------------------------------------
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('welcome_bonus',  'Welcome bonus',        'One-off bonus for joining Marcbantu',            50,  1);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('daily_login',    'Daily check-in',       'Open the app and check in for the day',            2,  1);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('profile_complete','Profile completed',   'Add your county, farm and crops',                 40,  1);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('lesson_complete','Lesson completed',     'Finish a lesson in any course',                   20, 10);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('course_complete','Course completed',     'Finish every lesson in a course',                100,  3);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('record_logged',  'Farm record logged',   'Record planting, spraying, weeding or harvest',    5, 20);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('sale_recorded',  'Sale recorded',        'Log a sale so your prices help other farmers',    10, 20);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('price_reported', 'Market price shared',  'Report what you were paid for your produce',       8, 10);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('scouting_report','Pest scouting report', 'File a scouting report from the field',           15, 10);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('post_created',   'Feed post',            'Share an update with the farming community',       5,  5);
INSERT OR IGNORE INTO coin_rewards (code, label, description, amount, daily_limit) VALUES
    ('referral',       'Farmer referred',      'A farmer you invited joined and verified',        250,  5);
