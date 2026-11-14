-- ============================================================
-- SEED 014 — Maize: expand Course 6 from 10 to 24 lessons
-- ============================================================
-- Why more than 10: a crop course has to cover the whole production and
-- value chain, and the number of lessons depends on the crop, not on a
-- template. Maize gets 24. Beans may need 12, coffee 18, fodder crops 8.
--
-- Lessons 1-10 already exist and keep their order numbers, because lesson
-- content is attached by (course_id, order_num). The new lessons are
-- appended as 11-24 and cover costing, records and the deeper agronomy and
-- post-harvest topics that the first ten only introduce.
--
-- Idempotency: lessons has no UNIQUE(course_id, order_num), so each row is
-- guarded with NOT EXISTS.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/014_lessons_maize_24.sql

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Maize Cost of Production and Budgeting', 'What an acre of maize really costs, and the margin it leaves at three prices.', 11, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 11);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Record Keeping for Maize', 'The handful of records that make the next season budget accurate.', 12, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 12);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Plant Density and Row Configuration', 'Getting the stand right, and why plant population decides yield before fertiliser does.', 13, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 13);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Planting Date and the Rainfall Window', 'Matching maturity to the rains, and what each week of delay costs.', 14, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 14);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Water Management and Drought Mitigation', 'Conserving moisture, choosing maturity, and protecting the critical flowering stage.', 15, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 15);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Intercropping and Rotation with Legumes', 'Using beans and other legumes to cut fertiliser need and break pest cycles.', 16, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 16);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Integrated Soil Fertility: Manure, Lime and Micro-nutrients', 'Beyond NPK: organic matter, soil acidity and the nutrients that quietly limit yield.', 17, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 17);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Safe Herbicide Use and Sprayer Calibration', 'Dose, timing, drift and the calibration mistakes that damage crops and waste money.', 18, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 18);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Integrated Pest Management for Fall Armyworm', 'Scouting, thresholds, biological options and resistance-aware spraying.', 19, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 19);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Aflatoxin: Prevention from Field to Store', 'The invisible quality problem that closes markets and affects health.', 20, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 20);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Threshing, Shelling and Grain Quality', 'Mechanical damage, moisture and cleanliness, and what buyers deduct for.', 21, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 21);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Storage Structures and Hermetic Technology', 'Choosing between bags, silos and hermetic liners for the volumes you actually store.', 22, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 22);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Mechanisation and Machinery Decisions', 'When a plough, sheller or tractor pays, and when hiring is cheaper.', 23, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 23);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Aggregation, Contracts and Market Timing', 'Selling together, contracting forward, and deciding when to hold grain.', 24, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 24);

-- ------------------------------------------------------------
-- Crop metadata + honest counts
-- ------------------------------------------------------------
UPDATE courses
SET crop_slug = 'maize',
    crop_name = 'Maize',
    region_scope = 'East Africa, rain-fed and transitional zones',
    category = 'Crops'
WHERE id = 6;

-- Generic management and finance courses are not crop specific
UPDATE courses SET crop_slug = NULL, crop_name = NULL WHERE id IN (1, 2, 3, 4);

-- Dairy is an enterprise rather than a crop, but the same grouping is useful
UPDATE courses
SET crop_slug = 'dairy',
    crop_name = 'Dairy',
    region_scope = 'East Africa, smallholder zero-grazing and grazing systems'
WHERE id = 5;

UPDATE courses SET lesson_count = (SELECT COUNT(*) FROM lessons WHERE course_id = courses.id);
