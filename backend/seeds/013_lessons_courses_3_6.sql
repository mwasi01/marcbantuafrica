-- ============================================================
-- SEED 013 — Lesson rows for courses 3-6 (40 lessons)
-- ============================================================
-- Courses 3 to 6 advertised 10, 6, 14 and 10 lessons but had no lesson rows
-- at all, so their course pages listed nothing and no content could attach.
--
-- These rows are the skeleton: title, a one-line summary for list views,
-- order and estimated minutes. Content (paged lessons + references) is
-- added separately against (course_id, order_num).
--
-- Idempotency: `lessons` has no UNIQUE(course_id, order_num), so
-- INSERT OR IGNORE would duplicate on a second run. Each row is therefore
-- guarded by NOT EXISTS against the same course and order number, which
-- makes this file safe to re-run and safe to run after partial failure.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/013_lessons_courses_3_6.sql

-- ------------------------------------------------------------
-- Course 3 — Decision-Making for Farm Managers (10 lessons)
-- ------------------------------------------------------------
INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Decisions Under Uncertainty', 'Why farm decisions are made without full information, and how to decide well anyway.', 1, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 1);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Framing a Decision: Options, Criteria, Constraints', 'Write the decision as a choice between named options with stated criteria.', 2, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 2);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Marginal Analysis for Managers', 'Deciding on the next acre, cow or bag of fertiliser.', 3, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 3);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Partial Budgets: Is the Change Worth It?', 'Costing a single change against the status quo, before committing to it.', 4, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 4);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Comparing Enterprises on the Binding Constraint', 'Land, cash, labour or water: ranking activities by what actually limits you.', 5, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 5);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Risk, Probability and Expected Value', 'Putting rough numbers on outcomes so options can be compared fairly.', 6, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 6);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Sensitivity and Scenario Planning', 'Testing a decision against pessimistic, expected and optimistic futures.', 7, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 7);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Timing Decisions: When to Plant, Sell and Invest', 'The economics of doing things at the right moment rather than the convenient one.', 8, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 8);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Group Decisions and Family Farm Governance', 'Who decides, how disagreement is settled, and why it matters financially.', 9, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 9);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 3, 'Building a Decision Log and Learning Loop', 'Recording choices and outcomes so each season improves the next.', 10, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 3 AND order_num = 10);

-- ------------------------------------------------------------
-- Course 4 — Record Keeping That Grows Profit (6 lessons)
-- ------------------------------------------------------------
INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'Records That Get Used: Designing for the Decision', 'Start from the decision you need to make, then design the smallest form that serves it.', 1, 18
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 1);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'The Four Registers: Crop, Livestock, Cash, Labour', 'One place, four sections, four minimum fields per entry.', 2, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 2);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'Units, Conversions and Data Quality', 'Bags, kilograms, acres and hectares: keeping numbers comparable across seasons.', 3, 18
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 3);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'From Records to Enterprise Accounts', 'Turning daily entries into gross margins and enterprise results.', 4, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 4);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'Monthly Review: Turning Entries into Actions', 'A fifteen-minute routine that converts a record book into management.', 5, 18
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 5);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 4, 'Records for Credit, Contracts and Compliance', 'Producing the three documents a lender or buyer actually asks for.', 6, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 4 AND order_num = 6);

-- ------------------------------------------------------------
-- Course 5 — Dairy Farming as a Business (14 lessons)
-- ------------------------------------------------------------
INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'The Dairy Enterprise: Costs, Margins and Benchmarks', 'What a profitable smallholder dairy looks like, in numbers.', 1, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 1);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Choosing and Culling Cows', 'Which animals earn their keep, and when to sell.', 2, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 2);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Feeding for Milk: Rations and Cost per Litre', 'Balancing forage and concentrate against the price of milk.', 3, 28
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 3);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Forage and Fodder Planning', 'Growing, conserving and budgeting feed for the dry season.', 4, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 4);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Water, Housing and Comfort', 'The cheap gains that show up directly in litres.', 5, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 5);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Herd Health and Preventive Programs', 'Vaccination, deworming, mastitis control and the cost of neglect.', 6, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 6);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Breeding, AI and Reproduction Management', 'Calving intervals, heat detection and the genetics decision.', 7, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 7);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Calf Rearing and Replacements', 'Raising heifers that calve early and produce for years.', 8, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 8);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Milk Quality and Handling', 'Hygiene, cooling and the premium that quality earns.', 9, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 9);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Milk Marketing and Buyer Relationships', 'Contracts, payment terms and the risk of a single buyer.', 10, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 10);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Daily and Monthly Dairy Records', 'Milk per cow, feed per litre and the numbers that drive decisions.', 11, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 11);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Labour and Routine Management', 'Designing a daily routine that a second person can run.', 12, 18
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 12);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Seasonality, Feed Gaps and Planning', 'Planning the year around the months when feed is short.', 13, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 13);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 5, 'Dairy Business Plan and Growth Decisions', 'Expanding the herd only when the numbers and the feed allow it.', 14, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 5 AND order_num = 14);

-- ------------------------------------------------------------
-- Course 6 — Maize Production Mastery (10 lessons)
-- ------------------------------------------------------------
INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Maize in the Farm System', 'Where maize fits, what it returns, and what it costs the rest of the farm.', 1, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 1);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Variety Selection and Seed Quality', 'Maturity, resistance and germination: choosing seed that fits your rainfall.', 2, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 2);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Land Preparation and Planting Geometry', 'Spacing, depth and plant population, and why the stand decides the season.', 3, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 3);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Soil Fertility and Fertiliser Strategy', 'Placement, timing and rates, with test strips to find what pays on your soil.', 4, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 4);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Weed Management', 'The critical window, and controlling weeds without buying more labour.', 5, 20
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 5);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Pests: Fall Armyworm and Stalk Borers', 'Scouting, thresholds and the practices that actually reduce damage.', 6, 26
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 6);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Diseases and Field Sanitation', 'Recognising common maize diseases and breaking the cycle between seasons.', 7, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 7);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Harvest Timing and Post-Harvest Handling', 'When to harvest, how to handle, and the losses at each step.', 8, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 8);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Storage, Aflatoxin and Loss Control', 'Drying, treating and storing grain so quality is not lost after harvest.', 9, 24
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 9);

INSERT INTO lessons (course_id, title, content, order_num, duration_minutes)
SELECT 6, 'Marketing, Grading and Price Strategy', 'Selling well: grading, timing, buyers and the cost of holding grain.', 10, 22
WHERE NOT EXISTS (SELECT 1 FROM lessons WHERE course_id = 6 AND order_num = 10);

-- ------------------------------------------------------------
-- Keep the advertised lesson counts honest
-- ------------------------------------------------------------
UPDATE courses SET lesson_count = (SELECT COUNT(*) FROM lessons WHERE course_id = courses.id);
