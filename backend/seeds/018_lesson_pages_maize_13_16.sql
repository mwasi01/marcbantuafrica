-- ============================================================
-- SEED 018 — Maize content: lessons 13-16 (20 pages each)
-- ============================================================
--   13  Plant Density and Row Configuration
--   14  Planting Date and the Rainfall Window
--   15  Water Management and Drought Mitigation
--   16  Intercropping and Rotation with Legumes
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/018_lesson_pages_maize_13_16.sql

-- ------------------------------------------------------------
-- Maize lesson 13 — Plant Density and Row Configuration
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 1, 'Why population beats most inputs',
 'Yield per hectare is plants per hectare multiplied by yield per plant. Population is the number you control most precisely on planting day.

 Every plant lost is a share of the harvest that no later input can recover, because fertiliser applied to a gap feeds weeds.

 This is why the seed drill calibration and the spacing decision matter more than the fertiliser brand (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 2, 'The compensation effect',
 'At low populations each plant grows larger and yields more grain, partly compensating for the gaps. At high populations each plant yields less but there are more of them.

 The two effects cancel somewhere near the optimum. Below it, yield is limited by plant count. Above it, competition for water and light starts to reduce total yield and increase lodging risk.

 The optimum therefore depends on rainfall and fertility, not on a universal number.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 3, 'Row configuration options',
 'Conventional: 75 cm rows with 25 to 30 cm in-row spacing, giving 44,000 to 53,000 plants per hectare.

 Wide rows: 90 cm with 20 to 25 cm in-row, allowing mechanical weeding, at similar populations.

 Twin rows: paired narrow rows on a wider bed, which can improve light capture and ease of spraying in some systems.

 The configuration should serve your weeding method without sacrificing population.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 4, 'Worked example: three populations',
 'At 90 by 45 cm the population is about 24,700 plants per hectare. At 100 g per plant that is 2,470 kg.

 At 75 by 30 cm it is about 44,400 plants. At 110 g per plant that is 4,884 kg.

 At 75 by 20 cm it is about 66,700 plants. At 70 g per plant that is 4,669 kg, and water stress risk is higher.

 The middle option wins here because per-plant yield falls faster than plant numbers rise beyond it (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 5, 'What commonly goes wrong',
 'Widening spacing to save seed, which costs far more in yield than it saves in seed.

 Broadcasting rather than row planting, so population is unknown and unmeasurable.

 Failing to calibrate a hired planter. And planting at the right density but with poor seed, so half the positions stay empty.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 6, 'What the evidence says',
 'Density trials across maize environments show a broad optimum where yield changes little across a range, then falls sharply above it.

 The optimum shifts higher with better rainfall, fertility and management, and lower in dry, low-input systems, which is why blanket recommendations underperform.

 Measuring your own population after emergence is the cheapest way to know which side of the optimum you are on (KALRO, 2020; CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 7, 'Exercises',
 '1. Measure row and in-row spacing in your field.

 2. Compute the target population.

 3. Count actual plants in three 10 m rows.

 4. Compare actual with target.

 5. Write the correction for next season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 8, 'Case study: the wide rows that looked tidy',
 'A farmer planted at 90 by 60 cm to make weeding easier. The field looked orderly and weeding took less time.

 Population was about 18,500 plants per hectare. Yield was 2,100 kg against 3,300 in a neighbouring field at 75 by 30.

 The labour saving was about two days. The yield loss was over 50,000 in value.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 9, 'Indicative figures',
 '75 by 30 cm: about 44,400 plants per hectare. 75 by 25 cm: about 53,300.

 90 by 20 cm: about 55,500. 90 by 45 cm: about 24,700.

 Common target range: 44,000 to 55,000 plants per hectare for medium varieties.

 Dry environments: target the lower end; high-fertility high-rainfall systems: the upper end.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 10, 'Going deeper: population and drought',
 'High populations demand more water. In a dry season a field at 66,000 plants can yield less than one at 44,000, because each plant runs short at flowering.

 This is why density is a risk decision as well as a yield decision.

 In variable rainfall areas, the safer strategy is a moderate population with a well-adapted variety, rather than maximum population with maximum inputs.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 11, 'Glossary',
 'Population: plants per unit area after emergence.

 In-row spacing: distance between plants within a row.

 Row spacing: distance between rows.

 Compensation: the tendency of surviving plants to yield more when neighbours are missing.

 Lodging: falling over of stems.

 Calibration: setting a planter to place seed at the intended rate and spacing.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 12, 'Self-assessment',
 '1. Compute population for 75 by 30 cm. 2. Why does per-plant yield fall at high density? 3. When should you choose a lower population? 4. What is compensation? 5. What is your measured population?

 Key: 1. About 44,400. 2. Competition for water, light and nutrients. 3. In dry or low-input systems. 4. Surviving plants yielding more when neighbours are missing. 5. Any figure from your own counts.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 13, 'Quiz A: recall (5 marks)',
 '1. Define plant population. 2. State the yield equation. 3. Name two row configurations. 4. What does lodging risk rise with? 5. True or false: wider rows always save money.

 Key: 1. Plants per unit area. 2. Plants per hectare times yield per plant. 3. 75 cm conventional, 90 cm wide, twin rows. 4. High population and high nitrogen. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 14, 'Quiz B: application (10 marks)',
 '1. Compare 24,700 plants at 100 g with 44,400 at 110 g. (5)

 2. A farmer plants at 90 by 45 cm to ease weeding. Give the trade-off in numbers. (5)

 Key: 1. 2,470 kg against 4,884 kg, so the lower population loses about half the crop. 2. Two days of weeding saved against roughly 1,200 kg of grain lost, worth over 50,000.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 15, 'Case study: the planter that was never checked',
 'A farmer hired a planter for two acres. The seed plate was set for a smaller seed size and dropped two seeds in some positions and none in others.

 Emergence counted about 21,000 plants per hectare. The farmer blamed the seed, then the fertiliser.

 A five-minute calibration before planting would have prevented the season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 16, 'Case study: matching density to the season',
 'A farmer in a variable-rainfall area reduced population from 53,000 to 44,000 and kept fertiliser the same.

 Yields in good seasons were slightly lower, but in the two dry seasons the field outperformed neighbours at high density.

 Across four seasons the moderate population had the higher average and the smaller worst case.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: out 8,000 land prep, closing 1,000. M2: out 9,500 seed and fertiliser, closing -8,500. M3: out 4,000 weeding, closing -12,500. M4: in 42,000, closing 29,500. M5: in 9,000, closing 38,500. M6: out 3,000, closing 35,500.

 Check: 9 - 8 - 9.5 - 4 + 42 + 9 - 3 = 35.5.

 Seed is about a fifth of the outflow in month 2 and determines the population that all the other money works on.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 18, 'Regional variation notes',
 'Highlands: moderate to high population, good rainfall supports it.

 Semi-arid: lower population, spread risk across planting dates.

 Lake basin: moderate population with strong weed control.

 Coastal: moderate population, heat limits grain fill at very high density.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 19, 'Worksheet',
 'Write your row and in-row spacing, target population and actual measured population. Compute the yield difference implied by the gap and decide the correction for next season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 20, 'Mastery checklist',
 'I know my actual population from counts. I calibrate any hired planter. I understand the compensation effect. I choose density for my rainfall, not for convenience.');

-- ------------------------------------------------------------
-- Maize lesson 14 — Planting Date and the Rainfall Window
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 1, 'The most valuable date on the farm',
 'In rain-fed maize, the planting date decides how much of the season the crop gets, and whether grain fill happens before the rains end.

 Every week of delay costs a measurable share of yield, and the loss accelerates toward the end of the window.

 Unlike fertiliser, planting date costs nothing to change. It only requires decisions to be made earlier (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 2, 'Defining the window',
 'The window opens with reliable onset: enough rain to wet the seedbed and support emergence, not a single shower.

 It closes when the remaining season is too short for the chosen maturity to reach grain fill before the rains end.

 The window is therefore specific to variety maturity, not a fixed calendar interval.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 3, 'Matching maturity to the window',
 'A medium variety needing 110 days planted with 90 days of reliable rain left will suffer at grain fill.

 Either plant earlier, or choose a shorter maturity, or accept the risk.

 The best combination is the longest maturity that reliably finishes inside the window, because longer maturities generally yield more when they finish.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 4, 'Worked example: four planting weeks',
 'Yield index by planting week: week one 100, week two 94, week three 84, week four 70.

 With a base yield of 2,700 kg, that is 2,700, 2,538, 2,268 and 1,890 kg.

 At KES 45 the revenue falls from 121,500 to 114,210, 102,060 and 85,050.

 Planting in week four instead of week one costs 36,450, more than the entire fertiliser bill (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 5, 'What commonly goes wrong',
 'Waiting for a convincing rain and losing a week. Planting into dry soil without a plan for failure.

 Letting land preparation scheduling slip, which turns a date decision into a date accident.

 And choosing a long maturity because it yielded well in a good year, then planting late in a normal one.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 6, 'What the evidence says',
 'Planting date trials across East African maize systems consistently show yield declining with delay, with the rate of decline depending on variety maturity and rainfall distribution.

 Climate projections indicate more variable onset and more frequent within-season dry spells, raising the value of early planting and shorter maturities.

 Early planting also reduces exposure of grain fill to end-of-season drought (KALRO, 2020; IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 7, 'Exercises',
 '1. Write your reliable onset date and your season length in days.

 2. Compute the latest planting date for each maturity you use.

 3. Record last season planting date and the date you intended.

 4. Estimate the yield index you achieved.

 5. Write the three decisions needed to hit week one.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 8, 'Case study: the rain that came twice',
 'A farmer planted after the first heavy shower in March. Three weeks of dry weather followed, and the seed died in the ground.

 He replanted in mid-April, near the end of the window, and harvested 1,800 kg.

 Waiting one more week for reliable onset would have cost a week of season but saved the replanting cost and three weeks of lost growing time.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 9, 'Indicative figures',
 'Yield index by planting week: 100, 94, 84, 70, and lower beyond.

 Reliable onset: commonly mid-March in the long rains highlands, earlier in the lake basin.

 Season length: 90 to 140 days depending on zone and variety.

 Replanting cost: seed plus labour, typically 4,000 to 6,000 per acre.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 10, 'Going deeper: the planting decision tree',
 'If reliable onset has occurred and the forecast is for continued rain, plant your main maturity and book labour.

 If onset is late but rain is now reliable, switch to a shorter maturity rather than planting the long one late.

 If the rains fail after planting and the crop is lost, replant only if the remaining season fits a short maturity; otherwise switch to a different enterprise for that season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 11, 'Glossary',
 'Onset: the start of reliable rains.

 Window: the period in which planting can still reach maturity.

 Maturity: days from planting to harvest readiness.

 Replanting: sowing again after crop failure.

 Grain fill: the stage when grain weight accumulates.

 Escape strategy: finishing the crop before the season ends.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 12, 'Self-assessment',
 '1. What defines the planting window? 2. What does each week of delay cost? 3. Why match maturity to the window? 4. What is the replanting decision rule? 5. When is your latest planting date?

 Key: 1. Reliable onset to the last date a variety can finish. 2. A rising share of yield, around 6 to 16 percent per week. 3. A crop that cannot finish loses at grain fill. 4. Replant only if a short maturity fits the remaining season. 5. Any date computed from your own zone.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 13, 'Quiz A: recall (5 marks)',
 '1. Define onset. 2. What is grain fill? 3. Name two causes of late planting. 4. Why does maturity matter to the window? 5. True or false: a single heavy shower means onset.

 Key: 1. Start of reliable rains. 2. Grain weight accumulation. 3. Land preparation delay, waiting for convincing rain. 4. Longer crops need more days to finish. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 14, 'Quiz B: application (10 marks)',
 '1. Base yield 2,700 kg at index 100. Compute yield and revenue at index 84 and at 70, price 45. (6)

 2. Rains are late but reliable, with 95 days left. Which maturity do you plant? (4)

 Key: 1. 2,268 kg is 102,060 and 1,890 kg is 85,050. 2. An early variety that finishes inside 95 days.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 15, 'Case study: the tractor queue',
 'A farmer booked land preparation for the first week of the rains but was fourth in the queue. Planting happened in week four.

 Yield was 1,900 kg against 2,700 the previous season with identical inputs. The loss was over 36,000.

 The tractor service was the constraint, and the booking was the decision.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 16, 'Case study: splitting by maturity',
 'A farmer with four acres planted two acres at onset with a medium variety and two acres a week later with an early variety.

 The first block carried the yield; the second provided insurance against a dry spell at flowering and finished earlier, easing harvest labour.

 Total harvest was close to the best-case single planting, with a smaller downside.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: out 9,000 land prep, closing 2,000. M2: out 10,000 seed and fertiliser, closing -8,000. M3: out 5,000 weeding, closing -13,000. M4: in 0, closing -13,000. M5: in 46,000, closing 33,000. M6: in 7,000, closing 40,000.

 Check: 11 - 9 - 10 - 5 + 0 + 46 + 7 = 40.

 Early planting shifts income earlier in the table, which reduces both the depth and the length of the cash gap.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 18, 'Regional variation notes',
 'Highlands: long rains window is narrow; delays cost heavily.

 Semi-arid: two windows, long and short rains; each has its own maturity choice.

 Lake basin: earlier onset; planting can start sooner than in the highlands.

 Coastal: short window, early maturities essential.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 19, 'Worksheet',
 'Write your onset date, season length, and the latest planting date for each variety you use. List the three bookings needed to plant in week one and who is responsible for each.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 20, 'Mastery checklist',
 'I know my window and my latest planting date per variety. I book land preparation in advance. I have a replanting rule. I never plant a long maturity into a short season.');

-- ------------------------------------------------------------
-- Maize lesson 15 — Water Management and Drought Mitigation
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 1, 'Water is the first limit',
 'In rain-fed maize, moisture determines whether any other input pays. Fertiliser applied to a moisture-stressed crop returns little.

 Water management in smallholder maize is mostly about keeping rain where it falls and using the season efficiently, not about irrigation.

 Three tools exist: conserve moisture, choose a crop that fits the moisture, and protect the critical stages (IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 2, 'The critical stages',
 'Flowering and early grain fill are the stages where moisture stress costs the most grain.

 A short dry spell at flowering can reduce yield more than a longer dry spell early in the season, when the crop can recover.

 Planning around this means matching planting date and maturity so that flowering does not coincide with the expected dry period.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 3, 'Conserving moisture',
 'Practices that work: retaining residue as mulch, ripping rather than deep ploughing, tied ridges or basins that trap rain, and keeping the field weed-free so weeds do not consume stored water.

 Each has a labour or equipment cost, and each pays most in dry seasons.

 The best choice depends on soil, slope and the labour available at the right moment.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 4, 'Worked example: tied ridges in a dry year',
 'Tied ridges cost about 3,000 per acre in labour. In a dry season they raise yield from 2,700 to 3,100 kg, which is 400 kg, worth 18,000 at KES 45.

 Net gain is 15,000 per acre. In a wet season the effect may be close to zero, but the cost is also low.

 Across two dry seasons out of five, the practice is clearly worth doing, which is why it is a risk investment rather than a yield input (IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 5, 'What commonly goes wrong',
 'Applying fertiliser into dry soil and losing it. Planting a long maturity that flowers in the driest week.

 Removing all residue for fodder or fuel, leaving soil exposed. And ploughing downslope, which loses both soil and water.

 The most common mistake is planning as if the average season will occur.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 6, 'What the evidence says',
 'Conservation agriculture and water harvesting research in East Africa shows moisture benefits from residue retention, ripping and tied ridges, with the largest gains in dry seasons and on degraded soils.

 Results vary with residue availability and weed management, which are the practical constraints in mixed farming systems.

 Drought-tolerant varieties reduce risk but do not replace moisture conservation (IPCC, 2022; CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 7, 'Exercises',
 '1. Record rainfall dates and amounts for one season.

 2. Note when your crop flowered relative to dry spells.

 3. Identify one moisture practice you could adopt.

 4. Estimate its cost and its likely benefit in a dry year.

 5. Decide and write the date.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 8, 'Case study: the mulch that saved a season',
 'A farmer retained maize residue as mulch on half an acre and removed it for fodder on the other half.

 A three-week dry spell at flowering hit both. The mulched half yielded 2,400 kg; the bare half 1,700 kg.

 The residue had value as fodder, but its value as moisture was higher that season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 9, 'Indicative figures',
 'Tied ridges: 2,000 to 4,000 per acre in labour.

 Mulch: free if residue is retained, with a fodder opportunity cost.

 Ripping: 2,500 to 4,000 per acre.

 Yield benefit in a dry season: 10 to 20 percent; in a wet season, close to zero.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 10, 'Going deeper: the drought decision tree',
 'If the season starts late, choose a shorter maturity rather than a longer one.

 If a dry spell hits before flowering, the crop can usually recover; protect it from weeds so it does not compete for the remaining water.

 If a dry spell hits at flowering, little can be done in that season; this is where the reserve and the diversification from earlier lessons earn their place.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 11, 'Glossary',
 'Moisture conservation: keeping rain in the soil profile.

 Mulch: residue cover that reduces evaporation.

 Tied ridges: ridges with cross-ties that trap water.

 Ripping: loosening soil along planting lines without inverting it.

 Drought tolerance: a variety ability to yield under moisture stress.

 Critical stage: the growth stage most sensitive to stress.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 12, 'Self-assessment',
 '1. Which stages are most sensitive to drought? 2. What does mulch do? 3. Compute the net gain from tied ridges in the example. 4. Why is this a risk investment? 5. Which practice will you try?

 Key: 1. Flowering and early grain fill. 2. Reduces evaporation and keeps soil cooler. 3. 15,000 per acre in a dry year. 4. It pays in dry seasons and is neutral in wet ones. 5. Any practice with a cost estimate.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 13, 'Quiz A: recall (5 marks)',
 '1. Name three moisture conservation practices. 2. Define mulch. 3. When is drought most damaging? 4. What does ripping do? 5. True or false: drought-tolerant varieties remove the need for moisture conservation.

 Key: 1. Mulch, tied ridges, ripping. 2. Residue cover on the soil. 3. Flowering and grain fill. 4. Loosens soil without inverting it. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 14, 'Quiz B: application (10 marks)',
 '1. Tied ridges cost 3,000 and add 400 kg at 45 in a dry year. Compute net gain. (4)

 2. The next season is wet and the gain is zero. Was the decision wrong? (6)

 Key: 1. 18,000 less 3,000 is 15,000. 2. No: it is an insurance cost that pays in dry years, and the decision should be judged across seasons.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 15, 'Case study: the ploughing that lost the rain',
 'A farmer ploughed downslope after harvest, leaving the field bare. The first heavy rain carried soil and water off the field.

 The following season the topsoil was thinner, moisture storage lower and yield fell by about 600 kg despite similar inputs.

 The loss happened in one afternoon, months before the crop was planted.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 16, 'Case study: the basins that held water',
 'A group in Kitui dug planting basins with manure and planted early with a short-maturity variety.

 In a season with erratic rainfall, group fields yielded about 40 percent more than conventionally prepared neighbouring fields.

 The labour was front-loaded, which is why the practice suits farmers who can organise labour before the rains.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 17, 'Worked six-month cash flow',
 'Opening 6,000. M1: out 7,000 land prep, closing -1,000. M2: out 8,000 inputs, closing -9,000. M3: out 3,000 tied ridges, closing -12,000. M4: in 44,000, closing 32,000. M5: in 8,000, closing 40,000. M6: out 2,000, closing 38,000.

 Check: 6 - 7 - 8 - 3 + 44 + 8 - 2 = 38.

 Moisture practices add to the outflow before the rains, which is when cash is tightest. That is their practical disadvantage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 18, 'Regional variation notes',
 'Highlands: drainage matters as much as conservation in wet years.

 Semi-arid: water harvesting and tied ridges are the core practice.

 Lake basin: short dry spells; residue retention is cheap insurance.

 Coastal: high evaporation; mulch and early planting reduce risk.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 19, 'Worksheet',
 'List your three wettest and driest weeks from last season. Note when the crop flowered. Choose one moisture practice, price it, and write when you will do the work.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 20, 'Mastery checklist',
 'I know my critical moisture stages. I conserve moisture with at least one practice. I plan maturity around expected dry spells. I judge moisture practices across seasons, not one year.');

-- ------------------------------------------------------------
-- Maize lesson 16 — Intercropping and Rotation with Legumes
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 1, 'Why legumes earn their place',
 'Legumes fix nitrogen, break pest and disease cycles, and provide a second income in the same season.

 Their value is partly in the maize that follows them, not only in their own yield, which is why judging them by their own margin alone undervalues them.

 The trick is to measure the whole rotation rather than one season (Snapp et al., 2010).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 2, 'Intercropping patterns',
 'Within-row alternation: maize and beans in the same row, simple but competitive.

 Alternate rows or strips: easier to manage and to harvest separately.

 Relay cropping: planting the legume into the standing maize late in the season, which spreads labour and improves legume establishment.

 The choice depends on labour timing, weeding method and how the two crops compete for light.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 3, 'Rotation sequencing',
 'A simple sequence is maize then beans, then maize again, with residue retained and manure where available.

 Two seasons of a legume in a depleted field can rebuild enough soil fertility to change fertiliser response.

 Rotation planning happens a season ahead, so it belongs in the same decision as land allocation.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 4, 'Worked example: land equivalent ratio',
 'Sole maize yields 2,700 kg. In the intercrop, maize yields 2,200 kg and beans yield 350 kg. Sole beans on the same area yield 450 kg.

 Maize achieves 2,200 divided by 2,700, which is 0.81. Beans achieve 350 divided by 450, which is 0.78.

 Land equivalent ratio is 0.81 plus 0.78, which is 1.59. The intercrop produces 59 percent more than the same land in sole crops, which is why it usually wins (Snapp et al., 2010).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 5, 'What commonly goes wrong',
 'Too high a maize population in the intercrop, which shades the legume and produces almost no beans.

 Treating the intercrop as one enterprise and never measuring the components. Harvesting beans late and losing them to shattering.

 And assuming any legume fixes enough nitrogen to replace fertiliser immediately.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 6, 'What the evidence says',
 'Intercropping and rotation research in the region consistently reports land equivalent ratios above one for maize-legume systems, indicating a genuine productivity advantage over sole cropping.

 Nitrogen contributions from legumes are real but variable, and largest when the legume biomass is incorporated rather than removed.

 The advantage is strongest in systems with low external inputs and degraded soils (Snapp et al., 2010; Pretty et al., 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 7, 'Exercises',
 '1. Compute your own land equivalent ratio if you intercrop.

 2. Record separate yields for each crop.

 3. Compare fertiliser rate on maize after a legume versus after maize.

 4. Plan a rotation for the next two seasons.

 5. Decide residue use: fodder or mulch.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 8, 'Case study: the intercrop that was never measured',
 'A farmer intercropped for three seasons and concluded beans were not worth it because bean yields were low.

 Measured separately, the bean component contributed about 38,000 per acre in two of three seasons, and maize after beans needed a third less fertiliser.

 The intercrop had been profitable; it had simply never been recorded that way.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 9, 'Indicative figures',
 'Land equivalent ratio for maize-bean intercrops: commonly 1.2 to 1.6.

 Maize yield reduction in intercrop: 15 to 25 percent.

 Bean contribution: 250 to 450 kg per acre in a good season.

 Nitrogen benefit to the following maize: equivalent to roughly half to one bag per acre in many trials.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 10, 'Going deeper: reading the land equivalent ratio',
 'A ratio above one means the intercrop uses land more efficiently than sole cropping. A ratio below one means you would do better growing them separately.

 Always use sole crop yields from the same season and the same field conditions, or the comparison is meaningless.

 The ratio is a simple tool that settles an argument that is usually conducted with impressions.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 11, 'Glossary',
 'Intercrop: two or more crops grown together in the same field.

 Relay cropping: planting a second crop into a standing first crop.

 Land equivalent ratio: the sum of intercrop yields each divided by their sole crop yields.

 Nitrogen fixation: conversion of atmospheric nitrogen into plant-available forms by legumes.

 Rotation: growing crops in sequence.

 Residue incorporation: mixing crop remains into the soil.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 12, 'Self-assessment',
 '1. What is a land equivalent ratio? 2. Compute it for 0.8 and 0.7. 3. What does a ratio above one mean? 4. Why reduce maize population in an intercrop? 5. What is your rotation plan?

 Key: 1. The sum of intercrop yields each divided by sole yields. 2. 1.5. 3. The intercrop uses land more efficiently. 4. To reduce shading of the legume. 5. Any two-season plan.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 13, 'Quiz A: recall (5 marks)',
 '1. Name two benefits of legumes in rotation. 2. What is relay cropping? 3. Define nitrogen fixation. 4. What does a ratio below one mean? 5. True or false: bean yield alone measures an intercrop value.

 Key: 1. Nitrogen and pest/disease break. 2. Planting into a standing crop. 3. Legumes converting atmospheric nitrogen. 4. Sole cropping would use land better. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 14, 'Quiz B: application (10 marks)',
 '1. Maize 2,200 against sole 2,700; beans 350 against sole 450. Compute the ratio. (5)

 2. A farmer says beans failed because yields were low. What two questions? (5)

 Key: 1. 0.81 plus 0.78 is 1.59. 2. What did the beans earn, and what did the following maize save in fertiliser?');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 15, 'Case study: the intercrop with too much maize',
 'A farmer kept the sole-crop maize population in an intercrop and added beans between the rows.

 The beans were shaded, yielded almost nothing, and the maize yielded slightly less than sole cropping. The ratio was below one.

 Reducing the maize population by about a fifth was the change that made the system work.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 16, 'Case study: the rotation that rebuilt a field',
 'A depleted field was put through maize, beans, maize with manure, beans for two years.

 Maize yields rose from 1,400 to 2,600 kg over three seasons, and the fertiliser response improved visibly in the third year.

 The recovery was slow and cumulative, which is why single-season trials underestimate rotations.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 8,000 land prep, closing 2,000. M2: out 9,000 seed and fertiliser, closing -7,000. M3: out 4,000 weeding, closing -11,000. M4: in 8,000 beans, closing -3,000. M5: in 34,000 maize, closing 31,000. M6: in 6,000, closing 37,000.

 Check: 10 - 8 - 9 - 4 + 8 + 34 + 6 = 37.

 The bean harvest arrives before the maize, which shortens the cash gap, an advantage that never appears in a yield comparison.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 18, 'Regional variation notes',
 'Highlands: maize-bean intercrop is standard and well adapted.

 Semi-arid: cowpea and green gram fit better than beans; relay cropping spreads risk.

 Lake basin: strong legume options, but pest pressure on beans needs attention.

 Coastal: green gram and cowpea rotations suit the short seasons.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 19, 'Worksheet',
 'If you intercrop, record separate yields and compute your ratio. If you do not, plan one test strip next season and write the sole-crop comparison you will use.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 20, 'Mastery checklist',
 'I can compute a land equivalent ratio. I record intercrop components separately. I adjust maize population when intercropping. I plan rotation a season ahead.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 13), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 14), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 15), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 16), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
