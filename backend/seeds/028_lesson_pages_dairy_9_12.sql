-- ============================================================
-- SEED 028 — Course 5 (Dairy): lessons 9-12 (20 pages each)
-- ============================================================
--   9   Milk Quality and Handling
--   10  Milk Marketing and Buyer Relationships
--   11  Daily and Monthly Dairy Records
--   12  Labour and Routine Management
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/028_lesson_pages_dairy_9_12.sql

-- ------------------------------------------------------------
-- Dairy lesson 9 — Milk Quality and Handling
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 1, 'Quality is priced, not assumed',
 'Milk is bought on quality: bacteria count, somatic cell count, absence of antibiotics and adulteration, and temperature at delivery.

 Quality determines whether the milk is accepted, what it earns and how long it lasts.

 A rejected consignment is the most expensive milk on the farm, because all the feed has been paid and none of the revenue arrives (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 2, 'Hygiene at milking',
 'Wash hands and udder, dry with a clean cloth, discard the first strips into a strip cup, and milk into a clean, covered container.

 Teat dipping after milking closes the canal and prevents mastitis.

 Cows with mastitis should be milked last, and their milk kept separate.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 3, 'Cooling and delivery',
 'Fresh milk cools slowly and bacteria multiply quickly above about 10 degrees.

 Cooling to 4 degrees, or delivering within two hours, protects quality. For small volumes, a clean shaded container and fast delivery may be enough.

 Cans must be cleaned immediately after use and dried. Milk residue in a can contaminates the next milking.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 4, 'Worked example: the cost of poor quality',
 'A herd delivers 8,000 litres a year. Rejections run at 5 percent, which is 400 litres, worth 20,000 at KES 50, and the remaining milk is discounted by 2 per litre, costing 15,200.

 Total quality cost is about 35,000 a year.

 A chiller costing 45,000 would eliminate most of it, paying back in about fifteen months, while a hygiene routine costing 300 a month would remove much of it immediately.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 5, 'What commonly goes wrong',
 'Delivering milk in warm cans at midday. Using the same cloth for the udder and the hands.

 Mixing mastitis milk into the bulk can. And selling milk during antibiotic withdrawal, which can fail an entire consignment at a testing centre.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 6, 'What the evidence says',
 'Milk quality studies in East Africa identify milking hygiene, container cleanliness and time to cooling as the main determinants of bacterial load.

 Somatic cell counts are strongly associated with mastitis and with yield loss, so quality and animal health are the same problem viewed twice.

 Payment systems that reward quality consistently improve handling practices (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 7, 'Exercises',
 '1. Observe one milking and note hygiene steps.

 2. Check cans for residue and smell.

 3. Record delivery time and temperature.

 4. Count rejections in the last six months.

 5. Price one improvement.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 8, 'Case study: the consignment that failed the test',
 'A farmer delivered 60 litres to a cooperative that tested every can.

 One can failed for antibiotic residue because a treated cow had been milked into the bulk supply two days earlier.

 The whole 60 litres was rejected and the farmer lost about a week of income in one morning.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 9, 'Indicative figures',
 'Delivery temperature: below 10 degrees, ideally 4.

 Time from milking to cooling or delivery: within two hours.

 Rejection cost: the whole consignment.

 Quality premium where paid: commonly 2 to 5 shillings per litre.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 10, 'Going deeper: the strip cup habit',
 'Milking the first strips into a dark cup reveals clots, flakes and discolouration before the milk enters the bulk.

 It costs seconds and catches mastitis early, which protects both the cow and the consignment.

 This single habit prevents more quality failures than any piece of equipment.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 11, 'Glossary',
 'Somatic cell count: a measure of cells in milk, rising with mastitis.

 Bacterial count: a measure of milk hygiene.

 Antibiotic residue: drug remaining in milk after treatment.

 Strip cup: a dark cup for inspecting the first milk.

 Bulk can: the container holding milk from several cows.

 Cold chain: the sequence keeping milk cold from farm to buyer.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 12, 'Self-assessment',
 '1. What does quality determine? 2. Name three hygiene steps. 3. Compute the annual quality cost in the example. 4. What is the strip cup for? 5. What is your rejection rate?

 Key: 1. Acceptance, price and shelf life. 2. Wash and dry udder, discard first strips, teat dip. 3. About 35,000. 4. Early mastitis detection. 5. Any figure from your records.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 13, 'Quiz A: recall (5 marks)',
 '1. Define somatic cell count. 2. Why discard the first strips? 3. What does antibiotic residue do? 4. What is the cold chain? 5. True or false: milk quality only matters for large farms.

 Key: 1. A mastitis indicator. 2. To inspect for mastitis and dirt. 3. Fails the whole consignment. 4. Keeping milk cold to the buyer. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 14, 'Quiz B: application (10 marks)',
 '1. 8,000 litres with 5 percent rejection at 50. Compute the loss. (4)

 2. A chiller costs 45,000 and removes most of it. Compute payback. (3)

 3. What else should change? (3)

 Key: 1. 400 litres, 20,000, plus the discount on the rest. 2. About fifteen months. 3. Hygiene and handling practices, which are cheaper and faster.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 15, 'Case study: the can that was rinsed',
 'A farmer rinsed cans with cold water and left them to dry in the sun.

 Bacteria from the previous day survived the rinse and the milk soured early, causing a rejection.

 Hot water, a brush and a drying rack fixed a problem that had been blamed on the cows.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 16, 'Case study: the group that paid for quality',
 'A dairy group introduced simple quality testing at collection and paid a small premium for milk under the bacteria threshold.

 Within three months most members had changed their milking routine, and rejections across the group fell sharply.

 The incentive did more than any training session.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 17, 'Worked six-month cash flow',
 'Opening 20,000. M1: in 30,000, closing 50,000. M2: out 26,000, closing 24,000. M3: out 45,000 chiller, closing -21,000. M4: in 31,000, closing 10,000. M5: in 32,000, closing 42,000. M6: out 27,000, closing 15,000.

 Check: 20 + 30 - 26 - 45 + 31 + 32 - 27 = 15.

 The chiller purchase pushes the balance negative in month three, which is why equipment is a financing decision as well as a quality decision.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 18, 'Regional variation notes',
 'Highlands: cool climate helps; still deliver promptly.

 Semi-arid: high daytime temperatures; shade and early delivery essential.

 Lake basin: humidity and heat; cooling pays quickly.

 Peri-urban: buyers test frequently, so cleanliness is commercially critical.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 19, 'Worksheet',
 'Audit one milking against the hygiene steps and record where quality fails. Price one improvement and estimate the annual saving.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 20, 'Mastery checklist',
 'I follow a hygiene routine at every milking. I use a strip cup. I respect withdrawal periods. Milk reaches the buyer cool and on time.');

-- ------------------------------------------------------------
-- Dairy lesson 10 — Milk Marketing and Buyer Relationships
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 1, 'Price is only one term of the deal',
 'A buyer offers a price, a payment date, a quality standard, a volume requirement and a collection arrangement.

 Comparing headline prices ignores the other four, which is how farmers end up with a higher price and less money.

 The comparison that matters is net cash received per litre, on a date you can rely on (FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 2, 'The channels',
 'Neighbours and local vendors: small volume, cash, low price, no requirements.

 Cooperatives: collective volume, monthly payment, quality testing, often a better price.

 Processors and hotels: best prices, volume and quality requirements, monthly terms, and a risk of rejection.

 Direct consumers: highest price, requires delivery, packaging and time.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 3, 'Terms that matter',
 'Payment delay has a cost. A 30-day delay on 32,000 a month is about 640 a month at 24 percent annual interest.

 Rejection risk has a cost. A buyer who rejects whole consignments without testing is a liability.

 Consistency of collection matters more than the last shilling of price.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 4, 'Worked example: three channels compared',
 '8,000 litres a year.

 Local vendor at 45 cash: 360,000, no deductions, no delay.

 Cooperative at 50 with 2 percent deductions and monthly payment: 392,000, less about 640 a month in financing cost, so about 384,000 effective.

 Processor at 52 requires 100 litres a day, which is beyond this herd, so it is infeasible.

 The cooperative wins on net cash and reliability; the processor is not available at this scale.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 5, 'What commonly goes wrong',
 'Selling to one buyer forever because switching is effort. Comparing prices without deducting transport and fees.

 Ignoring payment delays. And joining a cooperative without understanding the deductions and testing rules.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 6, 'What the evidence says',
 'Dairy market studies in the region find cooperative membership associated with higher and more stable prices where cooperatives are well managed, and with lower prices where they are not.

 Payment reliability and collection consistency are repeatedly identified as the factors farmers value most after price.

 Quality-based pricing improves both handling and returns (FAO, 2017; ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 7, 'Exercises',
 '1. List every buyer available to you with price and terms.

 2. Deduct transport, fees and delays to get a net figure.

 3. Check volume and quality requirements.

 4. Rank the feasible options.

 5. Write your buyer plan.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 8, 'Case study: the processor that paid late',
 'A farmer switched to a processor paying 4 shillings more per litre, with 45-day payment terms.

 The delay cost him about 2 shillings per litre in financing and forced him to sell a heifer to cover feed.

 Net of terms, the original buyer had been better by a small margin, and far less stressful.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 9, 'Indicative figures',
 'Price range by channel: vendor 40 to 50, cooperative 45 to 55, processor 50 to 60, direct consumer 60 to 80.

 Payment terms: cash to 45 days.

 Volume requirements: processors commonly 100 litres a day or more.

 Delivery cost: 1 to 3 shillings per litre depending on distance.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 10, 'Going deeper: the buyer scorecard',
 'Score each buyer on price, payment reliability, collection reliability, quality requirements and dispute handling.

 A buyer who scores well on four and moderately on price usually beats one who scores well only on price.

 Keep the scorecard; it turns switching from an argument into a comparison.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 11, 'Glossary',
 'Payment terms: when a buyer pays.

 Deduction: an amount withheld for fees, testing or transport.

 Collection: picking up milk from the farm.

 Volume requirement: the minimum a buyer will accept.

 Net price: price after all deductions and delay costs.

 Channel: a route to market.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 12, 'Self-assessment',
 '1. What terms matter besides price? 2. Compute the annual revenue at 45 for 8,000 litres. 3. Which channel was infeasible and why? 4. What does a payment delay cost? 5. Who buys your milk?

 Key: 1. Payment date, quality standard, volume, collection, deductions. 2. 360,000. 3. The processor, because it required 100 litres a day. 4. Roughly the interest on the amount owed. 5. Any named buyer.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 13, 'Quiz A: recall (5 marks)',
 '1. Define net price. 2. What is a deduction? 3. Why does volume requirement matter? 4. What is collection? 5. True or false: the highest price is the best buyer.

 Key: 1. Price after deductions and delay costs. 2. Withheld amount. 3. Small herds may not qualify. 4. Picking up milk. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 14, 'Quiz B: application (10 marks)',
 '1. Vendor at 45 and cooperative at 50 with 2 percent deduction. Compare on 8,000 litres. (5)

 2. The cooperative pays 30 days late. How does that change the comparison? (5)

 Key: 1. 360,000 against 392,000, about 32,000 better. 2. Financing the delay costs a few thousand, so the cooperative still wins.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 15, 'Case study: the single buyer',
 'A farmer supplied one hotel for two years at a good price.

 The hotel changed management and stopped buying without notice. Milk was sold locally for a month at 35 per litre.

 A second buyer, even at a lower price, would have cost nothing to maintain.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 16, 'Case study: the cooperative that fixed its payments',
 'A cooperative with a history of late payments introduced weekly payment and a written deduction schedule.

 Membership rose, and members began delivering their best milk rather than diverting it to vendors.

 Reliable terms changed behaviour more than any price rise would have.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: in 28,000, closing 38,000. M2: out 24,000, closing 14,000. M3: in 29,000, closing 43,000. M4: out 25,000, closing 18,000. M5: in 30,000, closing 48,000. M6: out 24,000, closing 24,000.

 Check: 10 + 28 - 24 + 29 - 25 + 30 - 24 = 24.

 A buyer paying monthly turns this monthly pattern into a lumpy one, which is why terms matter as much as price.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 18, 'Regional variation notes',
 'Highlands: cooperatives common and often well run.

 Semi-arid: vendors dominate; transport cost is a large share of net price.

 Lake basin: processor presence; volume requirements favour groups.

 Peri-urban: direct consumer sales offer the highest price for those able to deliver.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 19, 'Worksheet',
 'Score three buyers on the five factors, compute net price per litre for each, and write your buyer plan including a backup.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 20, 'Mastery checklist',
 'I know my net price per buyer. I value payment terms. I have more than one buyer. I know the volume and quality requirements.');

-- ------------------------------------------------------------
-- Dairy lesson 11 — Daily and Monthly Dairy Records
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 1, 'Five numbers a day, five minutes',
 'Milk per cow, feed given, a heat observed, a health event, and water availability.

 Written on a sheet in the shed, not reconstructed in the evening.

 These five generate every benchmark in this course: yield, cost per litre, calving interval and margin (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 2, 'The monthly summary',
 'Total litres, revenue, feed cost, other costs, and the resulting margin per litre.

 Then the three ratios: litres per cow per day, cost per litre, and margin per cow.

 One page a month is enough and it is comparable across months.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 3, 'Using the numbers',
 'Prices and costs drift slowly. A monthly summary catches the drift before it becomes a crisis.

 The three questions remain: what did I spend most on, what surprised me, what will I change.

 The dairy version adds: which cow is below target.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 4, 'Worked example: a month summary',
 'Milk 2,400 litres, revenue 120,000. Feed 72,000, veterinary 4,000, labour 15,000, transport 5,000. Total 96,000. Margin 24,000.

 Litres per cow per day is 2,400 divided by 2 cows and 30 days, which is 40 litres a day for the pair, or 20 each. Feed is 60 percent of revenue and cost per litre is 40.

 The previous month feed was 62,000, so feed cost per litre rose from 34 to 40 without any yield change. That is the signal to investigate.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 5, 'What commonly goes wrong',
 'Recording only the milk cheque. Totalling feed only when it is bought in bulk, so the monthly figure is absent.

 No per-cow milk record, so the low producer is invisible. And summaries kept in a notebook that is never compared.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 6, 'What the evidence says',
 'Dairy record schemes consistently find that herds keeping per-cow records cull better, feed better and detect health problems earlier.

 Monthly cost per litre is the single most useful indicator because it combines yield, feed price and feed efficiency.

 Programmes that return the summary to the farmer sustain recording; programmes that only collect data do not (FAO, 2011; ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 7, 'Exercises',
 '1. Record the five numbers daily for a month.

 2. Produce a monthly summary.

 3. Compute litres per cow, cost per litre and margin.

 4. Compare with the previous month.

 5. Write one change.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 8, 'Case study: the feed cost that crept',
 'A farmer recorded milk and feed daily but only reviewed at year end.

 The annual summary showed feed cost per litre had risen 28 percent over twelve months, mostly through small price increases and a ration change.

 Reviewing monthly would have caught it in the first quarter.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 9, 'Indicative figures',
 'Daily recording time: about five minutes.

 Monthly summary: about fifteen minutes.

 Key ratios: litres per cow per day, cost per litre, margin per cow per month.

 Review frequency: monthly, with an annual comparison.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 10, 'Going deeper: the one-page monthly report',
 'A single page with: litres, revenue, feed cost, other costs, margin, litres per cow, cost per litre, and the worst cow.

 Keep twelve of them. The comparison across a year becomes the basis for every plan and any loan application.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 11, 'Glossary',
 'Per-cow record: milk recorded for each animal.

 Cost per litre: total cost divided by litres.

 Margin per cow: revenue minus costs for one animal.

 Monthly summary: the one-page monthly report.

 Benchmark: a comparison figure.

 Drift: slow change that is invisible day to day.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 12, 'Self-assessment',
 '1. Name the five daily numbers. 2. Compute litres per cow per day in the example. 3. What did the rising feed cost signal? 4. How long does a monthly summary take? 5. Do you keep per-cow records?

 Key: 1. Milk, feed, heats, health, water. 2. 20 litres each. 3. A price rise or a ration change. 4. About fifteen minutes. 5. Any honest answer.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 13, 'Quiz A: recall (5 marks)',
 '1. What is a per-cow record? 2. Name two monthly ratios. 3. Why review monthly? 4. What is drift? 5. True or false: yearly review is enough.

 Key: 1. Milk recorded by animal. 2. Litres per cow, cost per litre. 3. To catch change while it can be corrected. 4. Slow invisible change. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 14, 'Quiz B: application (10 marks)',
 '1. Milk 2,400 litres, total costs 96,000. Compute cost per litre. (3)

 2. Revenue 120,000. Compute margin. (3)

 3. Feed rose from 62,000 to 72,000. What do you check? (4)

 Key: 1. 40. 2. 24,000. 3. Feed price, ration composition and whether yield changed.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 15, 'Case study: the cow that was average',
 'A farmer knew the herd produced 20 litres a day on average and assumed both cows were similar.

 Per-cow records showed one at 27 and one at 13. The low cow had been eating the same feed for months.

 Her replacement raised the herd average to 24 litres without any other change.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 16, 'Case study: the twelve pages',
 'A farmer kept twelve monthly summaries, one page each.

 When applying for a loan, the summaries showed stable margins and a rising cost per litre that he had already begun to address.

 The lender approved a facility in one meeting, because the pattern was visible.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: in 29,000, closing 40,000. M2: out 25,000, closing 15,000. M3: in 30,000, closing 45,000. M4: out 26,000, closing 19,000. M5: in 31,000, closing 50,000. M6: out 25,000, closing 25,000.

 Check: 11 + 29 - 25 + 30 - 26 + 31 - 25 = 25.

 Monthly summaries and this cash table should agree; when they do not, an entry is missing.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 18, 'Regional variation notes',
 'Highlands: stable yields make cost per litre the key indicator.

 Semi-arid: yields vary with heat and feed; compare season to season.

 Lake basin: monthly summaries catch heat-related dips.

 Peri-urban: purchased feed dominates; cost per litre moves with feed price.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 19, 'Worksheet',
 'Produce a monthly summary for last month: litres, revenue, costs, margin, and the three ratios. Compare with the month before.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 20, 'Mastery checklist',
 'I record five numbers daily. I produce a monthly summary. I know my cost per litre and margin per cow. I know which cow is the weakest.');

-- ------------------------------------------------------------
-- Dairy lesson 12 — Labour and Routine Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 1, 'Cows respond to routine',
 'Milking at the same times, feeding in the same order and handling the herd calmly raises yield and reduces problems.

 Irregular milking reduces output and increases mastitis risk.

 Routine is not tradition; it is a management system that the cows can rely on (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 2, 'The daily schedule',
 'Milking twice daily at 12-hour intervals, feeding after milking, cleaning the unit, and checking water.

 Written on the shed wall with times, so anyone can follow it and any gap is visible.

 A schedule is also how you hand over when someone is sick.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 3, 'Labour productivity',
 'Divide litres by labour hours to see labour efficiency, and divide labour cost by litres to see its share of the cost.

 Family labour should be valued even though it is not paid, or the enterprise looks better than it is.

 The test of a good routine is that one trained person can run the unit for a day.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 4, 'Worked example: adding a worker',
 'Two cows produce 2,400 litres a month. Labour is 15,000 for family time plus 8,000 hired, so 23,000, or 9.6 per litre.

 Hiring one more worker at 12,000 would allow two more cows, adding about 2,000 litres a month, worth 100,000 in revenue, with feed of about 60,000.

 Net gain is about 28,000 a month, provided forage is available. The labour decision depends on the forage constraint, not on the wage.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 5, 'What commonly goes wrong',
 'Milking at whatever time suits the household, which shifts daily by hours. One person performing every task with no backup.

 No written routine, so a new worker improvises. And treating family labour as free, which hides the true cost per litre.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 6, 'What the evidence says',
 'Dairy husbandry research finds consistent milking intervals and calm handling associated with higher yield and lower mastitis incidence.

 Labour studies in smallholder dairy identify the daily routine and task allocation as determinants of both yield and the ability to expand.

 Written routines improve consistency when labour changes (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 7, 'Exercises',
 '1. Write your current daily schedule with times.

 2. Record how long each task takes.

 3. Compute labour cost per litre.

 4. Identify the task only one person can do.

 5. Train a second person on it.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 8, 'Case study: the milking that drifted',
 'A farmer milked at 7 a.m. and 4 p.m. in the wet season, and at 8 a.m. and 6 p.m. in the dry season.

 The interval varied between 9 and 14 hours, and yield fell about 1.5 litres per cow while mastitis cases rose.

 Fixing the interval at 12 hours restored yield within three weeks.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 9, 'Indicative figures',
 'Milking interval: 12 hours, twice daily.

 Labour per cow per day: 30 to 60 minutes including feeding and cleaning.

 Labour cost as a share of milk revenue: 10 to 20 percent.

 Time to train a relief milker: two to three days.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 10, 'Going deeper: writing the routine',
 'Write the routine as a sequence with times: open shed, feed, wash udder, strip cup, milk, teat dip, clean equipment, check water.

 Put it on the wall. It becomes the induction document for any new worker and the checklist when something goes wrong.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 11, 'Glossary',
 'Routine: the fixed daily sequence of tasks.

 Milking interval: the time between milkings.

 Relief milker: a person who covers when the regular milker is absent.

 Labour productivity: output per labour hour.

 Task allocation: assigning tasks to people.

 Standard operating procedure: a written description of how a task is done.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 12, 'Self-assessment',
 '1. Why does routine matter? 2. What is the target milking interval? 3. Compute labour cost per litre in the example. 4. What should be written on the shed wall? 5. Could one person run your unit for a day?

 Key: 1. Cows respond to consistency. 2. 12 hours. 3. 9.6. 4. The daily routine with times. 5. Any honest answer, with the gap identified.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 13, 'Quiz A: recall (5 marks)',
 '1. Define milking interval. 2. What is a relief milker? 3. Why value family labour? 4. What is a standard operating procedure? 5. True or false: routine matters only for large herds.

 Key: 1. Time between milkings. 2. A person who covers absences. 3. Otherwise the cost per litre is understated. 4. A written description of a task. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 14, 'Quiz B: application (10 marks)',
 '1. Labour cost 23,000 for 2,400 litres. Compute per litre. (3)

 2. A worker costs 12,000 and enables 2,000 extra litres with feed of 60,000. Is it worthwhile? (7)

 Key: 1. 9.6 per litre. 2. Revenue 100,000 against 72,000 of added cost, so yes, provided forage is available.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 15, 'Case study: the farm that stopped when the milker fell ill',
 'A farmer did all the milking himself and had never trained anyone else.

 When he was ill for a week, milking was done irregularly by a relative who did not know the routine; two cows developed mastitis.

 The cost of that week exceeded a year of relief training.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 16, 'Case study: the schedule on the wall',
 'A farmer wrote the daily routine on a board in the shed with times and tasks.

 A new worker learned it in two days, and the farmer noticed that two tasks were consistently done late.

 Moving them earlier in the sequence reduced mastitis cases in the following months.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 17, 'Worked six-month cash flow',
 'Opening 13,000. M1: in 31,000, closing 44,000. M2: out 27,000, closing 17,000. M3: in 32,000, closing 49,000. M4: out 34,000 wages, closing 15,000. M5: in 33,000, closing 48,000. M6: out 26,000, closing 22,000.

 Check: 13 + 31 - 27 + 32 - 34 + 33 - 26 = 22.

 Labour is a monthly, predictable outflow, which makes it easier to plan than feed price movements.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 18, 'Regional variation notes',
 'Highlands: labour available but expensive at peak; routine reduces the peak.

 Semi-arid: watering adds labour; plan the route.

 Lake basin: heat makes milking time important; early morning is cooler.

 Peri-urban: hired labour is common; written routines are essential.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 19, 'Worksheet',
 'Write your routine with times, record task durations, and train a second person on the one task only you can do.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 20, 'Mastery checklist',
 'Milking happens at fixed 12-hour intervals. My routine is written on the wall. I know my labour cost per litre. Someone else can run the unit for a day.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 9), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 10), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 11), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 12), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
