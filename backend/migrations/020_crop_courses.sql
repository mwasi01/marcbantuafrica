-- ============================================================
-- Migration 020 — Crop course metadata
-- ============================================================
-- Courses were only tagged with a loose `category` text. Adding crops one
-- by one (maize, beans, coffee, banana, avocado, sorghum, rice, ...) needs
-- a stable identifier so the app and web can group, filter and link crop
-- courses without string matching on titles.
--
--   crop_slug    stable key, e.g. 'maize', 'beans'. NULL for generic
--                management courses that are not crop specific.
--   crop_name    display name, e.g. 'Maize'.
--   region_scope where the recommendations are calibrated, e.g.
--                'East Africa highlands'. Agronomic advice is regional.
--
-- Lesson counts are NOT fixed per crop. Each crop carries the lessons its
-- agronomy requires, and courses.lesson_count is recomputed from the rows.
--
-- The migration runner makes ADD COLUMN idempotent (PRAGMA table_info).

ALTER TABLE courses ADD COLUMN crop_slug TEXT;
ALTER TABLE courses ADD COLUMN crop_name TEXT;
ALTER TABLE courses ADD COLUMN region_scope TEXT;

CREATE INDEX IF NOT EXISTS idx_courses_crop ON courses(crop_slug);
