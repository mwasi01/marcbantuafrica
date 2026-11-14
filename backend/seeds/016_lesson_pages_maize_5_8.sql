-- ============================================================
-- SEED 016 — Maize content: lessons 5-8 (20 pages each)
-- ============================================================
--   5  Weed Management
--   6  Pests: Fall Armyworm and Stalk Borers
--   7  Diseases and Field Sanitation
--   8  Harvest Timing and Post-Harvest Handling
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/016_lesson_pages_maize_5_8.sql

-- ------------------------------------------------------------
-- Maize lesson 5 — Weed Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 1, 'What weeds actually cost',
 'Weeds compete for water, light and nutrients, and they compete hardest in the first weeks when the crop is small.

 The visible cost is labour. The hidden cost is yield: an unweeded field loses a measurable share of its potential regardless of how much fertiliser was applied.

 Because the loss is silent until harvest, weeding is the operation most often delayed by other work (KALRO, 2020).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 2, 'The critical period',
 'Maize is most vulnerable from emergence to about six weeks. Weeds that establish in that window do damage that later weeding cannot undo.

 Keeping the field clean in the first six weeks, then allowing later weed growth with less concern, is more efficient than uniform attention across the season.

 This is why the first weeding date matters more than how many weedings you do.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 3, 'Methods and their trade-offs',
 'Hand weeding costs labour days and is dependable at small scale. Mechanical weeding is faster but needs row geometry that allows it.

 Herbicides save labour and time but require correct product, dose, timing and calibration, and repeated use of one mode of action selects for resistance.

 The strongest approach combines two methods: a pre-emergence or early post-emergence herbicide to protect the critical window, then hand weeding of escapes.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 4, 'Worked example: late weeding versus herbicide',
 'Field A: first weeding at three weeks, second at six, cost 12 labour days at 400, which is 4,800. Yield 2,700 kg.

 Field B: first weeding at six weeks, one round, cost 6 days, 2,400. Yield 2,100 kg.

 Field B saved 2,400 and lost 600 kg, worth 27,000 at KES 45. A herbicide programme at about 1,800 per acre can hold the critical window when labour is short, which is a financing decision as much as an agronomic one.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 5, 'What commonly goes wrong',
 'Delaying the first weeding until labour is free. Spraying herbicide on the wrong growth stage and damaging the crop.

 Using a dose below the label rate to save money, which selects resistant weeds and underperforms. Spraying in wind and drifting onto a neighbour crop or a sensitive intercrop.

 And relying on a single herbicide year after year, which builds resistance quietly.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 6, 'What the evidence says',
 'Weed competition trials consistently rank weeds among the largest yield constraints in smallholder maize, with losses ranging from substantial to near-total in unweeded fields depending on weed pressure.

 Integrated approaches, combining cultural control with herbicides where labour is scarce, outperform single methods in both yield and cost.

 Herbicide resistance is documented in key grass weeds, which is why mode-of-action rotation is now standard advice (KALRO, 2020; FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 7, 'Exercises',
 '1. Record the date of your first weeding last season and the crop stage.

 2. Estimate labour days per acre spent weeding.

 3. Price one herbicide programme for your main weed problem.

 4. Identify the dominant weeds in your field.

 5. Write your first-weeding deadline for next season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 8, 'Case study: the field that was weeded twice too late',
 'A farmer weeded at six weeks and again at nine, working hard for the whole season.

 Compared with a neighbouring field weeded at three and six weeks, his yield was 800 kg lower per acre despite a similar total labour spend.

 The timing of the first weeding was the only difference that mattered.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 9, 'Indicative figures',
 'Weeding rounds: commonly two, at about 3 and 6 weeks.

 Labour: 8 to 14 person-days per acre for two rounds.

 Herbicide programme: 1,200 to 2,500 per acre including application labour.

 Yield loss from a missed critical window: commonly 20 to 35 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 10, 'Going deeper: mode of action and resistance',
 'Herbicides are grouped by how they kill plants, called the mode of action. Repeated use of one group selects weeds that survive it.

 The practical rule is to rotate between groups and to combine with non-chemical control. Keep a note of what you sprayed and when; a record is what makes rotation possible.

 Resistance develops slowly and then appears suddenly across a field, so the cost of prevention is much lower than the cost of correction.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 11, 'Glossary',
 'Critical period: the crop stage when weed competition does most damage.

 Pre-emergence: applied before the crop and weeds emerge.

 Post-emergence: applied after emergence.

 Mode of action: the way a herbicide kills the plant.

 Resistance: inherited ability of a weed population to survive a herbicide.

 Escape: a weed that survives a treatment and must be removed by hand.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 12, 'Self-assessment',
 '1. When is maize most vulnerable to weeds? 2. Compute the value of 600 kg at KES 45. 3. Why rotate modes of action? 4. What is a pre-emergence treatment? 5. What is your first-weeding deadline?

 Key: 1. First six weeks after emergence. 2. 27,000. 3. To avoid selecting resistant weeds. 4. Applied before crop and weeds emerge. 5. Any specific date and crop stage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. Define the critical period. 2. Name three weeding methods. 3. What does a mode of action describe? 4. Why is underdosing harmful? 5. True or false: more weeding rounds always beat correct timing.

 Key: 1. The early stage when weed competition hurts most. 2. Hand, mechanical, herbicide. 3. How the herbicide kills plants. 4. It underperforms and selects resistance. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. Weeding costs 4,800 and protects 600 kg. At KES 45, is it worth it? (3)

 2. Labour is unavailable in week three. Name two options. (4)

 3. A field has had the same herbicide for five seasons and weeds survive. What now? (3)

 Key: 1. Yes, 27,000 protected for 4,800. 2. Hire casual labour early or use a herbicide for the critical window. 3. Change mode of action and add hand removal of escapes.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 15, 'Case study: the herbicide that damaged the crop',
 'A farmer sprayed a herbicide at the wrong growth stage and in full sun, and the maize showed leaf scorch within days.

 Yield fell to 1,700 kg against 2,600 in the adjacent field. The product was correct for the weed; the timing and conditions were not.

 Labels exist because the margin between controlling a weed and damaging a crop is narrow.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 16, 'Case study: the group that shared a sprayer',
 'Six farmers pooled the cost of a knapsack sprayer and a calibration session, and agreed a rotation of herbicide groups across the group.

 Labour for weeding fell by half in the critical window, and after three seasons no field showed resistance.

 The saving came from the shared equipment and, more importantly, from the shared rule.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 9,000 land prep, closing -1,000. M2: out 8,000 seed and fertiliser, closing -9,000. M3: out 5,000 first weeding, closing -14,000. M4: out 3,000 second weeding, closing -17,000. M5: in 44,000, closing 27,000. M6: in 8,000, closing 35,000.

 Check: 8 - 9 - 8 - 5 - 3 + 44 + 8 = 35.

 Two weeding outflows land in the months when cash is already negative, which is why weeding is the first thing delayed.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: weeds grow fast in the long rains; the critical window is short and early.

 Semi-arid: weeds compete hardest for scarce moisture; early removal matters even more.

 Lake basin: high weed pressure and a long season; two rounds may not be enough.

 Coastal: rapid growth after rain; consider a pre-emergence treatment where labour is short.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 19, 'Worksheet',
 'Identify your three worst weeds. Record your weeding dates, labour days and cost for last season. Compare with the critical window and write a target date for the first weeding.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 20, 'Mastery checklist',
 'I know my critical window and my first-weeding deadline. I record weeding dates and labour. I can price a herbicide programme against labour. I rotate modes of action.');

