-- ============================================================
-- SEED 020 — Maize content: lessons 21-24 (20 pages each)
-- ============================================================
--   21  Threshing, Shelling and Grain Quality
--   22  Storage Structures and Hermetic Technology
--   23  Mechanisation and Machinery Decisions
--   24  Aggregation, Contracts and Market Timing
--
-- Final maize batch: completes the course at 24 lessons / 480 pages.
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/020_lesson_pages_maize_21_24.sql

-- ------------------------------------------------------------
-- Maize lesson 21 — Threshing, Shelling and Grain Quality
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 1, 'Quality is decided before the buyer sees it',
 'Grain quality is set by moisture at shelling, the shelling method, and how the grain is cleaned afterwards.

 Broken grain, chaff, dust and stones all reduce price, and most of the damage is done in a few hours of shelling.

 A load that leaves the farm clean and intact is worth more than the same weight of cracked, dirty grain (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 2, 'Moisture at shelling',
 'Shelling very dry grain increases cracking and broken kernels. Shelling wet grain smears and bruises it, and the grain then needs immediate drying.

 The window that balances the two is narrow, which is why moisture measurement before shelling matters.

 Hand shelling causes less breakage but is slow and costly in labour at scale.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 3, 'Cleaning and grading',
 'Cleaning removes chaff, dust, stones and light material. Grading separates broken grain and foreign matter that buyers deduct for.

 Simple sieving and winnowing at home can move a load up a grade at almost no cost.

 Clean grain also stores better, because dust and broken kernels attract insects and mould.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 4, 'Worked example: shelling moisture and breakage',
 'Shelling at 13 percent moisture produced about 4 percent broken grain; shelling at 17 percent produced about 1.5 percent.

 On 2,700 kg that is 108 kg against 40 kg, a difference of 68 kg, worth 3,060 at KES 45.

 But grain shelled at 17 percent must be dried within days, and the drying cost plus mould risk usually exceeds 3,060. The drier option is better in most seasons, provided shelling is done carefully.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 5, 'What commonly goes wrong',
 'Shelling at any moisture that happens to be available. Running a motorised sheller at full speed regardless of grain condition.

 Skipping cleaning because the buyer will clean it anyway, and paying for that in deductions.

 And storing dirty grain, which stores badly and loses grade in the store.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 6, 'What the evidence says',
 'Post-harvest studies identify threshing and shelling as a significant source of physical grain damage, which reduces both storage life and market value.

 Cleaning and grading consistently raise realised prices where buyers specify quality, often by more than the cost of the operation.

 Mechanical damage also increases susceptibility to insects and mould in storage (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 7, 'Exercises',
 '1. Measure moisture before shelling.

 2. Inspect a sample for broken grain percentage.

 3. Check your sheller settings and speed.

 4. Clean a sample and compare grade.

 5. Ask your buyer what deductions apply.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 8, 'Case study: the sheller set too fast',
 'A farmer hired a motorised sheller and ran it at maximum speed to finish before rain.

 Broken grain reached about 8 percent and the buyer deducted two grades. The load sold at 38 instead of 45.

 The machine had done exactly what was asked. The setting, not the machine, caused the loss.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 9, 'Indicative figures',
 'Broken grain above 2 percent: commonly deducted by buyers.

 Shelling moisture: ideally 15 to 18 percent, then dry to 13 to 14 for storage.

 Cleaning cost: labour and a sieve, often under 500 per tonne.

 Grade difference: commonly 5 to 15 percent of price.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 10, 'Going deeper: what buyers actually measure',
 'Buyers typically assess moisture, foreign matter, broken grain, discolouration and, increasingly, aflatoxin.

 Each has a threshold and a deduction rate. Knowing the thresholds lets you decide whether cleaning or drying is worth doing before delivery.

 Ask for the specification in writing; it is the difference between negotiating and guessing.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 11, 'Glossary',
 'Shelling: removing grain from the cob.

 Broken grain: kernels split during shelling or handling.

 Foreign matter: stones, chaff and dust in a load.

 Grade: a quality class with price consequences.

 Winnowing: separating light material using air.

 Deduction: a price or weight reduction for quality faults.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 12, 'Self-assessment',
 '1. What happens when grain is shelled too dry? 2. What happens at high moisture? 3. Compute the value of 68 kg at 45. 4. What do buyers measure? 5. What is your broken grain percentage?

 Key: 1. More cracking and breakage. 2. Smearing, bruising and immediate drying need. 3. 3,060. 4. Moisture, foreign matter, broken grain, discolouration, aflatoxin. 5. Any figure from your own sample.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 13, 'Quiz A: recall (5 marks)',
 '1. Define broken grain. 2. Why does cleanliness pay? 3. What is winnowing? 4. Name two buyer deductions. 5. True or false: the buyer will clean it, so cleaning is wasted effort.

 Key: 1. Split kernels. 2. It avoids deductions and stores better. 3. Separating light material with air. 4. Moisture, foreign matter. 5. False, you pay for it in price.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 14, 'Quiz B: application (10 marks)',
 '1. 4 percent broken on 2,700 kg. How many kg and what value at 45? (4)

 2. Shelling wet reduces breakage. Why is it still risky? (6)

 Key: 1. 108 kg, 4,860. 2. The grain must be dried immediately or it moulds, and drying costs plus risk usually exceed the breakage saved.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 15, 'Case study: the dirty load',
 'A farmer delivered grain with visible chaff and stones because cleaning took an extra day.

 The buyer deducted 8 percent, which on 2,700 kg cost about 9,720, far more than the day of labour.

 Cleaning would have taken four hours and paid for itself several times over.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 16, 'Case study: the shared cleaner',
 'A group bought a simple cleaner and grader and charged a small fee per bag.

 Members delivered cleaner grain, obtained better prices, and the machine paid for itself in one season.

 The fee also funded maintenance, which is what usually fails in shared equipment.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 9,000 land prep, closing -1,000. M2: out 9,000 inputs, closing -10,000. M3: out 4,000 weeding, closing -14,000. M4: out 2,000 shelling, closing -16,000. M5: in 45,000, closing 29,000. M6: in 7,000, closing 36,000.

 Check: 8 - 9 - 9 - 4 - 2 + 45 + 7 = 36.

 Shelling is a small outflow that determines the price of the largest inflow.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 18, 'Regional variation notes',
 'Highlands: humid harvest; shelling must be followed by fast drying.

 Semi-arid: dry grain breaks easily; check moisture before shelling.

 Lake basin: two harvests; calibrate the sheller each time.

 Coastal: high humidity; cleaning and drying both matter greatly.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 19, 'Worksheet',
 'Measure moisture before your next shelling, inspect for broken grain, and record the buyer deductions you actually incurred last season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 20, 'Mastery checklist',
 'I shell at the right moisture. I control sheller speed. I clean and grade before selling. I know the buyer specification. I record deductions.');

-- ------------------------------------------------------------
-- Maize lesson 22 — Storage Structures and Hermetic Technology
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 1, 'Choosing a store for your actual volume',
 'Storage options range from bags in a room to metal silos, hermetic liners and improved cribs.

 The right choice depends on four things: how much you store, for how long, in what climate, and how much you can invest.

 Buying capacity you do not fill is as wasteful as having none (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 2, 'The options compared',
 'Bags in a ventilated room: cheapest, but losses from insects and rodents are highest.

 Hermetic liners: sealed bags that remove oxygen, excellent for small and medium volumes, reusable.

 Metal silos: durable and rodent-proof, best at a fixed volume above about a tonne, higher initial cost.

 Improved cribs: useful for on-cob drying, less suitable for long-term grain storage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 3, 'How hermetic storage works',
 'The liner or container is sealed with grain inside. Insects consume the oxygen and die, and mould growth stops if the grain was dry at sealing.

 It only works if the grain is dry and the seal is intact. A puncture or a damp load defeats it completely.

 Liners can be reused for several seasons if handled carefully and kept away from rodents.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 4, 'Worked example: cost per season',
 '3,000 kg stored six months. Bags in a room: about 8 percent loss, 240 kg, worth 10,800.

 Hermetic liners: 34 liners at 250 is 8,500, reusable for about three seasons, so about 2,830 per season, plus 1 percent loss, 30 kg worth 1,350. Total about 4,180.

 Saving about 6,600 per season, and the advantage grows if the price rises while the grain is stored.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 5, 'What commonly goes wrong',
 'Buying a silo and filling it with wet grain. Sealing a liner with a puncture or a poor tie.

 Storing in a room that heats up or leaks. And building capacity for a harvest larger than you ever store.

 The most common failure is the mismatch between the store and the moisture of what goes into it.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 6, 'What the evidence says',
 'Hermetic storage trials across Africa report losses below 2 percent over months of storage, against substantially higher losses in conventional bags, without chemical treatment.

 Metal silos show similar protection where sealed and kept dry, with the advantage of rodent resistance.

 Adoption studies find the constraint is upfront cost and correct use, not effectiveness (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 7, 'Exercises',
 '1. Measure your typical stored volume.

 2. Estimate your current loss rate.

 3. Price a hermetic option and a silo option.

 4. Compute cost per tonne per season for each.

 5. Decide and write the reason.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 8, 'Case study: the silo that solved rodents',
 'A farmer lost grain every season to rats despite cats and traps. He bought a one-tonne metal silo and filled it with dry grain.

 Rodent losses in the silo stopped entirely. Two seasons later he bought a second silo from the saved grain.

 The investment was justified by one specific loss that bags could not solve.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 9, 'Indicative figures',
 'Bags, six months: 8 to 15 percent loss.

 Hermetic liners: under 2 percent, reusable about three seasons.

 Metal silo, one tonne: roughly 15,000 to 25,000, life 10 to 15 years.

 Losses worth targeting first: insects, rodents, moisture.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 10, 'Going deeper: capacity planning',
 'Compute your realistic maximum stored volume, not your best harvest.

 Then decide whether to invest in capacity for that volume or to sell the surplus at harvest and store only what you will hold.

 A store used at 40 percent of capacity has a much longer payback than the same store full, which changes the decision entirely.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 11, 'Glossary',
 'Hermetic: sealed so that oxygen is excluded.

 Silo: a rigid container for bulk grain.

 Crib: a structure for drying and storing cobs.

 Capacity: the volume a store can hold.

 Payback: the time for savings to equal the investment.

 Seal integrity: whether a container remains airtight.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 12, 'Self-assessment',
 '1. Name three storage options. 2. When does hermetic storage fail? 3. Compute the per-season cost of liners from the example. 4. Why does capacity planning matter? 5. What is your stored volume?

 Key: 1. Bags, hermetic liners, silos. 2. If the grain is wet or the seal is broken. 3. About 2,830. 4. An underused store lengthens payback. 5. Any measured figure.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 13, 'Quiz A: recall (5 marks)',
 '1. Define hermetic. 2. What is a crib for? 3. Name two losses storage prevents. 4. Why are silos rodent-proof? 5. True or false: any store is better than no store.

 Key: 1. Sealed against oxygen. 2. Drying and storing cobs. 3. Insects, rodents, moisture. 4. Rigid metal construction. 5. False, only if used correctly and filled.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 14, 'Quiz B: application (10 marks)',
 '1. Bags lose 8 percent on 3,000 kg. Value at 45? (3)

 2. Liners cost 8,500 over three seasons. Annual cost? (3)

 3. Which is cheaper per season, and by how much? (4)

 Key: 1. 240 kg, 10,800. 2. About 2,830. 3. Liners, by roughly 8,000 before counting their lower loss.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 15, 'Case study: the silo filled with damp grain',
 'A farmer bought a silo and filled it with grain at about 16 percent moisture, expecting the silo to protect it.

 The centre heated, mould developed, and the batch was unusable. The silo had done its job: it kept the moisture in.

 Storage protects dry grain. It cannot make wet grain dry.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 16, 'Case study: the group liner purchase',
 'A group bought liners in bulk, cutting the unit cost by about a third, and set a rule that members had to show a moisture reading before receiving liners.

 Losses fell sharply and the group negotiated a storage premium with a buyer who valued consistency.

 The bulk purchase and the moisture rule were both necessary.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: out 9,000 land prep, closing 3,000. M2: out 8,000 inputs, closing -5,000. M3: out 4,000 weeding, closing -9,000. M4: out 0, closing -9,000. M5: in 40,000, closing 31,000. M6: in 8,000, closing 39,000.

 Check: 12 - 9 - 8 - 4 + 0 + 40 + 8 = 39.

 Storage investment is easiest to fund from the first sale, which is why many farmers buy liners after harvest rather than before.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 18, 'Regional variation notes',
 'Highlands: damp; hermetic and well-ventilated stores both help.

 Semi-arid: rodents and insects dominate; silos perform well.

 Lake basin: humidity demands sealed storage.

 Coastal: highest risk; store dry and inspect often.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 19, 'Worksheet',
 'Record your stored volume, current method and loss estimate. Price two alternatives and compute cost per tonne per season. Decide which loss you are buying protection against.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 20, 'Mastery checklist',
 'I store only dry grain. I know my realistic volume. I can compare storage cost per season. I inspect regularly. My store matches my harvest.');

-- ------------------------------------------------------------
-- Maize lesson 23 — Mechanisation and Machinery Decisions
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 1, 'When a machine pays',
 'A machine pays when it does something labour cannot do in the time available: planting on time, shelling before rain, spraying a large area quickly.

 It rarely pays when it substitutes for labour that is available and affordable.

 Timeliness is usually the real justification, not labour saving (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 2, 'Own, hire or contractor',
 'Hiring shifts the capital cost to someone else and suits occasional use.

 Owning gives control and availability at the critical moment, at the cost of depreciation, maintenance and underuse.

 Contractors sit between the two: machinery plus operator, priced per hectare, with scheduling risk.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 3, 'The costs people forget',
 'Depreciation, repairs, fuel, insurance, storage and the operator time are all part of ownership.

 Underuse is the largest hidden cost: a machine used 30 days a year still costs the same as one used 100 days.

 Utilisation is the variable that decides whether ownership makes sense.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 4, 'Worked example: own a sheller or hire one',
 'A sheller costs 120,000 over 10 years, which is 12,000 per year, plus about 4,000 in repairs, so 16,000 fixed per year.

 Hired shelling costs about 2,000 per acre.

 At three acres, hiring costs 6,000 against 16,000 owning: hire. At ten acres, hiring costs 20,000 against 16,000 owning: own, before fuel and labour.

 Break-even acres equal fixed cost divided by hired cost per acre, about eight acres here.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 5, 'What commonly goes wrong',
 'Buying for status rather than for a bottleneck. Counting only the purchase price and ignoring running costs.

 Buying capacity for the best year rather than the typical one. And failing to plan maintenance, so the machine is broken exactly when it is needed.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 6, 'What the evidence says',
 'Mechanisation studies in smallholder systems consistently identify utilisation as the main determinant of whether machinery pays.

 Timeliness benefits are real and often large, but they accrue only where labour or scheduling is the binding constraint.

 Shared ownership and service provision spread capital costs and raise utilisation, which is why they are common where machinery is adopted (Kay et al., 2019; IFAD, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 7, 'Exercises',
 '1. Identify the operation where timeliness costs you most.

 2. Price hiring it for a season.

 3. Price owning it, with depreciation and repairs.

 4. Compute break-even acres.

 5. Decide.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 8, 'Case study: the sprayer bought for one season',
 'A farmer bought a boom sprayer to handle a weed outbreak in one bad season.

 In the following two seasons, the field was small enough to hand-spray, and the machine sat unused while depreciating.

 The purchase solved a one-season problem with a ten-year cost.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 9, 'Indicative figures',
 'Shelling: 1,500 to 2,500 per acre hired.

 Ploughing: 3,000 to 6,000 per acre hired.

 Break-even acres: fixed annual cost divided by hired cost per acre.

 Utilisation target for owned equipment: as high as possible, often via sharing or service work.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 10, 'Going deeper: the timeliness value',
 'Assign a value to a week of delay: if a week costs 10 percent of yield, on 2,700 kg at 45 that is about 12,000 per acre.

 Machinery that saves that week is worth up to 12,000 per acre in that year, which can justify ownership even where labour is available.

 When there is no delay to avoid, the same machine is a cost with no benefit.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 11, 'Glossary',
 'Depreciation: the annual cost of an asset spread over its life.

 Utilisation: the share of an asset capacity actually used.

 Contracting: hiring machinery with an operator.

 Break-even acres: the area at which owning costs the same as hiring.

 Timeliness: the value of doing an operation at the right time.

 Fixed cost: a cost incurred whether or not the machine is used.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 12, 'Self-assessment',
 '1. When does a machine pay? 2. Name three ownership costs. 3. Compute break-even acres in the example. 4. What is timeliness worth? 5. What is your worst timing bottleneck?

 Key: 1. When timeliness or capacity is the constraint. 2. Depreciation, repairs, fuel, insurance. 3. About eight acres. 4. Up to the value of the yield saved by being on time. 5. Any operation identified from your own season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 13, 'Quiz A: recall (5 marks)',
 '1. Define utilisation. 2. What is contracting? 3. Why is underuse costly? 4. Name two running costs. 5. True or false: owning is cheaper than hiring at any scale.

 Key: 1. Share of capacity used. 2. Hiring machinery with an operator. 3. Fixed costs are spread over less work. 4. Fuel, repairs. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 14, 'Quiz B: application (10 marks)',
 '1. Fixed cost 16,000 per year, hiring 2,000 per acre. Compute break-even acres. (4)

 2. You farm three acres. Own or hire, and why? (3)

 3. What would change the answer? (3)

 Key: 1. Eight acres. 2. Hire, because 6,000 is below 16,000. 3. Shared ownership, contract work for neighbours, or a larger area.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 15, 'Case study: the tractor that arrived late',
 'A group bought a second-hand tractor to guarantee timely land preparation. It broke down in the first season and the repair took three weeks, arriving after the planting window had closed for two members. Ownership had transferred the scheduling risk to the group without transferring the maintenance capacity.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 16, 'Case study: the shared sheller that paid',
 'Eight farmers shared a sheller, with a rota and a maintenance fund of 200 per user per season.

 Utilisation reached about 40 days a year, the machine was serviced before each season, and each farmer shelled within two days of harvest.

 The fund was what kept it working, more than the machine itself.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 17, 'Worked six-month cash flow',
 'Opening 15,000. M1: out 10,000 land prep, closing 5,000. M2: out 8,000 inputs, closing -3,000. M3: out 4,000 weeding, closing -7,000. M4: out 5,000 machine, closing -12,000. M5: in 45,000, closing 33,000. M6: in 7,000, closing 40,000.

 Check: 15 - 10 - 8 - 4 - 5 + 45 + 7 = 40.

 A machine purchase lands in the same month as other pre-harvest costs, which is why financing it needs its own plan.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 18, 'Regional variation notes',
 'Highlands: small plots, so hiring and sharing usually beat ownership.

 Semi-arid: timely planting is critical; contractor scheduling is the risk.

 Lake basin: two seasons raise utilisation and make ownership more viable.

 Peri-urban: labour is expensive, so mechanisation pays sooner.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 19, 'Worksheet',
 'List the operations where a week of delay costs you most. For the top one, compute hired cost, owned cost and break-even acres. Decide.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 20, 'Mastery checklist',
 'I know my timeliness bottleneck. I compare owning with hiring on break-even acres. I include running costs. I plan maintenance before the season, not during it.');

-- ------------------------------------------------------------
-- Maize lesson 24 — Aggregation, Contracts and Market Timing
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 1, 'Why volume changes the conversation',
 'A single farmer with two tonnes negotiates from weakness; a group with thirty tonnes negotiates from a position of supply.

 Volume opens buyers who require minimum loads, reduces transport cost per tonne, and makes quality investment worthwhile.

 Aggregation also creates coordination costs, which is why it works best with simple rules and clear records (FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 2, 'Contracts: what to insist on',
 'Written terms with quantity, quality specification, price or pricing formula, delivery date, payment date and penalties.

 A price without a payment date is half a contract. A quality specification without a dispute process is a future argument.

 Read what happens if either side fails to deliver; that is where the risk lives.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 3, 'Timing: the storage versus sale decision',
 'Holding grain is a bet that the price will rise more than storage loss, interest and quality risk.

 The bet can be rational. It is often made without the arithmetic.

 Writing the four numbers before harvest turns it into a decision rather than a hope.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 4, 'Worked example: contract versus spot market',
 'Spot prices over three seasons were 38, 45 and 52, averaging 46.3 but ranging over 14 per kg.

 A contract at a fixed 44 would have returned 118,800 each season on 2,700 kg.

 Spot returned 102,600, 121,500 and 140,400. The contract beat spot in two of three seasons and was far better in the worst one.

 The contract buys stability, not the best average, which is the right trade for a farm that must meet obligations.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 5, 'What commonly goes wrong',
 'Joining a group without rules on quality, weighing and payment. Signing a contract without reading the penalty clauses.

 Selling at harvest because storage was never prepared. And holding grain with no calculation of storage loss and interest.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 6, 'What the evidence says',
 'Aggregation and contract participation studies find price and market-access benefits where quality is specified and enforced.

 Contract farming can transfer risk but also transfers bargaining power, particularly where the buyer is the only outlet.

 Liquidity remains the main reason smallholders sell early, which is why storage, credit and contracts are a package rather than alternatives (FAO, 2017; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 7, 'Exercises',
 '1. Compute your net price from three buyers.

 2. Write the four hold-or-sell numbers for your next harvest.

 3. Ask two buyers for written terms.

 4. Draft the rules your group would need.

 5. Decide your selling plan.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 8, 'Case study: the group without weighing rules',
 'A group aggregated 20 tonnes and sold to a trader who weighed the load on arrival.

 Members disputed the weight, the trader had no interest in resolving it, and the group lost about 6 percent of the value in the argument.

 A simple pre-delivery weighing point and a signed record would have prevented it.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 9, 'Indicative figures',
 'Aggregation premium: commonly 3 to 10 percent over individual farm-gate prices.

 Contract price stability: worth roughly the value of avoided worst-case, not the average.

 Storage gain: must exceed loss, interest and quality risk to be worth holding.

 Group costs: transport, weighing and coordination, typically 2 to 5 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 10, 'Going deeper: the selling plan',
 'Decide before harvest how the crop will be split: a portion sold at harvest for cash, a portion under contract, a portion held against a price rise.

 Three portions with three purposes is more robust than one bet on timing.

 Write the proportions and the reasons. Review at harvest and adjust with evidence.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 11, 'Glossary',
 'Aggregation: pooling produce from several farms.

 Contract: a written agreement on quantity, quality, price and payment.

 Spot market: immediate sale at the prevailing price.

 Penalty clause: a stated consequence for failing to deliver.

 Selling plan: a pre-decided split of the crop between channels.

 Coordination cost: the cost of organising a group activity.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 12, 'Self-assessment',
 '1. Name three benefits of aggregation. 2. What must a contract include? 3. Compute spot revenue at 38 on 2,700 kg. 4. Why did the contract win in two seasons? 5. What is your selling split?

 Key: 1. Volume, transport cost, buyer access. 2. Quantity, quality, price, delivery, payment, penalties. 3. 102,600. 4. It removed the downside in the poor season. 5. Any split with reasons.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 13, 'Quiz A: recall (5 marks)',
 '1. Define aggregation. 2. What is a penalty clause? 3. Name two costs of holding grain. 4. What is a spot market? 5. True or false: the highest average price is always the best choice.

 Key: 1. Pooling produce. 2. A stated consequence for failure to deliver. 3. Storage loss, interest. 4. Immediate sale at the current price. 5. False, stability can be worth more.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 14, 'Quiz B: application (10 marks)',
 '1. Contract 44 versus spot 38, 45, 52 on 2,700 kg. Compute all four revenues. (6)

 2. Which is better and why? (4)

 Key: 1. 118,800 contract; spot 102,600, 121,500, 140,400. 2. Spot has the higher average but the contract protects the downside, which matters for repayment obligations.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 15, 'Case study: the contract with the quality clause',
 'A farmer signed a contract with a strict moisture specification and no drying capacity.

 The load failed the specification, the penalty was applied and the price fell below the spot market he had declined.

 The contract was fine; he had signed a clause his operation could not meet.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 16, 'Case study: the three-way split',
 'A farmer sold 40 percent at harvest, 40 percent under a forward contract and held 20 percent.

 In a year when prices fell, the contract and early sales held the average. In a year when prices rose, the held portion captured some upside.

 No single year was optimal, and no year was a disaster.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 9,000 land prep, closing 1,000. M2: out 9,000 inputs, closing -8,000. M3: out 4,000 weeding, closing -12,000. M4: in 35,000 partial sale, closing 23,000. M5: in 25,000, closing 48,000. M6: in 5,000, closing 53,000.

 Check: 10 - 9 - 9 - 4 + 35 + 25 + 5 = 53.

 A selling plan that brings cash in at month 4 changes the whole shape of the year.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 18, 'Regional variation notes',
 'Highlands: aggregation common; quality premiums accessible.

 Semi-arid: distant markets make aggregation and transport sharing essential.

 Lake basin: strong trader networks; payment risk varies.

 Coastal: export and processor buyers require contracts and quality assurance.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 19, 'Worksheet',
 'Write your selling plan: proportions, channels, timing, and the four hold-or-sell numbers. List what you need to agree with a group before aggregating.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 20, 'Mastery checklist',
 'I know three buyers and their net prices. I read contracts including penalties. I compute hold-or-sell before deciding. I have a written selling plan with proportions.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 21), 'cimmyt2019', 'Maize variety and agronomy guides', 'CIMMYT', 2019, 'International Maize and Wheat Improvement Center', 'https://www.cimmyt.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 22), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 23), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 24), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');
