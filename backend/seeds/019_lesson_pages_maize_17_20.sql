-- ============================================================
-- SEED 019 — Maize content: lessons 17-20 (20 pages each)
-- ============================================================
--   17  Integrated Soil Fertility: Manure, Lime and Micro-nutrients
--   18  Safe Herbicide Use and Sprayer Calibration
--   19  Integrated Pest Management for Fall Armyworm
--   20  Aflatoxin: Prevention from Field to Store
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/019_lesson_pages_maize_17_20.sql

-- ------------------------------------------------------------
-- Maize lesson 17 — Integrated Soil Fertility
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 1, 'Beyond the fertiliser bag',
 'Nitrogen, phosphorus and potassium are not the whole story. Organic matter, soil acidity and micro-nutrients decide how much of the fertiliser you apply actually reaches the crop.

 A field with low organic matter and low pH can show almost no response to more NPK, which farmers interpret as fertiliser not working.

 Integrated soil fertility management treats mineral fertiliser, organic matter and pH correction as one system (Snapp et al., 2010).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 2, 'Manure: quality, rate and timing',
 'Manure quality varies enormously. Well-rotted manure mixed with bedding is far better than fresh slurry, and dry manure left in the sun loses nitrogen.

 Common rates are 2 to 5 tonnes per acre, applied before planting and incorporated. Concentrating manure in planting holes uses less for a similar effect.

 Timing matters: applied months before planting and exposed, much of the nitrogen is lost.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 3, 'Lime, pH and micro-nutrients',
 'Maize tolerates a range of soil pH but nutrient availability falls in strongly acid soils. Lime corrects acidity, and its effect lasts several seasons.

 Micro-nutrients such as zinc, boron and sulphur can limit yield on some soils, and deficiency is usually identified by testing rather than by guessing.

 Applying lime without a test risks over-correction, which is expensive and can reduce availability of other nutrients.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 4, 'Worked example: manure versus an extra bag',
 'Four tonnes of manure per acre delivered at 1,500 per tonne costs 6,000. It raises yield from 2,700 to 3,100 kg, which is 400 kg, worth 18,000 at KES 45.

 The first-season gain is about 12,000, and the residual effect usually reduces the next season fertiliser requirement by about one bag, worth 3,800.

 Lime at 2 tonnes per acre costs about 8,000 and shows its benefit across three seasons, mainly through improved fertiliser response.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 5, 'What commonly goes wrong',
 'Applying fresh manure close to planting, which can burn seedlings. Leaving manure in heaps exposed to sun and rain.

 Spreading manure thinly over a whole field instead of concentrating it. And applying lime without a soil test, or expecting a lime response within weeks.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 6, 'What the evidence says',
 'Integrated soil fertility management trials across Africa show that combining organic and mineral inputs raises yields and fertiliser efficiency above either alone, particularly on degraded soils.

 Manure and residue retention increase soil organic matter, water holding capacity and nutrient availability over several seasons.

 Lime responses depend on the initial pH and are largest on strongly acid soils (Snapp et al., 2010; CIAT, 2017).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 7, 'Exercises',
 '1. Describe your manure source and storage method.

 2. Estimate the quantity available per acre.

 3. Take a soil sample for pH and organic matter.

 4. Compute the cost of 4 tonnes of manure and the expected gain.

 5. Decide on lime pending the test result.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 8, 'Case study: the manure that was left in the sun',
 'A farmer kept manure in an open heap by the road for four months before applying it.

 The material was dry, pale and low in nitrogen by the time it reached the field. Yield response was small and he concluded manure does not work.

 Covered storage and application before planting would have retained most of the nitrogen.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 9, 'Indicative figures',
 'Manure: 2 to 5 tonnes per acre, incorporated before planting.

 Lime: 1 to 3 tonnes per acre depending on acidity, residual for 3 to 5 seasons.

 Zinc and boron deficiencies: identified by test, corrected with small quantities.

 Organic matter target: above 2 percent for good fertiliser response in most soils.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 10, 'Going deeper: building organic matter',
 'Organic matter builds slowly, roughly 0.1 to 0.3 percentage points per season with consistent inputs, and can fall quickly with residue burning and continuous tillage.

 The practical implication is that this is a multi-season investment, and it competes with using residue as fodder.

 Farms that keep some residue and add manure each season eventually need less mineral fertiliser for the same yield.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 11, 'Glossary',
 'Organic matter: decomposing plant and animal material in soil.

 Manure: animal waste used as fertiliser, ideally rotted.

 Lime: material that raises soil pH.

 Micro-nutrient: nutrient needed in small amounts, such as zinc or boron.

 Residual effect: benefit continuing into later seasons.

 Soil pH: a measure of acidity, affecting nutrient availability.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 12, 'Self-assessment',
 '1. Why can a field show no response to fertiliser? 2. Name two manure quality factors. 3. What does lime do? 4. Compute the first-season gain from the manure example. 5. What is your organic matter level?

 Key: 1. Low organic matter or acidity limiting availability. 2. Rotted versus fresh, storage method. 3. Raises pH and improves nutrient availability. 4. About 12,000. 5. Any figure from a test.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 13, 'Quiz A: recall (5 marks)',
 '1. What does ISFM combine? 2. Give a typical manure rate. 3. What does lime correct? 4. Name two micro-nutrients. 5. True or false: lime acts within days.

 Key: 1. Mineral, organic and pH management. 2. 2 to 5 tonnes per acre. 3. Soil acidity. 4. Zinc and boron. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 14, 'Quiz B: application (10 marks)',
 '1. Manure costs 6,000 and adds 400 kg at 45. Compute the net gain. (4)

 2. Fertiliser gives no response on an acid soil. What two actions? (6)

 Key: 1. 18,000 less 6,000 is 12,000. 2. Test pH and lime if acid, and add organic matter before expecting a fertiliser response.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 15, 'Case study: the fertiliser that stopped working',
 'A farmer had used the same fertiliser rate for eight seasons. Yields had fallen from 2,800 to 1,900 kg.

 A soil test showed low organic matter and a pH of 4.9, which locks up phosphorus. Lime and manure were applied for two seasons.

 In the third season, the same fertiliser rate produced 2,600 kg. The fertiliser had never stopped working; the soil had.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 16, 'Case study: the group manure contract',
 'A dairy group in Kiambu pooled manure from members and arranged delivery to crop farmers at a fair price.

 Crop members received consistent rotted manure in bulk, cheaper than individual purchases, and dairy members turned a waste disposal problem into income.

 The arrangement required an agreed quality standard and a weighing point.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: out 8,000 land prep, closing 1,000. M2: out 10,000 seed and fertiliser, closing -9,000. M3: out 6,000 manure, closing -15,000. M4: in 46,000, closing 31,000. M5: in 8,000, closing 39,000. M6: out 2,000, closing 37,000.

 Check: 9 - 8 - 10 - 6 + 46 + 8 - 2 = 37.

 Manure adds to the pre-harvest outflow but reduces the fertiliser bill in the following season, which is why it must be judged across seasons.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 18, 'Regional variation notes',
 'Highlands: acid soils common; lime and manure give large responses.

 Semi-arid: organic matter is low; manure and residue retention improve moisture holding too.

 Lake basin: better soils, but continuous cropping depletes organic matter.

 Coastal: sandy soils need frequent organic inputs; lime rarely needed.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 19, 'Worksheet',
 'Record your manure source, quantity, storage and application method. Take a soil sample, note pH and organic matter, and write the action for each result.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 20, 'Mastery checklist',
 'I store manure to protect nutrients. I know my soil pH and organic matter. I combine organic and mineral inputs. I judge fertility investment across seasons, not one harvest.');