-- ------------------------------------------------------------
-- Maize lesson 6 — Pests: Fall Armyworm and Stalk Borers
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 1, 'The two that matter most',
 'Fall armyworm feeds in the whorl and can strip a young crop in days. Stalk borers tunnel into stems and cobs and cause lodging and hidden loss.

 Both are managed by scouting rather than by calendar spraying. Spraying on a schedule wastes money, selects resistance and often misses the stage when the pest is vulnerable.

 The skill is recognising damage early enough to act once, correctly (FAO, 2018).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 2, 'Fall armyworm: what to look for',
 'Look for window-pane feeding on young leaves, moist sawdust-like frass in the whorl, and ragged holes as leaves unfurl.

 The larvae vary in colour and have an inverted Y on the head and four dots in a square on the tail segment.

 Large larvae inside the whorl are much harder to kill, which is why scouting starts within two weeks of emergence.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 3, 'Stalk borers',
 'Borers enter as small larvae, feed on leaves, then tunnel into the stem. Entry holes and frass are visible at the stem base.

 Damage shows as dead hearts in young plants, broken stems later, and tunneled cobs that are easily missed at harvest.

 Control relies on early detection, resistant varieties where available, and destroying crop residues that carry larvae to the next season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 4, 'Worked example: scouting and the threshold',
 'Scout five points per acre, ten plants each. Count plants with fresh whorl damage. Suppose 11 of 50 plants show damage, which is 22 percent.

 The usual action threshold in the whorl stage is around 20 percent of plants damaged. At 22 percent, one targeted spray is justified.

 If the count were 6 of 50, at 12 percent, no spray: the cost of 1,500 would not be recovered and beneficial insects would be lost.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 5, 'What commonly goes wrong',
 'Spraying on a fixed calendar rather than on a count. Spraying large larvae that are already inside the whorl where the spray does not reach.

 Using the same active ingredient every season. Spraying in the heat of the day when the larvae are hidden.

 And ignoring residues, which carry borers and diseases into the next crop.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 6, 'What the evidence says',
 'Integrated pest management research shows that scouting-based decisions reduce spray frequency without reducing yield, because most fields do not reach the threshold.

 Fall armyworm has developed resistance to several active ingredients in parts of Africa, which makes rotation of modes of action an economic necessity, not a principle.

 Residue management and varietal choice remain the most durable controls for borers (FAO, 2018; CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 7, 'Exercises',
 '1. Scout five points in a field and record damaged plants per ten.

 2. Compute your percentage damage.

 3. Compare with the 20 percent threshold.

 4. Record which product and mode of action you last used.

 5. Plan residue management for after harvest.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 8, 'Case study: the season without a spray',
 'A farmer scouted weekly and found damage under 10 percent for the first month. He delayed spraying and re-scouted.

 Damage peaked at 15 percent, still below threshold, and he never sprayed. Yield was 2,500 kg, comparable with neighbours who sprayed three times.

 He spent the spray budget on a second weeding instead.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 9, 'Indicative figures',
 'Scouting: five points per acre, ten plants per point, weekly from emergence.

 Action threshold in whorl stage: about 20 percent of plants with fresh damage.

 Spray cost: 1,200 to 2,000 per acre per application.

 Yield loss from uncontrolled FAW in a young crop: commonly 20 to 50 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 10, 'Going deeper: why timing beats dose',
 'Fall armyworm larvae feed inside the whorl. A spray that lands on the leaf surface reaches only larvae that come out.

 The most effective window is when larvae are small and still feeding on the surface, which is a matter of days.

 This is why scouting twice a week during the vulnerable stage is worth more than doubling the dose at the wrong moment.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 11, 'Glossary',
 'Scouting: systematic field inspection to count pests or damage.

 Threshold: the damage level at which control pays.

 Frass: insect excrement, a sign of feeding.

 Whorl: the funnel of young leaves at the top of the plant.

 Dead heart: a central shoot killed by borers.

 Mode of action rotation: alternating products that kill pests differently.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 12, 'Self-assessment',
 '1. What is the whorl-stage threshold? 2. How do you scout an acre? 3. Why spray young larvae? 4. Name two borer controls. 5. What is your current scouting schedule?

 Key: 1. About 20 percent of plants with fresh damage. 2. Five points, ten plants each. 3. They feed on the surface where spray reaches. 4. Resistant varieties and residue destruction. 5. Any weekly schedule from emergence.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Name the two major maize pests in this lesson. 2. What does frass indicate? 3. What is a dead heart? 4. Why rotate modes of action? 5. True or false: spraying weekly guarantees a good harvest.

 Key: 1. Fall armyworm and stalk borers. 2. Active feeding. 3. A shoot killed by a borer. 4. To slow resistance. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. Of 50 plants, 11 have fresh damage. Spray or not, and why? (5)

 2. Neighbours spray every week regardless. Give two arguments against. (5)

 Key: 1. Spray, because 22 percent exceeds the 20 percent threshold. 2. Cost without yield benefit, and resistance selection, plus loss of beneficial insects.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 15, 'Case study: the spray that arrived late',
 'A farmer noticed damage but waited for a market day to buy spray. By the time he applied it, most larvae were large and inside the whorl.

 Two applications gave little control and the field yielded 1,600 kg. An earlier single treatment would have cost less and worked better.

 Detection without a plan to act is only observation.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 16, 'Case study: residues and the next season',
 'A group agreed to chop and incorporate maize residues after harvest instead of leaving them standing.

 The following season borer damage fell noticeably across the group fields, and two members avoided a spray entirely.

 The control cost nothing but a labour decision made after harvest.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 7,000. M1: out 8,000 land prep, closing -1,000. M2: out 9,000 seed and fertiliser, closing -10,000. M3: out 4,000 weeding, closing -14,000. M4: out 2,500 spray, closing -16,500. M5: in 45,000, closing 28,500. M6: in 7,000, closing 35,500.

 Check: 7 - 8 - 9 - 4 - 2.5 + 45 + 7 = 35.5.

 A scouting decision can remove the 2,500 outflow entirely, which is worth more in a deficit month than the same money in a surplus month.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: FAW pressure varies by season; scouting still governs.

 Semi-arid: borer pressure can be higher in stressed crops.

 Lake basin: sustained pressure across a longer season, so weekly scouting is essential.

 Coastal: heat speeds the pest lifecycle; check twice weekly in the vulnerable stage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 19, 'Worksheet',
 'Scout a field this week: five points, ten plants each, record damage percentage. Write whether you would spray and why. Record the active ingredient you used last season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 20, 'Mastery checklist',
 'I scout rather than assume. I know my threshold. I act within days of detection. I rotate modes of action. I manage residues after harvest.');

