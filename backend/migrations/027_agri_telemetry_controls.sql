-- Read-only telemetry and simulation-only control audit records.
ALTER TABLE drone_missions ADD COLUMN platform TEXT NOT NULL DEFAULT 'manual';

CREATE TABLE IF NOT EXISTS drone_telemetry (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mission_id INTEGER NOT NULL,
    owner_id INTEGER NOT NULL,
    source TEXT NOT NULL,
    recorded_at TEXT NOT NULL,
    latitude REAL,
    longitude REAL,
    altitude_m REAL,
    speed_mps REAL,
    battery_pct REAL,
    flight_state TEXT,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_drone_telemetry_mission
    ON drone_telemetry(mission_id, recorded_at DESC);

CREATE TABLE IF NOT EXISTS drone_control_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    mission_id INTEGER NOT NULL,
    owner_id INTEGER NOT NULL,
    mode TEXT NOT NULL CHECK (mode = 'simulation'),
    command TEXT NOT NULL,
    confirmation TEXT NOT NULL,
    result TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_drone_controls_mission
    ON drone_control_events(mission_id, created_at DESC);

CREATE TABLE IF NOT EXISTS tractor_control_events (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    machinery_id INTEGER NOT NULL,
    owner_id INTEGER NOT NULL,
    mode TEXT NOT NULL CHECK (mode = 'simulation'),
    command TEXT NOT NULL,
    confirmation TEXT NOT NULL,
    result TEXT NOT NULL,
    created_at TEXT NOT NULL DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_tractor_controls_machine
    ON tractor_control_events(machinery_id, created_at DESC);