-- ------------------------------------------------------------
-- Maize lesson 18 — Safe Herbicide Use and Sprayer Calibration
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 1, 'Why calibration is a money decision',
 'A sprayer that delivers more than intended wastes product and can damage the crop. One that delivers less underdoses, which underperforms and selects resistant weeds.

 Calibration takes ten minutes and is the difference between a treatment and a guess.

 Every knapsack sprayer, and every nozzle change, needs recalibrating.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 2, 'The calibration steps',
 'Measure a known area, commonly 100 square metres. Fill the tank with a measured volume. Spray the area at your normal walking pace and pressure. Measure what was used.

 The volume used per 100 square metres multiplied by 100 gives litres per hectare.

 Then calculate product per tank from the label rate and the spray volume.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 3, 'Safety and stewardship',
 'Personal protective equipment is not optional: gloves, boots, eye protection and a mask when mixing.

 Spray when wind is low and temperature moderate, to avoid drift onto crops, water and people. Never spray into wind.

 Store products locked away from food, keep the label, triple-rinse empty containers and never reuse them for water.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 4, 'Worked example: how much product per tank',
 'A 15 litre knapsack. From calibration, the sprayer is applying 200 litres per hectare. So one tank covers 15 divided by 200 hectares, which is 0.075 ha, or 750 square metres.

 The label rate is 2 litres per hectare. Product needed per tank is 2 times 0.075, which is 0.15 litres, or 150 millilitres.

 Without the calibration, the same tank could have delivered double or half the intended dose.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 5, 'What commonly goes wrong',
 'Guessing the dose and topping up by eye. Using a worn nozzle, which changes the spray pattern and output.

 Spraying in wind and damaging a neighbour crop or a sensitive intercrop. And reusing one mode of action until the weeds adapt.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 6, 'What the evidence says',
 'Extension and stewardship programmes consistently find that calibration errors are among the most common causes of herbicide underperformance and crop injury.

 Resistance management guidance is explicit that correct dose, correct timing and mode-of-action rotation are the three levers available.

 Drift incidents are a frequent cause of neighbour disputes and crop loss, and are largely avoidable by spraying in the right conditions (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 7, 'Exercises',
 '1. Calibrate your sprayer over 100 square metres.

 2. Compute litres per hectare.

 3. Compute product per tank at a label rate.

 4. Inspect nozzles for wear.

 5. Write your spray conditions rule.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 8, 'Case study: the sprayer that doubled the dose',
 'A farmer changed to a larger nozzle for speed and did not recalibrate. The sprayer delivered about 400 litres per hectare instead of 200.

 The crop showed leaf burn within days, and the field yielded 1,900 kg against 2,600 in an untouched block.

 The product was correct and the label rate was correct. The equipment was wrong.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 9, 'Indicative figures',
 'Knapsack: 15 to 20 litres, covering 500 to 800 square metres at 200 to 250 litres per hectare.

 Spray volume for pre-emergence: 200 to 250 litres per hectare; post-emergence similar.

 Wind speed for spraying: below about 10 km per hour.

 Nozzle replacement: when output deviates more than about 10 percent from new.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 10, 'Going deeper: the dose formula',
 'Product per tank equals label rate per hectare multiplied by tank volume divided by spray volume per hectare.

 For a 15 litre tank, a 3 litre per hectare label and 250 litres per hectare spray volume, the calculation is 3 times 15 divided by 250, which is 0.18 litres, or 180 millilitres.

 Write the three numbers on a card and keep it with the sprayer. It prevents most dosing errors.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 11, 'Glossary',
 'Calibration: measuring and adjusting sprayer output.

 Spray volume: litres applied per hectare.

 Label rate: the manufacturer dose per hectare or per litre.

 Drift: movement of spray away from the target.

 Mode of action: how a herbicide kills plants.

 Triple rinse: rinsing a container three times before disposal.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 12, 'Self-assessment',
 '1. Compute litres per hectare from a calibration. 2. What does a worn nozzle do? 3. What is drift? 4. Compute product per tank for 15 L, 2 L/ha, 200 L/ha. 5. What is your spray rule?

 Key: 1. Volume per 100 square metres times 100. 2. Changes output and pattern. 3. Spray moving off target. 4. 150 mL. 5. Any rule covering wind, dose and protection.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 13, 'Quiz A: recall (5 marks)',
 '1. Define spray volume. 2. Why rotate modes of action? 3. Name three protective items. 4. What is triple rinsing? 5. True or false: a bigger nozzle only saves time.

 Key: 1. Litres per hectare. 2. To slow resistance. 3. Gloves, boots, eye protection. 4. Rinsing a container three times. 5. False, it changes the dose.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 14, 'Quiz B: application (10 marks)',
 '1. A 15 L sprayer applies 200 L/ha. How much area does one tank cover? (4)

 2. Label rate 2 L/ha. How much product per tank? (3)

 3. The farmer doubles spray volume. What happens to the dose if the same product quantity is used? (3)

 Key: 1. 0.075 ha, about 750 square metres. 2. 150 mL. 3. The dose per hectare halves, so the treatment underperforms.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 15, 'Case study: the drift complaint',
 'A farmer sprayed on a windy afternoon and drift reached a neighbour vegetable plot.

 The neighbour lost a crop and the case went to the local administration. Compensation exceeded the value of the farmer whole herbicide programme for three seasons.

 Spraying in the morning would have avoided it entirely.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 16, 'Case study: the group calibration day',
 'A cooperative held a calibration day where every member brought a knapsack and measured output.

 Outputs varied from 140 to 420 litres per hectare across the group. Everyone recalculated their doses using the measured figure.

 Members reported better weed control the same season, with less product used in total.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 17, 'Worked six-month cash flow',
 'Opening 7,000. M1: out 8,000 land prep, closing -1,000. M2: out 9,000 inputs, closing -10,000. M3: out 2,500 herbicide and labour, closing -12,500. M4: in 44,000, closing 31,500. M5: in 7,000, closing 38,500. M6: out 2,000, closing 36,500.

 Check: 7 - 8 - 9 - 2.5 + 44 + 7 - 2 = 36.5.

 Herbicide is a small line that protects a large one, which is why a dosing error costs more than the product itself.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 18, 'Regional variation notes',
 'Highlands: wind afternoons; spray mornings.

 Semi-arid: high evaporation; spray early and use higher water volumes.

 Lake basin: humidity affects uptake; follow label guidance on adjuvants.

 Coastal: heat stress; avoid spraying midday.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 19, 'Worksheet',
 'Calibrate your sprayer, record litres per hectare, compute product per tank for your main herbicide, and write your safety checklist.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 20, 'Mastery checklist',
 'I calibrate before each season. I know my spray volume. I compute product per tank. I wear protection and avoid drift. I rotate modes of action.');

