-- ============================================================
-- Migration 025 — Machinery and equipment
-- ============================================================
-- A farmer's tractors, ploughs, sprayers, pumps and trailers; the sessions
-- they work; their service history; and hire bookings between farmers.
--
-- Two ideas drive the schema:
--   * engine hours are the true wear clock, not calendar time, so service
--     intervals hang off `current_hours`
--   * a work session carries a GPS track, so hectares worked can be computed
--     from distance x implement width instead of being guessed

CREATE TABLE IF NOT EXISTS machinery (
    id                   INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id             INTEGER NOT NULL,
    farm_id              INTEGER,
    name                 TEXT NOT NULL,
    kind                 TEXT,              -- tractor | plough | sprayer | harvester | pump | trailer
    make                 TEXT,
    model                TEXT,
    year                 INTEGER,
    power_hp             REAL,
    implement_width_m    REAL,              -- working width, for area from a track
    registration_no      TEXT,
    hourly_rate          REAL,              -- local currency per engine hour
    hire_rate_per_ha     REAL,
    fuel_litres_per_hour REAL,
    current_hours        REAL NOT NULL DEFAULT 0,
    service_interval_h   REAL NOT NULL DEFAULT 250,
    status               TEXT NOT NULL DEFAULT 'available',  -- available|in_use|maintenance|retired
    for_hire             INTEGER NOT NULL DEFAULT 0,
    location_lat         REAL,
    location_lon         REAL,
    notes                TEXT,
    active               INTEGER NOT NULL DEFAULT 1,
    created_at           TEXT DEFAULT (datetime('now')),
    updated_at           TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_machinery_owner ON machinery(owner_id, active);
CREATE INDEX IF NOT EXISTS idx_machinery_hire ON machinery(for_hire, status);

-- One work session. The track is stored simplified; the derived numbers are
-- stored so reports do not have to recompute them.
CREATE TABLE IF NOT EXISTS machinery_usage (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    machinery_id  INTEGER NOT NULL,
    operator_id   INTEGER,
    plot_id       INTEGER,
    work_type     TEXT,             -- ploughing | harrowing | planting | spraying | transport | pumping
    started_at    TEXT,
    ended_at      TEXT,
    engine_hours  REAL,
    fuel_litres   REAL,
    distance_m    REAL,
    area_ha       REAL,
    track_json    TEXT,
    notes         TEXT,
    created_at    TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_usage_machine ON machinery_usage(machinery_id, started_at);

CREATE TABLE IF NOT EXISTS machinery_services (
    id               INTEGER PRIMARY KEY AUTOINCREMENT,
    machinery_id     INTEGER NOT NULL,
    service_type     TEXT,          -- oil | filter | tyres | repair | inspection
    done_at          TEXT,
    hours_at_service REAL,
    next_due_hours   REAL,
    cost             REAL,
    notes            TEXT,
    created_at       TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_service_machine ON machinery_services(machinery_id, done_at);

-- Hire between farmers: request → accepted/declined → completed.
CREATE TABLE IF NOT EXISTS machinery_bookings (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    machinery_id  INTEGER NOT NULL,
    requester_id  INTEGER NOT NULL,
    plot_id       INTEGER,
    work_type     TEXT,
    scheduled_for TEXT,
    status        TEXT NOT NULL DEFAULT 'requested',
    hectares      REAL,
    quoted_cost   REAL,
    message       TEXT,
    created_at    TEXT DEFAULT (datetime('now')),
    updated_at    TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_bookings_machine ON machinery_bookings(machinery_id, status);
CREATE INDEX IF NOT EXISTS idx_bookings_requester ON machinery_bookings(requester_id, status);
