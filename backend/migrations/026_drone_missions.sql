-- ============================================================
-- Migration 026 — Drone missions and their imagery
-- ============================================================
-- A mission is one flight over one plot. Photos are uploaded into it, then
-- the mission is marked ready, processed (ODM on a compute node), and the
-- derived products - orthomosaic, DSM, point cloud, tiles - are recorded as
-- assets pointing at R2.
--
-- The status column is the contract between the app, the queue and the
-- processing node, so it is deliberately explicit:
--
--   uploading  -> photos arriving
--   ready      -> enough photos, waiting to be queued
--   queued     -> handed to the processing node
--   processing -> ODM running
--   done       -> products available
--   failed     -> see notes
--
-- Nothing here runs photogrammetry. It makes the output usable the moment a
-- node exists.

CREATE TABLE IF NOT EXISTS drone_missions (
    id            INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id      INTEGER NOT NULL,
    farm_id       INTEGER,
    plot_id       INTEGER,
    name          TEXT,
    flown_at      TEXT,
    pilot         TEXT,
    area_ha       REAL,
    photo_count   INTEGER NOT NULL DEFAULT 0,
    status        TEXT NOT NULL DEFAULT 'uploading',
    altitude_m    REAL,           -- flight height, drives the GSD
    gsd_cm        REAL,           -- ground sample distance, cm per pixel
    overlap_pct   REAL,           -- forward/side overlap, the key quality lever
    notes         TEXT,
    created_at    TEXT DEFAULT (datetime('now')),
    updated_at    TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_drone_missions_owner ON drone_missions(owner_id, status);
CREATE INDEX IF NOT EXISTS idx_drone_missions_plot ON drone_missions(plot_id);

CREATE TABLE IF NOT EXISTS drone_assets (
    id         INTEGER PRIMARY KEY AUTOINCREMENT,
    mission_id INTEGER NOT NULL,
    kind       TEXT NOT NULL,      -- photo | orthomosaic | dsm | pointcloud | tiles | report
    file_key   TEXT NOT NULL,      -- R2 key
    file_size  INTEGER,
    mime       TEXT,
    meta_json  TEXT,               -- bounds, resolution, processing log excerpt
    created_at TEXT DEFAULT (datetime('now'))
);

CREATE INDEX IF NOT EXISTS idx_drone_assets_mission ON drone_assets(mission_id, kind);
