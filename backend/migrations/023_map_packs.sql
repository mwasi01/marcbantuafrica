-- ============================================================
-- Migration 023 — Offline map packs
-- ============================================================
-- A "pack" is a PMTiles file for one region, stored in R2. The app
-- downloads it once and renders the map with no connection.
--
-- Why PMTiles rather than a tile server: a single file supports HTTP range
-- requests, so a client can read only the tiles it needs from local storage
-- (or straight from R2 when online) without a custom server, a database of
-- tiles, or a CDN purge cycle.
--
-- The row describes the pack; the file itself lives at `file_key` in R2.

CREATE TABLE IF NOT EXISTS map_packs (
    id           INTEGER PRIMARY KEY AUTOINCREMENT,
    region_slug  TEXT NOT NULL,          -- e.g. 'kiambu-ke'
    name         TEXT NOT NULL,          -- e.g. 'Kiambu County'
    country      TEXT,
    min_lat      REAL,
    min_lon      REAL,
    max_lat      REAL,
    max_lon      REAL,
    min_zoom     INTEGER DEFAULT 8,
    max_zoom     INTEGER DEFAULT 14,
    size_bytes   INTEGER,
    file_key     TEXT NOT NULL,          -- R2 object key
    version      TEXT,                   -- e.g. '2026-11'
    active       INTEGER NOT NULL DEFAULT 1,
    created_at   TEXT DEFAULT (datetime('now')),
    updated_at   TEXT DEFAULT (datetime('now'))
);

CREATE UNIQUE INDEX IF NOT EXISTS idx_map_packs_region
    ON map_packs(region_slug, version);

CREATE INDEX IF NOT EXISTS idx_map_packs_active
    ON map_packs(active);

-- Viewport lookup: "which pack covers this farm?"
CREATE INDEX IF NOT EXISTS idx_map_packs_bbox
    ON map_packs(min_lat, max_lat);