-- ------------------------------------------------------------
-- Maize lesson 7 — Diseases and Field Sanitation
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 1, 'Diseases that change a season',
 'Maize diseases rarely announce themselves like pests. They show as streaks, lesions, rust pustules or mouldy ears, and their cost appears at harvest as lower weight and poorer quality.

 The four that matter most in the region are maize streak virus, grey leaf spot, rusts, and ear rots that produce mycotoxins.

 Most are managed before planting, through variety choice, rotation and residue handling (CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 2, 'Recognising the common ones',
 'Maize streak: pale broken streaks along leaves, stunting, often from early infection and spread by leafhoppers.

 Grey leaf spot: long rectangular grey lesions that blight leaves from the lower canopy upward in humid conditions.

 Rust: small orange-brown pustules on leaves. Ear rots: pink, white or green mould on cobs, sometimes with no visible sign until shelling.

 Diagnosis matters because treatments differ, and for viruses there is no cure once infected.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 3, 'Sanitation and rotation',
 'Many pathogens survive in crop residues. Chopping and incorporating or removing residues reduces the inoculum that starts the next season.

 Rotation with a non-host crop breaks the cycle for residue-borne diseases.

 Resistant varieties are the most reliable control, and their advantage is largest exactly in the seasons when disease pressure is high.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 4, 'Worked example: the resistant variety',
 'A susceptible variety yields 1,800 kg in a high-pressure season and 2,600 in a low-pressure one.

 A resistant variety costs 200 more per kilogram of seed, about 500 per acre, and yields 2,500 in the high-pressure season and 2,600 in the low-pressure one.

 Across two seasons the resistant choice returns about 2,000 more per acre, while removing the catastrophic year. Stability has value beyond the average (CIMMYT, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 5, 'What commonly goes wrong',
 'Treating a viral disease with a fungicide, which does nothing. Identifying disease by colour alone without checking the pattern.

 Leaving infected residues in the field. Planting the same susceptible variety every season because it performed once.

 And storing mouldy grain with clean grain, which spreads contamination.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 6, 'What the evidence says',
 'Breeding for resistance to maize streak and grey leaf spot has produced large and stable yield gains where those diseases are endemic, and resistance is the primary control for viral diseases.

 Residue management and rotation reduce inoculum for residue-borne pathogens, with the strongest effects where maize follows maize.

 Ear rots require attention beyond yield, because mycotoxins affect both market access and human health (CIMMYT, 2019; FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 7, 'Exercises',
 '1. Inspect ten plants and record any lesions or streaks.

 2. Photograph symptoms and compare with a reference guide.

 3. Note your variety disease ratings.

 4. Write your residue plan for after harvest.

 5. Check stored grain for mould.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 8, 'Case study: the streak that spread',
 'A farmer replanted with seed saved from an infected field. The following season, streak appeared within three weeks across the block.

 Leafhopper pressure was high and infection was early. Yield was 900 kg against 2,400 in a field with certified resistant seed.

 Saving seed had saved a few hundred shillings and cost most of the crop.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 9, 'Indicative figures',
 'Maize streak, early infection: yield loss commonly 30 to 70 percent.

 Grey leaf spot in humid highlands: 10 to 30 percent loss on susceptible varieties.

 Ear rots: yield loss modest, market and health impact large.

 Resistant seed premium: about 5 to 15 percent over susceptible varieties.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 10, 'Going deeper: mycotoxins and why ears matter',
 'Some ear rots produce mycotoxins, particularly aflatoxin, which are not removed by cooking and are regulated in food trade.

 Visible mould is a warning but not a reliable test: contamination can be present with little visible sign.

 Prevention is the only practical control: resistant varieties where available, timely harvest, rapid drying and dry storage. This links directly to the next lesson and to lesson 20.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 11, 'Glossary',
 'Inoculum: the pathogen material that starts an infection.

 Lesion: a visibly damaged area on a leaf or stem.

 Residue-borne: surviving in crop remains between seasons.

 Mycotoxin: a toxin produced by moulds, harmful to health.

 Vector: an organism that spreads a pathogen, such as a leafhopper.

 Resistance (plant): the ability of a variety to limit disease damage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 12, 'Self-assessment',
 '1. Name two residue-borne diseases. 2. Why does fungicide not cure streak? 3. What does the resistant variety example show? 4. Why do ear rots matter beyond yield? 5. What is your residue plan?

 Key: 1. Grey leaf spot, ear rots. 2. It is viral. 3. Stability is worth more than average yield. 4. Mycotoxins affect health and market access. 5. Any concrete plan for residues after harvest.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 13, 'Quiz A: recall (5 marks)',
 '1. Name three maize diseases. 2. What spreads maize streak? 3. What do grey leaf spot lesions look like? 4. What is inoculum? 5. True or false: mouldy grain can be mixed with clean grain if dried.

 Key: 1. Streak, grey leaf spot, rust or ear rots. 2. Leafhoppers. 3. Long rectangular grey lesions. 4. Pathogen material that starts infection. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 14, 'Quiz B: application (10 marks)',
 '1. Susceptible 1,800 vs resistant 2,500 in a bad season, at 500 extra seed cost. Worth it? (5)

 2. A field has had maize for six seasons and shows leaf spot early. Name two actions. (5)

 Key: 1. Yes, 700 kg at 45 is 31,500 against 500. 2. Rotate and manage residues, and choose a resistant variety.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 15, 'Case study: the mouldy harvest that lost a buyer',
 'A farmer harvested late and dried poorly. Visible mould appeared on part of the harvest.

 A buyer testing for aflatoxin rejected the whole lot, not only the visibly affected bags.

 The loss was total for that consignment, and the cost of prevention had been a few days of proper drying.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 16, 'Case study: residue management across a group',
 'A cooperative agreed that all members would chop and incorporate residues after harvest and would not burn them.

 Two seasons later, early-season leaf spot pressure was visibly lower across the group, and members reported fewer fungicide applications.

 The intervention cost labour, not money, and worked because it was coordinated.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 9,000 land prep, closing 1,000. M2: out 8,000 inputs, closing -7,000. M3: out 4,000 weeding, closing -11,000. M4: out 1,500 spray, closing -12,500. M5: in 43,000, closing 30,500. M6: in 7,000, closing 37,500.

 Check: 10 - 9 - 8 - 4 - 1.5 + 43 + 7 = 37.5.

 Disease control spending is small and mostly preventive, which is why it is easy to skip and expensive to skip.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 18, 'Regional variation notes',
 'Highlands: grey leaf spot and rust pressure; choose resistant varieties.

 Mid-altitude: streak pressure with leafhoppers; certified resistant seed pays.

 Semi-arid: lower foliar disease, higher ear rot risk if harvest is late.

 Coastal: humidity raises ear rot and storage mould risk sharply.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 19, 'Worksheet',
 'Record your variety name and its disease ratings. Inspect a field and note symptoms. Write your residue plan and your harvest date target to reduce ear rot risk.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 20, 'Mastery checklist',
 'I know the main diseases and their symptoms. I choose varieties for resistance. I manage residues. I harvest and dry to prevent ear rots. I never mix mouldy grain with clean grain.');

-- ------------------------------------------------------------
-- Maize lesson 8 — Harvest Timing and Post-Harvest Handling
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 1, 'The harvest decision',
 'Harvest too early and grain is wet, light and prone to mould. Harvest too late and you lose grain to lodging, birds, rodents and shattering.

 The target is physiological maturity, when the black layer forms at the base of the kernel, followed by field drying to a safe moisture for storage.

 Timing is a management decision with a measurable cost either way (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 2, 'Moisture and weight',
 'Grain is sold by weight, but water is not grain. At 30 percent moisture, 3,000 kg of fresh grain contains only about 2,100 kg of dry matter.

 Drying to 13 or 14 percent brings the saleable weight to roughly 2,440 kg. Selling wet grain means selling water at grain prices, and buyers know it.

 Safe storage moisture for maize is usually quoted as 13 to 14 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 3, 'Field losses at harvest',
 'Shattering, lodging, animal damage and incomplete picking all remove grain before it reaches the store.

 Losses rise quickly when harvest is delayed past maturity, and they are uneven, so they are rarely noticed.

 Harvesting at the right moisture and completing the job quickly is the cheapest loss control available.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 4, 'Worked example: the cost of a late harvest',
 'Harvest at maturity: 2,700 kg at 45 is 121,500.

 Harvest three weeks late: field loss of 10 percent and some quality downgrade. Weight falls to 2,430 kg and the price to 43, giving 104,490.

 The delay cost about 17,000, against a labour saving of perhaps 2,000 from waiting for a quieter week.

 The arithmetic is almost always against waiting (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 5, 'What commonly goes wrong',
 'Harvesting on a fixed date regardless of crop condition. Leaving harvested cobs in a heap where they heat and mould.

 Drying on bare ground where it picks up soil and moisture. Bagging grain before it is dry.

 And using the same bags for contaminated and clean grain.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 6, 'What the evidence says',
 'Post-harvest loss studies in sub-Saharan Africa commonly estimate grain losses of 10 to 20 percent between harvest and consumption, with drying and storage the largest contributors.

 Losses are frequently higher than farmers estimate because they are spread across many small steps rather than one visible event.

 Interventions that improve drying and storage return more per shilling than most production interventions (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 7, 'Exercises',
 '1. Record your harvest date and the crop stage.

 2. Estimate moisture by hand or meter.

 3. Weigh a sample before and after drying.

 4. Measure loss by counting dropped cobs in a square metre.

 5. Write your target harvest moisture and date.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 8, 'Case study: the heap that heated',
 'A farmer harvested at high moisture and left the cobs in a heap for a week while arranging transport.

 The centre of the heap heated, mould developed, and about a fifth of the harvest was rejected at sale.

 The harvest itself had been on time. The handling after it was not.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 9, 'Indicative figures',
 'Physiological maturity: black layer visible at kernel base.

 Harvest moisture: commonly 20 to 30 percent; dry to 13 to 14 for storage.

 Field loss from a three-week delay: commonly 5 to 15 percent.

 Drying cost: small compared with the value of a rejected consignment.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 10, 'Going deeper: measuring moisture without a meter',
 'A moisture meter is best, and many extension offices and buyers have one.

 Without a meter, use the salt test or the bottle test with dry salt, which indicates roughly whether grain is dry enough for storage, and the thumb-nail test as a rough field check.

 Any indicator is better than assumption, and a cheap meter pays for itself in one avoided rejection.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 11, 'Glossary',
 'Physiological maturity: when the crop stops filling grain.

 Black layer: the dark seal at the kernel base marking maturity.

 Moisture content: water as a percentage of grain weight.

 Field loss: grain lost before storage.

 Dry matter: the grain substance excluding water.

 Safe storage moisture: the level below which mould is unlikely (13 to 14 percent for maize).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 12, 'Self-assessment',
 '1. What marks physiological maturity? 2. What is safe storage moisture for maize? 3. Compute dry matter in 3,000 kg at 30 percent moisture. 4. What did the late harvest cost in the example? 5. What is your target harvest moisture?

 Key: 1. The black layer. 2. 13 to 14 percent. 3. 2,100 kg. 4. About 17,000. 5. Any specific figure you will test.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 13, 'Quiz A: recall (5 marks)',
 '1. Define physiological maturity. 2. Why is selling wet grain costly? 3. Name two causes of field loss. 4. What moisture is safe for storage? 5. True or false: harvested cobs are safe in a heap.

 Key: 1. When grain filling stops. 2. You sell water at grain prices and risk mould. 3. Shattering, lodging, animals. 4. 13 to 14 percent. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 14, 'Quiz B: application (10 marks)',
 '1. Harvest at 2,700 kg versus a delayed 2,430 kg at a lower price. Compute the loss at 45 and 43. (6)

 2. A farmer dries on bare ground. Give two problems. (4)

 Key: 1. 121,500 against 104,490, a loss of about 17,000. 2. Soil and moisture contamination, and uneven drying that leads to mould.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 15, 'Case study: the wet bags',
 'A farmer bagged grain at an estimated 18 percent moisture because rain threatened.

 Within weeks the grain heated, cobs moulded and the lot was downgraded. Drying after bagging had been assumed rather than done.

 The decision to bag early converted a harvest problem into a total consignment problem.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 16, 'Case study: the shared drying floor',
 'A group built a raised, ventilated drying floor and shared it, with a simple rule that no grain was bagged above 14 percent.

 Rejections fell to almost zero and the group negotiated a small price premium for consistent quality.

 The investment was modest and the return came through price, not volume.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: out 10,000 land prep, closing -1,000. M2: out 8,000 inputs, closing -9,000. M3: out 5,000 weeding, closing -14,000. M4: in 20,000 early sales, closing 6,000. M5: in 30,000, closing 36,000. M6: in 5,000, closing 41,000.

 Check: 9 - 10 - 8 - 5 + 20 + 30 + 5 = 41.

 Early sales reduce the cash gap but can reduce price. The trade is explicit only when both the cash table and the price table are in front of you.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 18, 'Regional variation notes',
 'Highlands: late harvest coincides with long rains; drying is harder and mould risk higher.

 Semi-arid: rapid dry-down, but risk of over-drying and shattering if harvest is late.

 Lake basin: humid conditions demand artificial drying or very careful timing.

 Coastal: highest mould pressure; harvest promptly and dry fast.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 19, 'Worksheet',
 'Plan your harvest: target date, expected moisture, drying method, and where grain will be stored. Measure moisture at harvest and record it. Note any loss you observed.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 20, 'Mastery checklist',
 'I harvest at maturity, not convenience. I measure moisture before bagging. I dry on a clean raised surface. I know my field losses. I never mix wet or mouldy grain with dry grain.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 5), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 'fao2018', 'Integrated management of fall armyworm on maize: a guide for farmer field schools in Africa', 'FAO', 2018, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/I8665EN/i8665en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 6), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 7), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 8), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');
