-- ============================================================
-- Migration 022 — Plot geometry (mapping foundation)
-- ============================================================
-- D1 is SQLite without SpatiaLite, so there is no ST_Area/ST_Intersects and
-- no spatial index. The pattern we use instead:
--
--   * the boundary is stored once as GeoJSON text (source of truth)
--   * a bounding box is stored in columns so SQL can cheaply reject
--     non-candidates before any exact geometry runs
--   * area / perimeter / centroid are stored denormalised, computed by
--     services/geo_service.py (geodesic, not planar)
--
-- That keeps reads fast without a spatial extension, and the expensive
-- correctness (geodesic area) lives in one tested place.
--
-- ALTER ... ADD COLUMN is made idempotent by the migration runner, which
-- checks PRAGMA table_info first.

ALTER TABLE plots ADD COLUMN geometry_json TEXT;
ALTER TABLE plots ADD COLUMN bbox_min_lat REAL;
ALTER TABLE plots ADD COLUMN bbox_min_lon REAL;
ALTER TABLE plots ADD COLUMN bbox_max_lat REAL;
ALTER TABLE plots ADD COLUMN bbox_max_lon REAL;
ALTER TABLE plots ADD COLUMN area_ha REAL;
ALTER TABLE plots ADD COLUMN perimeter_m REAL;
ALTER TABLE plots ADD COLUMN centroid_lat REAL;
ALTER TABLE plots ADD COLUMN centroid_lon REAL;
ALTER TABLE plots ADD COLUMN geometry_updated_at TEXT;

-- Map views filter by viewport, so the bbox corners carry the index.
CREATE INDEX IF NOT EXISTS idx_plots_bbox ON plots(bbox_min_lat, bbox_max_lat);

-- Lookups of "which plot contains this point" start from the farm.
CREATE INDEX IF NOT EXISTS idx_plots_farm_active ON plots(farm_id, active);