-- ------------------------------------------------------------
-- Maize lesson 19 — IPM for Fall Armyworm
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 1, 'What integrated management means',
 'Integrated pest management combines several controls so that no single one has to carry the whole burden: resistant varieties, field hygiene, biological control, targeted sprays and scouting.

 For fall armyworm the principle is to keep the pest below the level that causes economic loss, not to eliminate it.

 Elimination is impossible and expensive; management is achievable (FAO, 2018).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 2, 'Cultural and biological controls',
 'Early planting and a good stand make the crop less vulnerable. Destroying residues reduces carryover. Intercropping can slow spread.

 Natural enemies include parasitoid wasps, predators and entomopathogens. Broad-spectrum sprays kill these along with the pest, which can make the next outbreak worse.

 Hand-picking larvae in small plots is practical and effective at low infestation.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 3, 'Targeted spraying',
 'Spray only when scouting crosses the threshold, and spray when larvae are small and exposed.

 Apply in the evening when larvae are active and the sun is not degrading the product. Direct the spray into the whorl.

 Rotate active ingredients between seasons and applications to slow resistance (FAO, 2018).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 4, 'Worked example: does the spray pay',
 'Damage of 15 percent on a 2,700 kg crop is 405 kg, worth 18,225 at KES 45.

 One spray costs about 1,500 and controls roughly 80 percent of the pest, so it protects about 14,580 of value. It clearly pays.

 Now suppose damage is only 5 percent: 135 kg, worth 6,075. Controlling 80 percent protects about 4,860, against 1,500 cost. It still pays, but a second spray would not.

 This is why the threshold matters: it decides how many sprays, not whether any.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 5, 'What commonly goes wrong',
 'Spraying on a schedule regardless of scouting. Using a broad-spectrum product that kills natural enemies.

 Underdosing, which fails and selects resistance. And spraying at midday when larvae are hidden and the product degrades.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 6, 'What the evidence says',
 'IPM evaluations for fall armyworm in Africa show that scouting-based decisions reduce spray frequency while maintaining yield, because most fields do not reach the threshold.

 Resistance to several active ingredients has been documented, making rotation and correct dosing essential rather than optional.

 Combining cultural, biological and targeted chemical controls consistently outperforms calendar spraying (FAO, 2018).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 7, 'Exercises',
 '1. Scout twice this week and record damage percentages.

 2. Compute avoided loss at your damage level.

 3. Compute the cost of one spray.

 4. Decide whether to spray.

 5. Record the active ingredient used and plan the next rotation.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 8, 'Case study: the field that was never sprayed',
 'A farmer scouted twice weekly and kept damage under threshold until the whorl stage passed.

 He never sprayed and harvested 2,600 kg. Neighbours who sprayed three times harvested 2,400 to 2,700 kg at higher cost.

 His advantage was not luck; it was that he knew his field did not need the spray.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 9, 'Indicative figures',
 'Threshold in whorl stage: about 20 percent of plants with fresh damage.

 Spray cost: 1,200 to 2,000 per acre.

 Efficacy of a well-timed spray on small larvae: 70 to 90 percent.

 Yield loss from heavy uncontrolled infestations: 20 to 50 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 10, 'Going deeper: keeping natural control working',
 'Predators and parasitoids build up where broad-spectrum sprays are used sparingly.

 This means the field you do not spray becomes a reservoir of natural enemies for the next season, a benefit that never appears in a single-season calculation.

 Rotating modes of action and spraying only at threshold are therefore both a resistance strategy and a biological-control strategy.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 11, 'Glossary',
 'Integrated pest management: combining controls to keep pests below damaging levels.

 Threshold: the damage level at which treatment pays.

 Entomopathogen: a microorganism that kills insects.

 Broad-spectrum: a product that kills many species, including natural enemies.

 Resistance: the ability of a pest population to survive a product.

 Whorl application: directing spray into the leaf funnel.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 12, 'Self-assessment',
 '1. What is the goal of IPM? 2. Why avoid broad-spectrum products? 3. Compute protected value at 15 percent damage on 2,700 kg. 4. When should you spray? 5. What did your last scouting show?

 Key: 1. Keep pests below economic loss, not eliminate them. 2. They kill natural enemies. 3. 18,225 of damage, about 14,580 protected. 4. When scouting crosses the threshold, on small larvae, in the evening. 5. Any actual count.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 13, 'Quiz A: recall (5 marks)',
 '1. Name three IPM components. 2. What is a threshold? 3. Why spray in the evening? 4. What is an entomopathogen? 5. True or false: IPM means never spraying.

 Key: 1. Varieties, hygiene, biological, scouting, targeted sprays. 2. Damage level at which treatment pays. 3. Larvae are active and the sun is weaker. 4. A microorganism that kills insects. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 14, 'Quiz B: application (10 marks)',
 '1. Damage 15 percent on 2,700 kg at 45. What value is at risk? (3)

 2. A spray costs 1,500 and controls 80 percent. Does it pay? (4)

 3. At 5 percent damage, does a second spray pay? (3)

 Key: 1. 405 kg, 18,225. 2. Protects about 14,580, well above cost. 3. No: a second spray would protect less than its cost.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 15, 'Case study: the calendar sprayer',
 'A farmer sprayed every ten days from emergence because a neighbour did.

 Five applications cost about 8,000 per acre. Scouting records from a nearby field showed damage never exceeded 12 percent, below the threshold.

 The sprays did no harm to the crop beyond cost, but they killed beneficial insects and selected for resistance in the pest population.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 16, 'Case study: the group scouting rota',
 'A farmer group organised a weekly scouting rota so that each member scouted two neighbouring farms and shared results.

 Group spray applications fell by about half while yields were maintained, and members began recording which active ingredients were used across the area.

 Shared scouting made threshold decisions cheaper than individual guessing.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 9,000 land prep, closing -1,000. M2: out 9,000 inputs, closing -10,000. M3: out 4,000 weeding, closing -14,000. M4: out 1,500 spray, closing -15,500. M5: in 45,000, closing 29,500. M6: in 7,000, closing 36,500.

 Check: 8 - 9 - 9 - 4 - 1.5 + 45 + 7 = 36.5.

 An unnecessary spray is a cash outflow in the month when the farm is already negative, which is the real cost of calendar spraying.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 18, 'Regional variation notes',
 'Highlands: lower pressure in cool seasons, but scouting still decides.

 Semi-arid: pressure can spike after the first rains; scout twice weekly.

 Lake basin: long season and sustained pressure; rotation essential.

 Coastal: year-round host crops keep pressure high; group coordination helps.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 19, 'Worksheet',
 'Scout a field twice this week. Record damage percentages and compute the value at risk. Write your spray decision with the arithmetic behind it.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 20, 'Mastery checklist',
 'I scout instead of spraying by calendar. I know my threshold. I spray small larvae in the evening. I rotate active ingredients. I protect natural enemies by spraying only when needed.');

