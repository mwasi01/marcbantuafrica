-- ============================================================
-- SEED 015 — Maize content: lessons 1-4 (20 pages each)
-- ============================================================
-- Course 6 has 24 lessons. This file writes the first four:
--   1  Maize in the Farm System
--   2  Variety Selection and Seed Quality
--   3  Land Preparation and Planting Geometry
--   4  Soil Fertility and Fertiliser Strategy
--
-- Same 20-page arc as the other courses. Idempotent: INSERT OR IGNORE on
-- UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/015_lesson_pages_maize_1_4.sql

-- ------------------------------------------------------------
-- Maize lesson 1 — Maize in the Farm System
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 1, 'Why maize dominates, and what that costs',
 'Maize is the staple starch of the region and the crop most smallholders plant first. That makes it secure, familiar and heavily supplied, which keeps the price low in a good year.

 Its place in the farm system matters more than its yield in isolation. Maize uses the best land in the main season and often competes with cash crops for the same labour fortnight.

 This course treats maize as one enterprise among several, to be judged on margin, risk and fit with the rest of the farm (FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 2, 'Rotation, sequence and soil effects',
 'Continuous maize depletes organic matter and builds up pests and diseases that survive in residues. A rotation with a legume or a fodder crop interrupts both.

 The practical sequence for most highland farms is maize then beans, or maize with a legume intercrop, returned to maize after a season or two.

 Rotation decisions are made a season ahead, which is why they belong in planning rather than in planting week (Snapp et al., 2010).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 3, 'Intercropping arithmetic',
 'Intercropping maize with beans usually lowers maize yield per hectare slightly and raises total output per hectare substantially.

 The trade is worth analysing rather than assuming. If maize is the food-security crop and beans the cash crop, the mix reduces price risk even where the total margin is close.

 Measure both crops separately: an intercrop whose benefits are never quantified tends to be abandoned for the wrong reason.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 4, 'Worked example: maize alone versus maize and beans',
 'One acre of maize: 2,700 kg at 45 is 121,500 revenue, 29,400 variable cost, margin 92,100.

 One acre of maize intercropped with beans: maize falls to 2,200 kg, worth 99,000, plus 350 kg of beans at 120 is 42,000. Revenue 141,000, variable cost 33,000, margin 108,000.

 The intercrop wins by about 16,000 and reduces price risk, at the cost of more labour and more management attention. Both facts belong in the decision.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 5, 'What commonly goes wrong',
 'Treating maize as obligatory regardless of margin, so land stays in a crop that returns less than alternatives.

 Ignoring the labour clash: maize planting and weeding overlap with every other enterprise on the farm.

 And judging maize by yield alone, when the margin per labour day or per shilling of input is what determines whether it deserves the land.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 6, 'What the evidence says',
 'Cropping system research across East and Southern Africa finds that maize-legume rotations and intercrops raise total system productivity and reduce fertiliser requirements compared with continuous maize.

 Reviews of sustainable intensification report that combining legumes, organic matter and mineral fertiliser outperforms any single practice, which supports treating maize as part of a sequence rather than a standalone crop.

 The strongest effects appear on fields that have been continuously cropped without organic inputs (Snapp et al., 2010; Pretty et al., 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 7, 'Exercises',
 '1. List every enterprise on your farm and the land each uses.

 2. Write the last three seasons of crop sequence on your main plot.

 3. Compute the margin per acre of maize against your best alternative.

 4. Name one rotation you could try next season.

 5. Identify the labour clash between maize and your other enterprises.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 8, 'Case study: the plot that stopped yielding',
 'A farmer in Kakamega grew maize on the same acre for eleven seasons. Yields fell gradually from 2,800 kg to 1,500 kg while fertiliser use doubled.

 Soil testing showed low organic matter and rising pest pressure in residues. Two seasons of beans in the rotation, plus manure, restored 2,200 kg at lower fertiliser cost.

 The decline had been slow enough to feel like bad luck. It was a rotation problem.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 9, 'Indicative figures',
 'Maize alone, per acre: yield 1,500 to 3,000 kg, revenue 67,500 to 135,000 at KES 45, variable cost 25,000 to 35,000.

 Maize and beans intercrop: maize 1,800 to 2,400 kg plus beans 250 to 400 kg.

 Rotation effect on yield: 5 to 20 percent improvement after a legume season in depleted fields.

 These are expected ranges; your own two seasons of records replace them.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 10, 'Going deeper: the opportunity cost of the main season',
 'The main season is the farm scarcest resource. Whatever occupies the best land in the long rains excludes everything else for four to five months.

 Judging maize by its own margin is therefore incomplete. The right comparison is between maize and the best alternative use of that land and that labour window.

 On many farms the alternative is a higher-value crop on a smaller area, with maize retained for food security on the remainder.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 11, 'Glossary',
 'Rotation: growing different crops in sequence on the same land.

 Intercrop: two crops grown together in the same field.

 Continuous cropping: the same crop on the same land repeatedly.

 Organic matter: the decomposing plant and animal material in soil.

 Opportunity cost: the return from the best alternative use of a resource.

 System productivity: total output from the whole farm, not one crop.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 12, 'Self-assessment',
 '1. Why judge maize as an enterprise rather than a duty? 2. What does continuous maize deplete? 3. In the worked example, what was the intercrop advantage? 4. What is the main season opportunity cost? 5. Name one rotation option for your farm.

 Key: 1. Because land and labour have alternatives. 2. Organic matter and pest balance. 3. About 16,000 per acre. 4. The best alternative use of the same land and labour window. 5. Beans, another legume, or a fodder crop.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Define rotation. 2. Name two effects of continuous maize. 3. What is an intercrop? 4. Which crop is the usual legume partner? 5. True or false: maize should always take the best land.

 Key: 1. Different crops in sequence on the same land. 2. Organic matter decline, pest build-up. 3. Two crops in the same field together. 4. Beans. 5. False, it depends on margin and risk.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. Maize margin 92,100 versus an alternative at 105,000 on the same acre. What do you do and why? (5)

 2. A field has had maize for eight seasons and yields are falling. Name three actions. (5)

 Key: 1. Compare margins and risk; if the alternative is more reliable, shift land, keeping maize for food on part of the area. 2. Rotate with a legume, add organic matter, and check for pest build-up in residues.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 15, 'Case study: the maize that crowded out the farm',
 'A farmer planted 90 percent of the farm to maize every season because it was the family staple and the safest sale.

 The two remaining acres of vegetables earned more than the maize, but could not expand for lack of land or labour.

 A gradual rebalance, maize on half the area plus a legume rotation, raised whole-farm income while keeping household food secure.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 16, 'Case study: the intercrop that paid for itself',
 'A farmer in Bungoma intercropped maize with beans on two acres for three seasons, recording both crops separately.

 Maize yield fell about 12 percent, bean yield added about 40,000 in revenue per acre in two of three seasons, and the third season the beans largely failed but maize was unaffected.

 Across three seasons the intercrop beat maize alone, and it survived its worst season better.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: out 9,000 land prep, closing 3,000. M2: out 11,000 inputs, closing -8,000. M3: out 4,000 weeding, closing -12,000. M4: in 6,000 bean sales, closing -6,000. M5: in 34,000, closing 28,000. M6: in 9,000, closing 37,000.

 Check: 12 - 9 - 11 - 4 + 6 + 34 + 9 = 37.

 The bean harvest in month 4 shortened the cash gap that pure maize would have carried to month 5.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands: long season, high potential; rotation with beans is standard and effective.

 Semi-arid: moisture limits maize; consider sorghum or millet on the driest plots.

 Lake basin: pest pressure higher; rotation and residue management matter most.

 Coastal: short seasons favour early maize and a legume in the same year.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 19, 'Worksheet',
 'Draw your farm as a map with each plot and its last three crops. Mark the plot that has carried maize longest. Write the alternative use of that plot and its margin. Decide the sequence for next season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 20, 'Mastery checklist',
 'I know the margin of maize versus my best alternative. I can describe my rotation plan. I have measured an intercrop rather than assumed it. I know where maize is the right use of land and where it is not.');

-- ------------------------------------------------------------
-- Maize lesson 2 — Variety Selection and Seed Quality
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 1, 'What a variety is choosing',
 'Choosing a variety is choosing a maturity class, a disease and pest resistance package, and a grain type the market accepts.

 No variety is best everywhere. A high-yielding late maturing hybrid loses to an early variety when the rains end early, and the reverse in a long season.

 The decision is therefore local: match maturity to your rainfall window and resistance to your disease pressure (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 2, 'Maturity classes',
 'Extra-early, early, medium and late maturity varieties differ by roughly 20 to 40 days to flowering and by total season length.

 In bimodal rainfall areas, early varieties fit the short rains and medium varieties the long rains.

 In dry areas, choose early maturity even at some cost in potential yield, because a crop that finishes before the rains end is worth more than a larger crop that fails.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 3, 'Seed quality: what to check',
 'Certified seed carries a germination percentage, a lot number and a date. Check all three.

 Reject bags that are torn, damp, or past the season for which they were tested. Germination below 85 percent is a yield loss before planting.

 Saved seed from hybrid maize will not reproduce the parent performance. If you save seed, use open-pollinated varieties and accept lower yield with the saving.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 4, 'Worked example: the price of a weak lot',
 'Target population 53,000 plants per hectare. Maize seed weighs about 0.3 g, and assume 95 percent of emerged plants survive.

 Lot A: 95 percent germination, so 53,000 divided by 0.95 and by 0.95 is about 58,700 seeds, or 17.6 kg at 220 per kg, which is 3,872.

 Lot B: 70 percent germination, so about 79,700 seeds, or 23.9 kg at 180 per kg, which is 4,302.

 The cheaper seed costs more in total and produces a more uneven stand. Price per kilogram is the wrong comparison; cost per established plant is the right one (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 5, 'What commonly goes wrong',
 'Buying on price alone without checking labels. Choosing a long-maturity variety in a short-rainfall area.

 Changing variety every season so no comparison is possible. Using saved hybrid seed. And planting seed that has been stored in a damp store or near chemicals.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 6, 'What the evidence says',
 'Variety trials across East Africa consistently show genotype by environment interaction: the best variety differs by altitude, rainfall and disease pressure.

 Resistance to major diseases such as maize streak and grey leaf spot is a large and stable yield advantage where those diseases occur.

 This supports a rule that farmers often resist: choose for local adaptation and stability first, and for top yield second (KALRO, 2020; CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 7, 'Exercises',
 '1. Write your rainfall window in weeks.

 2. List the varieties available locally with their maturity class.

 3. Check the label of the seed you have and record lot and germination.

 4. Test germination on a sample of saved seed.

 5. Choose one variety for next season and write why.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 8, 'Case study: the hybrid that ran out of rain',
 'A farmer in Kitui chose a high-yielding medium-maturity hybrid after seeing it perform at a demonstration plot in a wetter location.

 The rains ended three weeks early. The variety was still filling grain and yielded 900 kg per acre against 1,600 for a neighbouring early variety.

 The demonstration had not been wrong; it had been in a different environment.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 9, 'Indicative maturity bands',
 'Extra-early: 75 to 85 days to maturity. Early: 85 to 100. Medium: 100 to 115. Late: 115 to 140 plus.

 Germination standard for certified seed: 85 percent or above. Seeding rate commonly 20 to 25 kg per hectare.

 Plant population target: 44,000 to 53,000 plants per hectare for medium varieties.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 10, 'Going deeper: seed rate and the cost of a thin stand',
 'Seed rate is a function of target population, germination and expected field survival.

 If 10 percent of seed fails and 5 percent of seedlings die, you must sow about 15 percent more than the target population.

 Skimping on seed to save money is one of the most expensive economies on a farm, because every later input works on the plants that actually establish (KALRO, 2020).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 11, 'Glossary',
 'Maturity class: the grouping of varieties by days to harvest.

 Germination percentage: the share of seeds that sprout in a test.

 Certified seed: seed tested and labelled by an authorised body.

 Hybrid: the first generation of a cross, not repeatable from saved seed.

 Open-pollinated variety: a variety whose seed can be saved with fair results.

 Genotype by environment: performance that depends on where it is grown.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 12, 'Self-assessment',
 '1. Why does maturity class matter more than headline yield in dry areas? 2. What three things should a seed label show? 3. Why does price per kilogram mislead? 4. What happens if you save hybrid seed? 5. State your variety choice and reason.

 Key: 1. A crop that finishes before the rains end beats a larger one that fails. 2. Germination, lot number, test date. 3. It ignores germination and cost per established plant. 4. Yield falls and uniformity is lost. 5. Any locally adapted choice with a reason.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. Name the four maturity classes. 2. What is the certified germination standard? 3. Define hybrid. 4. Why does saved hybrid seed underperform? 5. True or false: the highest yielding variety on a trial poster is the right choice.

 Key: 1. Extra-early, early, medium, late. 2. 85 percent or above. 3. First generation of a cross. 4. It does not breed true. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. Target 53,000 plants per hectare, germination 90 percent, field survival 95 percent. At 0.3 g per seed, how much seed is needed? (5)

 2. A farmer in a short-rainfall area is offered a late-maturing variety at a discount. Advise. (5)

 Key: 1. 53,000 divided by 0.90 and by 0.95 is about 62,000 seeds, or 18.6 kg per hectare. 2. Decline: the maturity does not fit the rainfall window, so a lower price does not compensate for crop failure risk.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 15, 'Case study: the cheap seed that cost a season',
 'A farmer bought unlabelled seed at two thirds of the certified price and sowed at the usual rate.

 Germination was uneven, the stand was patchy, and the field yielded 1,400 kg against 2,400 on an adjacent field with certified seed of the same maturity.

 The apparent saving of a few thousand shillings cost close to 45,000 in lost grain.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 16, 'Case study: matching maturity to the season',
 'A farmer in Machakos split his field between an extra-early and a medium variety.

 In a season that ended early, the extra-early variety produced 1,500 kg while the medium reached only 700. In the following longer season the medium variety beat the early one by about 400 kg.

 Keeping both, in the proportion that matches expected seasons, reduced his worst-case loss without giving up the good-year upside.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening 6,000. M1: out 7,000 seed and fertiliser, closing -1,000. M2: out 4,000 planting labour, closing -5,000. M3: out 3,000 weeding, closing -8,000. M4: out 2,000 spray, closing -10,000. M5: in 42,000, closing 32,000. M6: in 8,000, closing 40,000.

 Check: 6 - 7 - 4 - 3 - 2 + 42 + 8 = 40.

 Seed is a small share of the cash out and a large share of the outcome, which is why it is the last line to economise on.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands above 1,800 m: medium to late varieties, with attention to grey leaf spot.

 Mid-altitude: medium varieties, streak and stem borer pressure.

 Semi-arid: extra-early to early, drought tolerant, planted as early as possible.

 Coastal: early varieties to escape heat and moisture stress at grain fill.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 19, 'Worksheet',
 'Write your rainfall window, your chosen maturity class and two available varieties with their disease resistance notes. Run a germination test on saved seed and record the percentage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 20, 'Mastery checklist',
 'I match maturity to my rainfall window. I check seed labels every purchase. I know my seeding rate and target population. I can explain why seed price per kilogram is not the right comparison.');

-- ------------------------------------------------------------
-- Maize lesson 3 — Land Preparation and Planting Geometry
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 1, 'What land preparation is for',
 'Land preparation does three jobs: it removes competition from weeds, it creates a seedbed where seed can germinate reliably, and it conserves or captures moisture.

 It is not an end in itself. Deep tillage with the wrong timing loses moisture and destroys structure. Minimum tillage with good weed control often outperforms it.

 The standard to aim for is a prepared field where planting can happen on the date you chose (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 2, 'Spacing and population',
 'Plant population is the number of plants per unit area, and it is the single most controllable determinant of yield after planting date.

 For medium-maturity maize, common targets are 44,000 to 53,000 plants per hectare, achieved with rows 75 cm apart and plants 25 to 30 cm apart.

 Wider rows with more plants in the row are an option where weeding equipment needs a wider inter-row.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 3, 'Depth, seedbed and emergence',
 'Planting depth of 4 to 6 cm is the usual range: shallow enough to emerge, deep enough to reach moisture.

 Fine, firm seedbed gives even emergence; cloddy or trash-heavy surfaces give gaps, and gaps are yield lost permanently.

 Do not plant into dry soil hoping for rain unless the variety and the season justify the risk.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 4, 'Worked example: population affects yield',
 'A field planted at 75 cm by 30 cm gives about 44,000 plants per hectare. At 75 cm by 45 cm it gives about 29,600, roughly a third fewer.

 With a per-plant yield of about 110 g, the difference is roughly 1,600 kg per hectare.

 Farmers often widen spacing to reduce seed cost or ease weeding. The saving is a few hundred shillings; the loss is measured in tonnes (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 5, 'What commonly goes wrong',
 'Preparing land late so planting slips. Broadcasting seed and calling it planting. Planting too deep in wet soil or too shallow in dry soil.

 Leaving wide gaps from poor calibration. And preparing a fine seedbed that then erodes in the first heavy rain.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 6, 'What the evidence says',
 'Agronomic trials across the region show plant population and planting date together explain a large share of yield variation in smallholder maize, often more than fertiliser rate.

 Conservation tillage research finds benefits in moisture retention and cost where weed control is managed well, with variable results where residue is grazed or removed.

 The consistent message is that geometry and timing are the foundation on which inputs pay off (KALRO, 2020; Pretty et al., 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 7, 'Exercises',
 '1. Compute your current plant population from row and plant spacing.

 2. Compare with the target for your variety.

 3. Check planting depth in your field.

 4. Count gaps in a measured 10 m row.

 5. Write one change to geometry for next season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 8, 'Case study: the gaps that halved the crop',
 'A farmer planted with a hired seed drill that had not been calibrated. Rows were well spaced but plants were missing in long stretches.

 Counted after emergence, the field had about 26,000 plants per hectare against a target of 45,000. Yield was 1,500 kg against 2,600 in a neighbouring field.

 Nothing else differed. The gaps were the crop.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 9, 'Indicative figures',
 'Row spacing: 70 to 90 cm. In-row spacing: 25 to 30 cm for medium varieties.

 Plant population: 44,000 to 53,000 per hectare. Planting depth: 4 to 6 cm.

 Seed rate for medium varieties: 20 to 25 kg per hectare.

 Emergence target: at least 90 percent of viable seeds established.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 10, 'Going deeper: dry planting and the moisture decision',
 'Planting into dry soil before the rains is a calculated risk. It gains days if the rain arrives on time and loses the seed if it does not.

 The technique works where the soil profile holds moisture and the seed is treated against soil pests.

 In most smallholder systems, waiting for reliable moisture is safer than gambling the seed, unless the season is short and every day matters.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 11, 'Glossary',
 'Plant population: plants per unit area after emergence.

 Plant geometry: the arrangement of rows and plants.

 Seedbed: the prepared surface layer where seed is placed.

 Emergence: the appearance of seedlings above the soil.

 Conservation tillage: minimum disturbance with residue retention.

 Calibration: setting equipment to deliver the intended rate.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 12, 'Self-assessment',
 '1. Name the three jobs of land preparation. 2. What is a typical target population for medium maize? 3. Compute population for 75 cm by 30 cm spacing. 4. Why are gaps permanent? 5. What is your current population?

 Key: 1. Weed control, seedbed, moisture. 2. 44,000 to 53,000 per hectare. 3. About 44,000. 4. Plants cannot be replaced later. 5. Any figure from your own counts.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define plant population. 2. Give a typical row and in-row spacing. 3. What is planting depth range? 4. Name one risk of broadcasting. 5. True or false: wider spacing saves money overall.

 Key: 1. Plants per unit area. 2. 75 cm by 25 to 30 cm. 3. 4 to 6 cm. 4. Uneven stand and uncontrolled depth. 5. False, lost plants cost more than seed saved.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. Count 20 plants in a 10 m row at 75 cm row spacing. Estimate plants per hectare. (5)

 2. Emergence is 70 percent of target. Name two likely causes and one check. (5)

 Key: 1. About 26,700 plants per hectare, well below target. 2. Depth and seedbed condition, or a poorly calibrated drill; dig up seed to check placement.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 15, 'Case study: the late plough',
 'A farmer booked a tractor for the first week of the rains. It arrived in week three and the field was planted in week four.

 Even with good spacing and sufficient fertiliser, yield reached only 1,900 kg against 2,700 the previous season.

 The land preparation was adequate. The timing was the entire loss.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 16, 'Case study: ripping instead of ploughing',
 'A group in Laikipia switched from annual deep ploughing to ripping along the planting rows, keeping residue cover.

 Fuel and labour costs fell about 30 percent, moisture held better in a dry spell, and yields were unchanged or slightly higher over three seasons.

 The saving came from doing less, at the right depth, in the right place.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: out 10,000 land prep, closing -1,000. M2: out 8,000 seed and fertiliser, closing -9,000. M3: out 4,000 weeding, closing -13,000. M4: out 2,000, closing -15,000. M5: in 46,000, closing 31,000. M6: in 7,000, closing 38,000.

 Check: 9 - 10 - 8 - 4 - 2 + 46 + 7 = 38.

 Land preparation is the first and least compressible outflow. It is also the one most often postponed, which is why timing problems start here.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: fine seedbed, drainage matters in heavy soils.

 Semi-arid: moisture conservation tillage, wider rows with good in-row population.

 Lake basin: raised beds where waterlogging is common.

 Coastal: rapid weed growth demands early and repeated weeding after planting.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 19, 'Worksheet',
 'Measure a 10 m row in three places. Count plants and gaps. Compute your actual population. Compare with your target and write one correction for next season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 20, 'Mastery checklist',
 'I know my actual plant population from counts, not assumptions. I match depth to soil moisture. I calibrate any hired equipment. I understand that gaps cannot be recovered later.');

-- ------------------------------------------------------------
-- Maize lesson 4 — Soil Fertility and Fertiliser Strategy
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 1, 'Feeding the soil, not just the plant',
 'Maize removes nutrients with every harvest. If nothing is returned, fertility declines slowly and then suddenly.

 A fertiliser strategy has three parts: replacing what was removed, correcting the specific deficiency in your soil, and applying it at the time the crop can use it.

 Getting the rate right matters less than getting the placement and timing right (Snapp et al., 2010).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 2, 'The main nutrients in brief',
 'Nitrogen drives leaf and grain, and it is the nutrient most often limiting. It is mobile, so it is applied in splits rather than all at planting.

 Phosphorus supports roots and early vigour, and it is immobile, so it must be placed near the seed.

 Potassium and secondary nutrients matter on some soils, and deficiencies are best identified by soil testing rather than guessed.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 3, 'Placement and timing',
 'Placement options are banding beside the seed, dibbling at planting, or broadcasting before rain. Banding and dibbling put the nutrient where roots reach it and are usually more efficient.

 For nitrogen, split applications reduce losses: a portion at planting and the rest at the six to eight leaf stage.

 Applying all fertiliser at planting is simpler but loses nitrogen to leaching and volatilisation (KALRO, 2020).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 4, 'Worked example: two rates compared',
 'One acre with no fertiliser yields 1,500 kg. Two bags yield 2,400 kg, three bags 2,650 kg, four bags 2,750 kg.

 Added revenue for the third bag is 250 kg at 45, which is 11,250, against a bag cost of 3,800. The fourth adds 4,500 for the same cost.

 The third bag pays comfortably; the fourth is marginal. A soil test and a strip trial tell you where your own curve flattens (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 5, 'What commonly goes wrong',
 'Applying fertiliser without knowing which nutrient is deficient. Broadcasting urea on a hot dry day and losing it.

 Placing fertiliser in direct contact with seed, which burns germination. Choosing the cheapest blend per bag rather than per kilogram of nutrient.

 And using fertiliser to compensate for a thin stand or late planting, where the real constraint is elsewhere.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 6, 'What the evidence says',
 'Long-term trials in East Africa find large variability in fertiliser response between sites, explained by soil organic matter, pH, moisture and management.

 Combining mineral fertiliser with organic matter and legumes raises response and improves efficiency, which is why integrated soil fertility management outperforms fertiliser alone.

 This is the evidence base for testing on your own soil rather than applying a uniform regional rate (Snapp et al., 2010; Pretty et al., 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 7, 'Exercises',
 '1. Write your current fertiliser rate and type.

 2. Compute the cost per kilogram of nutrient for two products.

 3. Take a soil sample for testing.

 4. Plan a three-strip trial for next season.

 5. Write your split application timing.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 8, 'Case study: the field that did not respond',
 'A farmer applied four bags per acre and saw almost no yield increase for two seasons.

 Soil testing showed very low organic matter and a pH that limited nutrient availability. Applying more fertiliser to that soil was largely wasted.

 Two seasons of manure and a legume rotation raised organic matter, after which the same fertiliser produced a visible response.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 9, 'Indicative figures',
 'Nitrogen: often the first limiting nutrient; split applications typical.

 Phosphorus: placed near the seed; response strongest on depleted soils.

 Typical rates on smallholder maize: two to four 50 kg bags of planting fertiliser per acre, plus top dressing.

 Nutrient content varies by product: check the label rather than assuming.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 10, 'Going deeper: calculating a nutrient rate',
 'A blend labelled 23:21:0 plus 4S contains 23 percent nitrogen, 21 percent phosphorus and 4 percent sulphur.

 One 50 kg bag therefore contains 11.5 kg of nitrogen, 10.5 kg of phosphate and 2 kg of sulphur.

 Comparing products by price per bag hides this. Compare price per kilogram of the nutrient you actually need, then adjust for placement and timing.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 11, 'Glossary',
 'Macronutrient: nutrient needed in large amounts, such as nitrogen.

 Split application: dividing a nutrient dose across the season.

 Banding: placing fertiliser in a line beside or below the seed.

 Volatilisation: loss of nitrogen as gas.

 Soil pH: acidity or alkalinity, which affects nutrient availability.

 Integrated soil fertility management: combining mineral, organic and biological inputs.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 12, 'Self-assessment',
 '1. Which nutrient is mobile and should be split? 2. Why place phosphorus near the seed? 3. Compute nitrogen in a 50 kg bag of 23:21:0. 4. Why did the case study field not respond? 5. What is your current rate?

 Key: 1. Nitrogen. 2. It is immobile in soil. 3. 11.5 kg. 4. Low organic matter and pH limits. 5. Any figure from your own records.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. Name three parts of a fertiliser strategy. 2. What does a split application reduce? 3. What is banding? 4. Why test soil? 5. True or false: more fertiliser always means more yield.

 Key: 1. Replace, correct, time. 2. Nitrogen loss. 3. Placing fertiliser in a line near the seed. 4. To identify the limiting nutrient. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Three bags give 2,650 kg and four give 2,750 kg. At 45 per kg and 3,800 per bag, is the fourth bag worth it? (5)

 2. A field shows no response at high rates. Name three checks. (5)

 Key: 1. It adds 4,500 against 3,800, a thin margin that disappears in a dry year. 2. Soil test, organic matter, pH, and whether timing and placement were right.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 15, 'Case study: urea on dry soil',
 'A farmer applied top-dressing urea on a hot afternoon with no rain for ten days.

 Much of the nitrogen volatilised and could not be recovered. The crop yellowed and the field yielded 1,800 kg against an expected 2,500.

 The product was correct and the timing was not.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 16, 'Case study: manure plus fertiliser',
 'A farmer applied four tonnes of manure per acre plus two bags of planting fertiliser for three seasons.

 Yield rose from 1,900 to 2,700 kg per acre while fertiliser use fell by a third, and the response to fertiliser improved.

 The organic matter took two seasons to show effect, which is why the practice needs commitment across more than one season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: out 9,000 land prep, closing 2,000. M2: out 12,000 fertiliser and seed, closing -10,000. M3: out 3,000 top dressing, closing -13,000. M4: out 3,000 weeding, closing -16,000. M5: in 44,000, closing 28,000. M6: in 8,000, closing 36,000.

 Check: 11 - 9 - 12 - 3 - 3 + 44 + 8 = 36.

 Fertiliser is the largest single input outflow, which is why its timing and rate deserve more analysis than its price negotiation.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: acid soils common; lime and organic matter may be needed before fertiliser pays.

 Semi-arid: moisture limits response; smaller rates with good placement beat large rates.

 Lake basin: higher organic matter, but leaching losses call for splits.

 Coastal: sandy soils lose nutrients quickly; split and frequent application.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 19, 'Worksheet',
 'Record your fertiliser products, rates, timing and placement. Compute cost per kilogram of nutrient for two products you use. Design a three-strip trial for the coming season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 20, 'Mastery checklist',
 'I know which nutrient limits my soil, or I have planned a test. I place phosphorus correctly and split nitrogen. I compute nutrient cost, not bag cost. I have measured a response on my own field.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 1), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 2), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 3), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 'ciat2017', 'Soil fertility and fertiliser response in East African smallholder systems', 'International Center for Tropical Agriculture (CIAT)', 2017, 'CIAT', 'https://alliancebioversityciat.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 4), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');
