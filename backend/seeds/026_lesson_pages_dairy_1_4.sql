-- ============================================================
-- SEED 026 — Course 5 (Dairy): lessons 1-4 (20 pages each)
-- ============================================================
--   1  The Dairy Enterprise: Costs, Margins and Benchmarks
--   2  Choosing and Culling Cows
--   3  Feeding for Milk: Rations and Cost per Litre
--   4  Forage and Fodder Planning
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/026_lesson_pages_dairy_1_4.sql

-- ------------------------------------------------------------
-- Dairy lesson 1 — The Dairy Enterprise
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 1, 'Dairy is a margin business, not a litre business',
 'Milk revenue per cow is only half the story. Feed, health, labour and transport decide whether the litres leave a margin.

 A herd producing 12 litres a cow can be losing money while one producing 16 is profitable, because cost per litre moves faster than yield.

 The unit that matters is margin per cow per year (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 2, 'Where the money goes',
 'Feed is the largest cost, commonly 50 to 60 percent of milk revenue. Labour and family time follow, then animal health and breeding, then transport and cooling.

 Depreciation on the shed, chiller and equipment is real and usually omitted.

 Feed dominates so completely that a ten percent improvement in feed efficiency is worth more than any other single change.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 3, 'The three benchmarks',
 'Litres per cow per day: the production measure, commonly 8 to 20 in smallholder systems.

 Cost per litre: the efficiency measure, including feed, health, labour and transport.

 Margin per cow per year: the profitability measure, and the only one that decides whether to keep a cow.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 4, 'Worked example: a two-cow unit',
 'Two cows at 12 litres a day for 300 days is 7,200 litres, worth 360,000 at KES 50.

 Costs: feed 190,000, health and breeding 30,000, labour 60,000, transport 20,000, depreciation 25,000, total 325,000.

 Net margin is 35,000 for two cows, about 17,500 each, which is thin. Raising yield to 16 litres gives 9,600 litres, worth 480,000, with feed up 30,000, so net rises to about 125,000 from the same two cows.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 5, 'What commonly goes wrong',
 'Counting milk revenue and ignoring the cost of the forage the cows eat, especially when it is grown on the farm.

 Ignoring family labour, which flatters the enterprise. And judging a cow by her best week rather than her annual record.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 6, 'What the evidence says',
 'Dairy economics studies in East Africa find feed cost and feed quality are the dominant determinants of profitability in smallholder systems, with herd fertility a close second.

 Herds with better forage and consistent feeding reach higher yields at lower cost per litre than herds fed more concentrate with poor forage.

 Benchmarks are useful only when measured on your own herd (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 7, 'Exercises',
 '1. Record milk per cow per day for one week.

 2. Total the monthly feed cost.

 3. Compute cost per litre.

 4. Estimate depreciation on your shed and equipment.

 5. Compute margin per cow.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 8, 'Case study: the herd that grew and lost money',
 'A farmer expanded from two cows to six over three years without increasing forage area.

 Yields fell from 14 to 9 litres as feed was spread thinner, while labour and transport rose.

 Milk revenue doubled; margin fell. The constraint had been forage, not cow numbers.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 9, 'Indicative figures',
 'Milk per cow per day: 8 to 20 litres.

 Feed as a share of milk revenue: 50 to 60 percent.

 Cost per litre, smallholder: 20 to 35 shillings.

 Margin per cow per year: minus 10,000 to 60,000.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 10, 'Going deeper: what separates the profitable herds',
 'Profitable herds in the region share three features: adequate forage of decent quality, a consistent daily routine, and records good enough to cull the worst cows.

 None of these requires a new breed or a large loan.

 They are management differences, which is why the rest of this course is about them.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 11, 'Glossary',
 'Cost per litre: total dairy cost divided by litres produced.

 Margin per cow: revenue minus costs for one animal.

 Feed efficiency: litres produced per kilogram of feed dry matter.

 Depreciation: the annual cost of an asset spread over its life.

 Benchmark: a reference figure for comparison.

 Herd fertility: the ability of cows to conceive and calve on time.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 12, 'Self-assessment',
 '1. What share of revenue is feed typically? 2. Compute revenue for 7,200 litres at 50. 3. Why is margin per cow the key measure? 4. What constrained the expanding herd? 5. What is your cost per litre?

 Key: 1. 50 to 60 percent. 2. 360,000. 3. It decides whether the animal earns. 4. Forage. 5. Any figure from your own records.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Name the three benchmarks. 2. What is feed efficiency? 3. Why is family labour a cost? 4. What is depreciation? 5. True or false: more cows always mean more profit.

 Key: 1. Litres per cow, cost per litre, margin per cow. 2. Litres per kilogram of feed. 3. It has an opportunity cost. 4. The annual cost of an asset. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. Two cows, 12 litres for 300 days at 50. Compute revenue. (3)

 2. Costs total 325,000. Compute net margin per cow. (4)

 3. Yield rises to 16 litres with feed up 30,000. Estimate the new margin. (3)

 Key: 1. 360,000. 2. 17,500 per cow. 3. About 62,500 per cow, or 125,000 for the unit.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 15, 'Case study: the cows that were milked but not counted',
 'A farmer kept no records and judged the herd by the milk cheques.

 When records were finally kept, one of three cows was producing 6 litres a day and consuming the same feed as the others.

 She had been carried for two seasons, costing roughly the price of a replacement heifer.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 16, 'Case study: the forage first approach',
 'A farmer doubled forage area before buying a third cow.

 The two existing cows rose from 11 to 15 litres, and the third cow started at 16 rather than 10.

 Expanding forage first turned the same investment into a larger and cheaper increase in milk.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: in 30,000 milk, closing 42,000. M2: out 26,000 feed, closing 16,000. M3: in 31,000, closing 47,000. M4: out 28,000, closing 19,000. M5: in 32,000, closing 51,000. M6: out 27,000, closing 24,000.

 Check: 12 + 30 - 26 + 31 - 28 + 32 - 27 = 24.

 Dairy is unusual in having monthly income, which is why it can support regular obligations better than a single-harvest crop.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands: good forage potential and cool climate; concentrate is expensive, so forage quality matters.

 Semi-arid: fodder and water are the constraints; yields lower but cost per litre can still be competitive.

 Lake basin: high heat stress in some months; shade and water critical.

 Peri-urban: high land cost but strong milk prices; intensification pays.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 19, 'Worksheet',
 'For one week record milk per cow, feed cost and any health cost. Compute litres per cow, cost per litre and an estimated monthly margin.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 20, 'Mastery checklist',
 'I know my litres per cow per day. I know my cost per litre. I can compute margin per cow. I know which cost dominates my herd.');

-- ------------------------------------------------------------
-- Dairy lesson 2 — Choosing and Culling Cows
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 1, 'A cow is a machine with a feed bill',
 'Every cow consumes roughly the same maintenance feed whether she gives 8 litres or 18.

 That is why the low producers drag the herd average down disproportionately: they eat the same and return less.

 Culling is the highest-return decision in most smallholder herds, and the least used (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 2, 'What to judge a cow on',
 'Annual milk, not one good week. Calving interval, which sets how many litres she gives per year of life. Feed cost, since a high producer that wastes feed is less profitable. Health history, especially mastitis. And temperament, because a difficult cow costs labour.

 Three numbers are enough: litres per day, days in milk, and calving interval.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 3, 'The culling rule',
 'Cull when the margin falls below the cost of the replacement, allowing for the sale value of the cow.

 A practical rule used by many herds: a cow producing under 8 litres a day for two consecutive months, or with a calving interval beyond 15 months, goes on the list.

 The list is reviewed, not acted on in anger.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 4, 'Worked example: keep or replace',
 'Cow B produces 7 litres a day. At 50 that is 350 a day; feed and other costs are about 250, leaving 100 a day, or 3,000 a month.

 A replacement heifer costs 60,000 and would produce 16 litres, giving about 550 a day after costs, or 16,500 a month. Selling cow B returns about 40,000, so the net investment is 20,000.

 The extra 13,500 a month repays that in under two months. The economics are rarely close.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 5, 'What commonly goes wrong',
 'Culling on one bad day, such as after a heat or a feed change. Keeping a favourite cow beyond her economic life.

 Ignoring fertility, so a cow that gives 14 litres but calves every 20 months is counted as good.

 And keeping a heifer from the worst cow, which repeats the problem.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 6, 'What the evidence says',
 'Dairy herd studies consistently find that calving interval and age at first calving have as much effect on herd profitability as daily yield, because they determine how many lactating days a cow delivers per year.

 Culling decisions based on records rather than impressions raise herd averages faster than almost any other management change.

 Keeping replacements from the best cows compounds the gain across generations (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 7, 'Exercises',
 '1. Record litres per day for each cow for two weeks.

 2. Note each cow calving date and interval.

 3. Compute an approximate margin per cow.

 4. Rank the cows.

 5. Write your culling rule and the current list.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 8, 'Case study: the favourite cow',
 'A farmer kept a 9-year-old cow producing 6 litres because she was the first cow he had bought.

 She consumed about 250 a day and returned 300, a margin of 50, against a herd average margin of 400.

 Two years of keeping her cost roughly the price of a replacement heifer.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 9, 'Indicative figures',
 'Culling threshold used in many herds: under 8 litres a day for two months.

 Target calving interval: 12 to 13 months; beyond 15 is a problem.

 Replacement heifer cost: 50,000 to 80,000.

 Cull cow value: 30,000 to 50,000.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 10, 'Going deeper: the replacement pipeline',
 'A herd needs one replacement per cow per four to five lactations, which is roughly one heifer per four cows per year.

 Without a pipeline, culling is limited by what you can buy, and prices rise exactly when everyone else is culling.

 Planning replacements two years ahead is part of the culling decision, not a separate topic.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 11, 'Glossary',
 'Culling: removing a cow from the herd.

 Replacement heifer: a young female raised or bought to replace a cow.

 Calving interval: time between successive calvings.

 Lactation: the milk-producing period after calving.

 Cull cow: the animal sold for meat.

 Replacement rate: the share of the herd replaced each year.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 12, 'Self-assessment',
 '1. Why do low producers cost more than they appear to? 2. What three numbers matter? 3. State a practical culling rule. 4. Compute the payback in the example. 5. What is your worst cow?

 Key: 1. They eat the same maintenance feed. 2. Litres per day, days in milk, calving interval. 3. Under 8 litres for two months, or interval beyond 15 months. 4. Under two months. 5. Any cow you can identify with a reason.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. Define calving interval. 2. What is a replacement heifer? 3. Why is fertility as important as yield? 4. What is the culling list? 5. True or false: culling should be decided in the moment.

 Key: 1. Time between calvings. 2. A young female for replacement. 3. It sets litres per year of life. 4. Cows under review for removal. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. Cow gives 7 litres at 50, costs 250 a day. Compute monthly margin. (3)

 2. A heifer costs 60,000, the cull returns 40,000, and she adds 13,500 a month. Compute payback. (4)

 3. Would you cull? (3)

 Key: 1. About 3,000 a month. 2. Under two months. 3. Yes, the payback is far shorter than the cow remaining life.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 15, 'Case study: the cow that never calved again',
 'A cow failed to conceive for two years. The farmer kept her because she gave milk on the previous lactation.

 She was dry for 18 months while consuming feed, and no milk was produced.

 A calving interval beyond 15 months should have put her on the culling list a year earlier.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 16, 'Case study: the herd that culled on records',
 'A farmer recorded daily milk and calving dates for six months, then culled the two lowest producers.

 Herd average rose from 10 to 13 litres with the same feed and the same number of cows.

 The improvement came from removing cows, not from adding anything.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening 14,000. M1: in 32,000, closing 46,000. M2: out 30,000 heifer, closing 16,000. M3: in 33,000, closing 49,000. M4: out 29,000, closing 20,000. M5: in 34,000, closing 54,000. M6: out 31,000, closing 23,000.

 Check: 14 + 32 - 30 + 33 - 29 + 34 - 31 = 23.

 A replacement purchase is a large single outflow that earns back over the following months, which is why the cash plan and the culling plan belong together.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands: replacement heifers available locally; prices moderate.

 Semi-arid: replacements scarce and expensive; plan two years ahead.

 Lake basin: heat affects fertility, so calving intervals run longer.

 Peri-urban: cull prices strong, which makes culling cheaper.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 19, 'Worksheet',
 'Rank your cows by litres per day and calving interval. Write your culling rule and name the cows on the list, with a review date.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 20, 'Mastery checklist',
 'I rank cows on records, not impressions. I know my culling rule. I have a replacement plan. I have culled at least one cow on evidence.');

-- ------------------------------------------------------------
-- Dairy lesson 3 — Feeding for Milk
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 1, 'Milk is made from feed, mostly forage',
 'A cow producing 15 litres needs roughly 16 to 18 kilograms of dry matter a day, most of it forage.

 Concentrate tops up energy and protein when forage cannot supply enough. It is a supplement, not a base.

 Herds fail economically when concentrate replaces poor forage instead of complementing good forage (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 2, 'The ration in three parts',
 'Forage: the base, providing fibre and much of the energy. Roughly 60 to 70 percent of dry matter.

 Concentrate: energy and protein supplement, 2 to 5 kilograms depending on yield and forage quality.

 Water: 60 to 100 litres a day for a milking cow. A cow without water will not produce, whatever she is fed.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 3, 'Cost per litre of the ration',
 'Divide the daily ration cost by the litres produced. That is the feed cost per litre, and it is the number to compare with the milk price and with other farms.

 Ration cost per litre commonly sits between 12 and 25 shillings in smallholder systems.

 Improvements in forage quality reduce this figure more than shopping for cheaper concentrate.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 4, 'Worked example: costing a daily ration',
 'A cow gives 15 litres. The ration is 40 kg of fresh napier at 3 per kg, which is 120; 4 kg of concentrate at 55, which is 220; and 20 kg of crop residue at 1, which is 20. Total 360 a day.

 Feed cost per litre is 360 divided by 15, which is 24.

 At a milk price of 50, the margin over feed is 26 per litre, before health, labour and transport.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 5, 'What commonly goes wrong',
 'Feeding concentrate to compensate for poor forage, which raises cost faster than yield. Cutting water.

 Changing rations abruptly. And feeding by volume rather than by weight, so the ration is unknown.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 6, 'What the evidence says',
 'Feeding trials consistently show that forage quality and consistency drive milk response more than concentrate quantity beyond a modest level.

 The milk response to additional concentrate diminishes, so the marginal kilogram must be judged against its cost.

 Water intake is strongly associated with milk yield and is the cheapest intervention available (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 7, 'Exercises',
 '1. Weigh one day ration for one cow.

 2. Compute its cost.

 3. Divide by litres produced.

 4. Compare with the milk price.

 5. Identify one change that would lower cost per litre.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 8, 'Case study: the concentrate that hid poor forage',
 'A farmer increased concentrate from 2 to 6 kilograms because milk was falling, and milk rose only 1.5 litres.

 Feed cost per litre rose from 18 to 27 and the margin collapsed. The underlying problem was that napier was harvested too late and was stemmy.

 Cutting napier younger and feeding 3 kilograms of concentrate restored yield at a lower cost per litre.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 9, 'Indicative figures',
 'Dry matter intake: 3 to 4 percent of body weight, so 16 to 18 kg for a 450 kg cow.

 Forage share of dry matter: 60 to 70 percent.

 Concentrate: 1 kg per 2 to 2.5 litres above 8 litres base yield.

 Feed cost per litre: 12 to 25 shillings.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 10, 'Going deeper: the marginal kilogram again',
 'The first kilogram of concentrate usually returns more milk than the fourth.

 Compute the added litres from one more kilogram and compare with its cost. When the added litres multiplied by the milk price fall below the feed cost, stop.

 This is the same marginal rule from the decision course, applied daily in the milking shed.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 11, 'Glossary',
 'Dry matter: feed weight excluding water.

 Forage: grass, fodder and crop residues.

 Concentrate: energy and protein feed supplement.

 Ration: the daily feed given to one animal.

 Feed cost per litre: ration cost divided by milk produced.

 Palatability: how willingly an animal eats a feed.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 12, 'Self-assessment',
 '1. What is the forage share of dry matter? 2. Compute feed cost per litre from 360 a day and 15 litres. 3. Why is water critical? 4. What happened in the concentrate case? 5. What is your feed cost per litre?

 Key: 1. 60 to 70 percent. 2. 24. 3. Intake drives yield. 4. Cost per litre rose while yield barely moved. 5. Any figure from your own weighing.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define dry matter. 2. What is concentrate for? 3. How much water does a milking cow need? 4. What is feed cost per litre? 5. True or false: more concentrate always pays.

 Key: 1. Feed weight excluding water. 2. Supplementing forage. 3. 60 to 100 litres. 4. Ration cost over litres. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. Ration costs 360 a day for 15 litres. Compute cost per litre. (3)

 2. Milk is 50 a litre. What margin over feed? (3)

 3. One extra kg of concentrate costs 55 and adds 1 litre. Should you feed it? (4)

 Key: 1. 24. 2. 26 per litre. 3. No, 50 of milk against 55 of feed, before other effects.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 15, 'Case study: the abrupt ration change',
 'A farmer switched concentrate brands overnight because of a price offer.

 The herd dropped 2 litres a day for a week and two cows went off feed. The saved cost was far smaller than the lost milk.

 Rations should change gradually over five to seven days.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 16, 'Case study: the water trough that doubled yield',
 'A farmer added a second water trough so cows did not have to walk 200 metres to drink.

 Measured over two months, average yield rose from 11 to 13 litres with no change in feed.

 The cheapest input on the farm had been the limiting one.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: in 28,000, closing 38,000. M2: out 24,000 feed, closing 14,000. M3: in 29,000, closing 43,000. M4: out 25,000, closing 18,000. M5: in 30,000, closing 48,000. M6: out 24,000, closing 24,000.

 Check: 10 + 28 - 24 + 29 - 25 + 30 - 24 = 24.

 Feed is a monthly, predictable outflow, which makes dairy cash flow easier to manage than a crop, provided the margin per litre is positive.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: napier and fodder crops grow well; chop younger for quality.

 Semi-arid: conserved fodder and crop residues dominate; concentrate is a larger share.

 Lake basin: heat reduces intake; feed in the cooler hours.

 Peri-urban: purchased forage is common; compare cost per kilogram of dry matter carefully.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 19, 'Worksheet',
 'Weigh and cost one day ration, compute cost per litre, and write one change that would lower it without reducing yield.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 20, 'Mastery checklist',
 'I know my ration by weight. I know my feed cost per litre. Forage quality comes before concentrate. I feed water without limit and change rations gradually.');

-- ------------------------------------------------------------
-- Dairy lesson 4 — Forage and Fodder Planning
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 1, 'The feed budget comes before the herd',
 'A cow eats roughly 40 kilograms of fresh forage a day, or about 15 tonnes a year.

 For two cows that is 30 tonnes, which requires a defined area of fodder and a plan for the dry season.

 Herd size should follow the feed budget, not the other way round (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 2, 'Forage options',
 'Napier grass: high yielding, responds to manure and water, best cut at about one metre.

 Maize silage: high energy, good for dry-season gaps, requires chopping and a pit or bunker.

 Legumes such as desmodium or lucerne: protein, and they fix nitrogen.

 Crop residues: useful bulk, low quality, best improved with urea treatment or supplementation.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 3, 'Conservation basics',
 'Silage: chop at the right moisture, compact well, exclude air, seal. Poor compaction is the most common failure.

 Hay: dry quickly to under 15 percent moisture and store off the ground.

 Both convert surplus in the wet season into feed in the dry season, which is the whole point.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 4, 'Worked example: a forage budget for two cows',
 'Two cows at 40 kg a day is 80 kg fresh, or about 29 tonnes a year.

 Napier at about 40 tonnes per hectare per year means roughly 0.75 hectares of well-managed napier.

 For a three-month dry season, conserving 15 kg per cow per day means 2 cows times 90 days times 15 kg, which is 2,700 kg of silage or hay to store.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 5, 'What commonly goes wrong',
 'Buying cows before establishing fodder. Cutting napier too late, which lowers quality sharply.

 Making silage without compaction, producing mouldy feed. And storing hay on the ground, where it spoils.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 6, 'What the evidence says',
 'Forage research in East Africa shows napier and fodder grasses respond strongly to manure and moisture, and that harvest timing changes quality more than variety choice.

 Silage and hay conservation reduce dry-season yield losses substantially where made correctly.

 Herd size exceeding fodder capacity is a common cause of low yields and high cost per litre (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 7, 'Exercises',
 '1. Compute your herd daily forage requirement.

 2. Measure your fodder area.

 3. Estimate your annual forage production.

 4. Plan dry-season conservation.

 5. Compare with your herd size.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 8, 'Case study: the dry season that halved milk',
 'A farmer with three cows had no conserved fodder. In a three-month dry season, milk fell from 14 to 7 litres.

 Buying fodder in the dry season cost about 40 percent more than making silage would have.

 The following year, silage made from one acre of maize covered the gap and held yields at 11 litres.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 9, 'Indicative figures',
 'Fresh forage: 35 to 45 kg per cow per day.

 Annual forage: 12 to 16 tonnes fresh per cow.

 Napier yield: 25 to 50 tonnes per hectare per year depending on management.

 Silage need for a 90-day dry season: about 1,350 kg per cow.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 10, 'Going deeper: matching herd to fodder',
 'If your fodder area supports two cows, the third cow will be fed by reducing the ration of all three, which lowers yield across the herd.

 In that situation a third cow usually reduces margin rather than raising it.

 The feed budget is therefore the first constraint to check before any expansion decision.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 11, 'Glossary',
 'Forage: feed from grasses, legumes and crop residues.

 Silage: fermented conserved forage.

 Hay: dried conserved forage.

 Dry matter: feed weight excluding water.

 Fodder budget: the plan matching feed supply to herd demand.

 Compaction: pressing air out of silage.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 12, 'Self-assessment',
 '1. How much fresh forage does a cow eat a day? 2. Compute annual forage for two cows. 3. What makes silage fail? 4. What did the dry season cost? 5. How much fodder do you have per cow?

 Key: 1. 35 to 45 kg. 2. About 29 tonnes. 3. Poor compaction and air. 4. Milk halved and fodder cost more. 5. Any figure from your own area.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. Define forage. 2. What is silage? 3. Why conserve fodder? 4. What is a fodder budget? 5. True or false: herd size should be decided before the feed plan.

 Key: 1. Feed from grasses and residues. 2. Fermented conserved forage. 3. To cover the dry season. 4. Matching feed supply to herd demand. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Two cows at 40 kg a day. Compute annual fresh forage. (3)

 2. Napier yields 40 tonnes per hectare. How much area is needed? (3)

 3. Silage for 90 days at 15 kg per cow per day for two cows? (4)

 Key: 1. About 29 tonnes. 2. About 0.75 hectares. 3. 2,700 kg.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 15, 'Case study: the silage pit that was not compacted',
 'A farmer made silage from two acres of maize but filled the pit in a day and covered it without compaction.

 The silage heated, moulded and was largely refused by the cows. The season feed was lost and fodder had to be bought.

 Compaction and sealing take a few hours and determine whether the whole investment works.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 16, 'Case study: the fodder plot that paid for itself',
 'A farmer established a quarter hectare of napier with manure and cut it on a six-week rotation.

 The two cows moved from 10 to 14 litres and the family stopped buying fodder for four months of the year.

 The investment was labour and manure, repaid within one season.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 13,000. M1: in 31,000, closing 44,000. M2: out 27,000, closing 17,000. M3: in 32,000, closing 49,000. M4: out 30,000 fodder establishment, closing 19,000. M5: in 33,000, closing 52,000. M6: out 26,000, closing 26,000.

 Check: 13 + 31 - 27 + 32 - 30 + 33 - 26 = 26.

 Fodder establishment is a lumpy outflow that reduces feed cost for years, which is why it belongs in an investment decision rather than the monthly budget.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: napier and silage work well; two fodder cuts per year possible.

 Semi-arid: drought-tolerant fodder and residues; conserve aggressively in good seasons.

 Lake basin: heavy rain can spoil hay; silage is safer.

 Peri-urban: land is expensive, so buy forage and compare cost per kilogram of dry matter.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 19, 'Worksheet',
 'Compute your herd forage requirement and compare it with your fodder area. Plan the dry-season gap and how you will fill it.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 20, 'Mastery checklist',
 'I know my forage requirement and my fodder area. I conserve fodder before the dry season. My herd size matches my feed supply. I make silage with proper compaction.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 1), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 2), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 3), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 4), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