-- ------------------------------------------------------------
-- Maize lesson 20 — Aflatoxin: Prevention from Field to Store
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 1, 'Why this lesson exists',
 'Aflatoxin is produced by moulds that grow on maize under stress, at harvest and in poor storage. It is invisible, survives cooking and is regulated in regional and export trade.

 For a farmer it means rejected loads, discounted prices and, for households, a cumulative health risk.

 Unlike most problems in this course, the control is entirely preventive: once contamination occurs it cannot be removed (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 2, 'Where contamination happens',
 'In the field: drought stress during grain fill, insect damage to cobs and late harvest all raise risk.

 At drying: drying slowly on the ground, in humid weather or in heaps allows mould growth.

 In storage: grain above 13 to 14 percent moisture, warm conditions and insect damage create the ideal environment.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 3, 'The prevention chain',
 'Harvest as soon as the crop is mature rather than leaving it in the field.

 Dry quickly to 13 or 14 percent, on a raised surface, spread thin, turned regularly.

 Store dry, cool and ventilated, inspect every two weeks, keep rodents and insects out.

 Sort out damaged and mouldy cobs before storage and before sale.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 4, 'Worked example: prevention versus rejection',
 'Two tonnes of maize at KES 45 is worth 90,000.

 If a buyer rejects the load for aflatoxin, the farmer loses the sale, the transport cost of about 3,000, and often accepts a distressed price elsewhere.

 Prevention costs maybe 5,000 in extra drying labour, a tarpaulin and sorting time. The ratio is roughly one to eighteen in favour of prevention.

 That is before considering the household health cost of eating contaminated grain.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 5, 'What commonly goes wrong',
 'Harvesting late because labour is busy. Drying on bare ground in a heap.

 Bagging at 16 or 18 percent moisture and assuming it will dry in the bag. Mixing mouldy cobs with clean grain.

 And selling to buyers who do not test, which hides the problem rather than solving it.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 6, 'What the evidence says',
 'Aflatoxin prevalence surveys in the region find contamination is widespread and strongly associated with drying and storage practices rather than with variety alone.

 Interventions that improve drying and storage consistently reduce contamination, and are the same interventions that reduce physical losses.

 Buyer testing is spreading, which makes prevention a market-access issue as well as a health one (FAO, 2019; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 7, 'Exercises',
 '1. Record moisture at harvest and at bagging.

 2. Check drying method and surface.

 3. Inspect a sample for damaged cobs.

 4. Ask buyers whether they test.

 5. Write your prevention checklist.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 8, 'Case study: the load turned away',
 'A farmer delivered two tonnes to a processor who tested every consignment. The sample exceeded the limit.

 The load was returned, transport was paid twice, and the grain was eventually sold at a discount to a local trader.

 The moisture at bagging had been about 17 percent. Two extra days of drying would have changed the outcome.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 9, 'Indicative figures',
 'Safe storage moisture: 13 to 14 percent.

 Drying time on a raised surface in good weather: 3 to 5 days for freshly harvested grain.

 Prevention cost: a few thousand shillings per tonne at most.

 Cost of rejection: the whole consignment plus transport and reputation.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 10, 'Going deeper: sorting is not a substitute for drying',
 'Sorting removes visibly mouldy grain and reduces contamination, but it does not make a wet load safe.

 The sequence matters: dry first, then sort, then store dry. Sorting wet grain and bagging it simply concentrates the problem in a smaller volume.

 Where testing is available, test a sample before committing a load to a distant buyer.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 11, 'Glossary',
 'Aflatoxin: a mycotoxin produced by moulds on maize and other crops.

 Contamination: presence of a harmful substance in food or feed.

 Sorting: removing damaged or mouldy grain before storage or sale.

 Moisture meter: an instrument for measuring grain moisture.

 Consignment: a batch of grain delivered for sale.

 Quality assurance: buyer checks that a load meets specification.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 12, 'Self-assessment',
 '1. Why can aflatoxin not be removed? 2. Name three prevention steps. 3. What is the safe storage moisture? 4. Compare prevention and rejection costs in the example. 5. Does your buyer test?

 Key: 1. It is invisible and heat-stable. 2. Timely harvest, fast drying, dry storage. 3. 13 to 14 percent. 4. About 5,000 against 90,000 plus transport. 5. Any answer, with the implication for your practices.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 13, 'Quiz A: recall (5 marks)',
 '1. What produces aflatoxin? 2. Where does contamination occur? 3. What moisture is safe? 4. Why sort before storage? 5. True or false: cooking destroys aflatoxin.

 Key: 1. Moulds under stress or damp storage. 2. Field, drying, storage. 3. 13 to 14 percent. 4. To remove damaged grain that carries mould. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 14, 'Quiz B: application (10 marks)',
 '1. Two tonnes at 45. What is the value at risk? (3)

 2. Prevention costs 5,000. Is it justified? (4)

 3. A farmer sorts wet grain and bags it. What is wrong? (3)

 Key: 1. 90,000. 2. Yes, against a total loss plus transport. 3. Sorting does not remove moisture, so mould continues in the bag.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 15, 'Case study: the household that ate the loss',
 'A family consumed maize that had been stored damp because selling it was not possible.

 The illness cost was not visible as a farm loss, but it involved clinic visits and lost labour at planting time.

 Aflatoxin is a farm problem with a household consequence, which is why the prevention chain belongs in the seasonal plan.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 16, 'Case study: the group that bought a meter',
 'A cooperative bought a moisture meter and a simple testing service arrangement with a local buyer.

 Members were required to dry to 14 percent before the group accepted grain into the shared store.

 Rejections fell to zero over two seasons, and the group obtained a better price for guaranteed quality.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 9,000 land prep, closing 1,000. M2: out 8,000 inputs, closing -7,000. M3: out 4,000 weeding, closing -11,000. M4: in 30,000 sale, closing 19,000. M5: out 5,000 drying and storage, closing 14,000. M6: in 25,000 sale, closing 39,000.

 Check: 10 - 9 - 8 - 4 + 30 - 5 + 25 = 39.

 Drying and storage spending sits between sales, which is exactly when the cash is available to fund it.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 18, 'Regional variation notes',
 'Highlands: late harvest in wet conditions raises risk; plan drying capacity.

 Semi-arid: dry-down is fast, but late harvest and insect damage still matter.

 Lake basin: humidity makes mechanical or raised drying essential.

 Coastal: highest risk; do not store without a moisture check.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 19, 'Worksheet',
 'Write your prevention chain: harvest date target, drying method and surface, moisture target, storage method, inspection interval, sorting step. Check each against what you did last season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 20, 'Mastery checklist',
 'I harvest on time. I dry fast to 13 to 14 percent on a raised surface. I sort damaged grain out. I store dry and inspect fortnightly. I know whether my buyer tests.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 'ciat2017', 'Soil fertility and fertiliser response in East African smallholder systems', 'International Center for Tropical Agriculture (CIAT)', 2017, 'CIAT', 'https://alliancebioversityciat.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 17), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 'fao2018', 'Integrated management of fall armyworm on maize: a guide for farmer field schools in Africa', 'FAO', 2018, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/I8665EN/i8665en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 18), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 'fao2018', 'Integrated management of fall armyworm on maize: a guide for farmer field schools in Africa', 'FAO', 2018, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/I8665EN/i8665en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 19), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 20), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
