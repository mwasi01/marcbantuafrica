-- ============================================================
-- SEED 029 — Course 5 (Dairy): lessons 13-14 (20 pages each)
-- ============================================================
--   13  Seasonality, Feed Gaps and Planning
--   14  Dairy Business Plan and Growth Decisions
--
-- Completes Course 5 and the full 74-lesson curriculum.
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/029_lesson_pages_dairy_13_14.sql

-- ------------------------------------------------------------
-- Dairy lesson 13 — Seasonality, Feed Gaps and Planning
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 1, 'The year is not flat',
 'Milk production, feed supply, feed price and even milk price move through the year. The farm that plans for the average month is surprised twice a year.

 The two predictable gaps are feed in the dry season and cash before the first good month.

 Both can be planned for, and both are expensive when they are not (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 2, 'Mapping your year',
 'Draw twelve columns, one per month, and fill in milk per cow, feed available, feed cost and cash balance.

 The pattern is usually clear: a wet-season peak, a dry-season trough, and a cash low just before the recovery.

 The map is the planning tool; the numbers come from your records.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 3, 'Bridging the feed gap',
 'Options: conserve surplus in the wet season, buy fodder before prices peak, reduce herd numbers, or accept lower yield.

 Conserving is usually cheapest per kilogram of dry matter, buying is fastest, and reducing stock is the decision nobody wants to make.

 Choose the combination before the gap, not during it.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 4, 'Worked example: the dry season yield gap',
 'Two cows give 16 litres each in the wet season for eight months, which is 7,680 litres, and 9 litres in the dry season for four months, which is 2,160. Total 9,840 litres.

 Conserved fodder that lifts dry-season yield to 13 litres adds 960 litres, worth 48,000.

 If conserving that fodder costs 20,000 in labour and inputs, the return is 28,000, and it repeats every year.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 5, 'What commonly goes wrong',
 'Assuming the dry season will be short. Buying fodder at the peak of scarcity when everyone is buying.

 Selling cows in the dry season and buying them back in the wet, which is a reliable way to lose money.

 And planning the cash for the gap without accounting for school fees or other fixed household obligations.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 6, 'What the evidence says',
 'Seasonality studies in smallholder dairy find dry-season feed shortage is the single largest constraint on annual milk output in rain-fed systems.

 Farms that conserve fodder show smaller seasonal swings and higher annual yields than those that buy during scarcity.

 Planning the cash gap has a similar effect on household resilience (ILRI, 2019; IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 7, 'Exercises',
 '1. Map your last twelve months of milk per cow.

 2. Identify your two lowest months.

 3. Note the feed cost in each month.

 4. Estimate the cost of your dry-season gap.

 5. Write the plan for the next one.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 8, 'Case study: the December shortage',
 'A farmer sold two cows in January because feed had become unaffordable after a dry December.

 In April he bought one cow back at a higher price than he had sold her, and lost a lactation in between.

 Conserving fodder in the wet season would have cost less than the round trip.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 9, 'Indicative figures',
 'Wet to dry yield ratio: commonly 1.5 to 2 times.

 Dry season length: 2 to 4 months depending on zone.

 Fodder purchase premium in scarcity: 30 to 50 percent.

 Conserved fodder cost: usually below the scarcity price.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 10, 'Going deeper: the annual dairy calendar',
 'One page: month by month, milk expectation, feed plan, breeding activities, health tasks and cash position.

 Reviewed quarterly, it turns seasonality from a surprise into a schedule.

 This calendar is also the backbone of the business plan in the next lesson.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 11, 'Glossary',
 'Seasonality: the pattern of production and prices across the year.

 Feed gap: the period when on-farm feed is insufficient.

 Conservation: making silage or hay for later use.

 Scarcity price: the elevated price during shortage.

 Annual calendar: a month-by-month plan.

 Resilience: the ability to absorb a seasonal shock.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 12, 'Self-assessment',
 '1. Why plan for seasonality? 2. Name two predictable gaps. 3. Compute annual litres in the example. 4. What does conserved fodder add? 5. When is your feed gap?

 Key: 1. To avoid being surprised twice a year. 2. Feed and cash. 3. 9,840 litres. 4. About 960 litres, worth 48,000. 5. Any months from your own map.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 13, 'Quiz A: recall (5 marks)',
 '1. Define seasonality. 2. What is the feed gap? 3. Name a way to bridge it. 4. What is the scarcity price? 5. True or false: selling cows in the dry season is a good strategy.

 Key: 1. The annual pattern. 2. The period of feed shortage. 3. Conserving fodder, buying early. 4. The inflated price in shortage. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 14, 'Quiz B: application (10 marks)',
 '1. Wet season 7,680 litres, dry season 2,160. Total? (3)

 2. Fodder lifts dry yield by 960 litres at 50. Value? (3)

 3. Fodder costs 20,000. Is it worth it? (4)

 Key: 1. 9,840 litres. 2. 48,000. 3. Yes, 28,000 net, and it repeats every year.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 15, 'Case study: the school fees and the dry season',
 'A farmer planned for a dry-season feed gap but not for school fees, which fell in the same month.

 He sold two heifers to cover both, losing the replacements he had planned for the next year.

 The cash plan now includes household obligations by month.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 16, 'Case study: the fodder budget that levelled the year',
 'A farmer mapped two years of milk and found the dry-season trough cost about 60,000 a year.

 Establishing fodder and making silage reduced the trough by about two thirds, at a cost of 25,000.

 Annual milk rose about 12 percent with the same cows.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 17, 'Worked six-month cash flow',
 'Opening 14,000. M1: in 32,000, closing 46,000. M2: out 28,000, closing 18,000. M3: in 31,000, closing 49,000. M4: out 33,000 fodder purchase, closing 16,000. M5: in 33,000, closing 49,000. M6: out 27,000, closing 22,000.

 Check: 14 + 32 - 28 + 31 - 33 + 33 - 27 = 22.

 The fodder purchase in month four is the seasonal decision; conserving earlier would have moved that outflow to a month when cash was stronger.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 18, 'Regional variation notes',
 'Highlands: two fodder seasons; conserve twice.

 Semi-arid: long dry season; fodder and water dominate the plan.

 Lake basin: heat-driven dips more than feed gaps.

 Peri-urban: bought feed prices fluctuate less; cash planning matters more.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 19, 'Worksheet',
 'Draw your twelve-month map of milk, feed and cash. Identify the two lowest months and write the plan for each.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 20, 'Mastery checklist',
 'I know my seasonal pattern. I conserve fodder before the gap. My cash plan includes household obligations. I review the calendar quarterly.');

-- ------------------------------------------------------------
-- Dairy lesson 14 — Dairy Business Plan and Growth Decisions
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 1, 'A plan is a decision about the next five years',
 'A dairy plan answers: how many cows, on what feed, producing what yield, sold through which buyer, with what cash.

 Two pages is enough for most smallholder herds.

 The plan is not for the lender. It is the document that stops you expanding into a constraint (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 2, 'Growth options in order of priority',
 'First, feed: more and better forage, because it raises yield on every existing cow.

 Second, cows: adding animals once feed supports them.

 Third, genetics: better replacements from the best cows or AI.

 Fourth, market: better buyer terms or quality premiums.

 The cheapest gains almost always come from the first and the fourth.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 3, 'The constraint checklist',
 'Before adding a cow, ask five questions: is there forage for her, is there water, is there housing, is there labour, and is there a buyer for the extra milk?

 Any no means the growth will come at the expense of existing cows.

 Growth is a sequence, not a purchase.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 4, 'Worked example: two cows to four',
 'Each cow contributes about 62,500 a year at 16 litres with good forage, so two more add 125,000.

 Investment: two heifers at 60,000 each is 120,000, plus 40,000 to establish additional fodder, so 160,000.

 Payback is about fifteen months, provided the forage is in place before the cows arrive.

 If the cows arrive first, yields across all four fall and the plan fails.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 5, 'What commonly goes wrong',
 'Buying cows before feed. Expanding without checking water or labour. Borrowing for cows and not for fodder.

 Writing a plan for the lender that is never reviewed. And expanding during a price fall because animals are cheap.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 6, 'What the evidence says',
 'Dairy development studies consistently show that herd expansion without a matching feed base reduces yield per cow and can reduce total margin.

 Farms that invest in forage and genetics first show higher and more stable yields per cow.

 Business planning guidance for smallholders emphasises review against actual results rather than document length (ILRI, 2019; FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 7, 'Exercises',
 '1. Write your current herd, feed area and yield.

 2. State a five-year target in numbers.

 3. Run the constraint checklist for the next cow.

 4. Cost the feed and cow investment.

 5. Set four review dates.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 8, 'Case study: the four cows that produced for two',
 'A farmer bought two extra cows without expanding fodder, expecting to double income.

 With feed spread over four cows, average yield fell from 15 to 9 litres and total revenue barely moved, while labour and veterinary costs rose.

 Selling the two new cows restored the original margin at lower cost.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 9, 'Indicative figures',
 'Margin per cow per year at good management: 50,000 to 70,000.

 Heifer cost: 50,000 to 80,000.

 Fodder establishment per cow: about 20,000.

 Payback on a well-sequenced expansion: 12 to 18 months.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 10, 'Going deeper: the review that keeps a plan honest',
 'Review at planting, mid-season, harvest and year end. Each time, one line on what changed and why.

 After three years the file holds both intentions and outcomes, which is the most useful document a small farm can have.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 11, 'Glossary',
 'Growth sequence: the order in which constraints are removed.

 Constraint checklist: the questions asked before expansion.

 Payback: time for returns to equal the investment.

 Herd target: the planned number of milking cows.

 Plan review: the scheduled comparison of plan and actual.

 Forage base: the feed capacity supporting the herd.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 12, 'Self-assessment',
 '1. What is the first growth priority? 2. Name three checklist questions. 3. Compute the added margin from two cows. 4. Compute the investment. 5. What is your five-year target?

 Key: 1. Feed. 2. Forage, water, housing, labour, buyer. 3. About 125,000 a year. 4. About 160,000. 5. Any target in numbers.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 13, 'Quiz A: recall (5 marks)',
 '1. Define the forage base. 2. What is a growth sequence? 3. Why review a plan? 4. What is payback? 5. True or false: buying cows is the first step in expansion.

 Key: 1. The feed capacity supporting the herd. 2. The order of removing constraints. 3. To compare intention with outcome. 4. Time to recover an investment. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 14, 'Quiz B: application (10 marks)',
 '1. Two extra cows add 125,000 a year. Investment is 160,000. Compute payback. (4)

 2. What must be in place before they arrive? (3)

 3. What happens if it is not? (3)

 Key: 1. About fifteen months. 2. Forage, water, housing, labour and a buyer. 3. Yields fall across the herd and the plan fails.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 15, 'Case study: the plan written for the bank',
 'A farmer produced a long plan to support a loan application, using optimistic yields.

 The loan was approved, the yields did not appear, and the herd was sold within two years.

 A shorter plan with realistic figures would have reduced the loan and kept the farm.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 16, 'Case study: the farmer who fed first',
 'A farmer expanded fodder from half a hectare to one hectare before buying a third cow.

 Yield per cow rose from 13 to 16 litres, so the third cow added a full margin rather than diluting the herd.

 Three years later the same approach took him to five cows without a dip in yield.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 17, 'Worked six-month cash flow',
 'Opening 25,000. M1: in 33,000, closing 58,000. M2: out 29,000, closing 29,000. M3: in 34,000, closing 63,000. M4: out 60,000 heifer, closing 3,000. M5: in 35,000, closing 38,000. M6: out 28,000, closing 10,000.

 Check: 25 + 33 - 29 + 34 - 60 + 35 - 28 = 10.

 Expansion strains cash even when it is sound, which is why the cash plan and the growth plan must be written together.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 18, 'Regional variation notes',
 'Highlands: fodder expansion is feasible and high-return.

 Semi-arid: water and fodder limit growth; expand slowly.

 Lake basin: heat management may be a larger constraint than feed.

 Peri-urban: land is the limit; consider buying forage and increasing yield per cow.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 19, 'Worksheet',
 'Write your two-page dairy plan: current position, five-year target, feed plan, cow plan, cash plan, risks and review dates.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 20, 'Mastery checklist',
 'My plan fits on two pages. Feed comes before cows. I have run the constraint checklist. I have four review dates. I can explain the plan without reading it.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 13), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 14), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
