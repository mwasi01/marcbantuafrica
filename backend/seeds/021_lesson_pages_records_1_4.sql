-- ============================================================
-- SEED 021 — Course 4 (Record Keeping): lessons 1-4 (20 pages each)
-- ============================================================
-- Course 4 is the operational companion to Course 1 lesson 4. Course 1
-- explains why records matter; this course builds the system and runs it.
--
--   1  Records That Get Used: Designing for the Decision
--   2  The Four Registers: Crop, Livestock, Cash, Labour
--   3  Units, Conversions and Data Quality
--   4  From Records to Enterprise Accounts
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/021_lesson_pages_records_1_4.sql

-- ------------------------------------------------------------
-- Record Keeping lesson 1 — Designing for the Decision
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 1, 'Most record systems fail at design, not discipline',
 'Farmers are usually told they lack discipline when records are abandoned. Far more often the form asked for more than the decision required.

 A record system is a tool with a job: to answer specific questions. When the questions are unclear, the form grows, and the form is abandoned.

 Design starts from the decision, not from the blank page (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 2, 'List your decisions first',
 'Write the five decisions you actually make each season. Which enterprise earns most per acre. Whether to hire or spray. What to plant next. Whether the loan is affordable. Which cow to keep.

 For each decision, write the numbers required. Those numbers are your specification.

 Anything not required by a decision is optional, and optional fields are what kill systems.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 3, 'The smallest sufficient form',
 'Four fields cover most farm entries: date, item, quantity, amount. Add a category if you run several enterprises.

 The test of a design is whether you can complete an entry in under a minute with one hand while carrying a bag.

 If it takes longer than that, the design is wrong, not the farmer.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 4, 'Worked example: two designs',
 'Design A: a ten-page form with 35 fields, filled weekly. Most farmers abandon it by week three.

 Design B: a notebook with four columns, filled daily in about 60 seconds, plus a monthly review of 15 minutes.

 Design B produces usable data within a month. Design A produces a filled-in first page and no data.

 The difference is not commitment. It is the cost of a single entry.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 5, 'What commonly goes wrong',
 'Copying a form from a project or another farm. Adding fields because they might be useful. Keeping records in several places.

 Designing for the funder rather than for the farm, so the data is never used to decide anything.

 And treating the monthly review as optional, which removes the only step that returns value.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 6, 'What the evidence says',
 'Adoption studies of farm record systems consistently find the record burden and the presence of useful feedback determine whether farmers continue.

 Systems that return a summary, a comparison or a decision support survive; systems that only extract data do not.

 This is why the four-field minimum plus a monthly review outperforms comprehensive forms (FAO, 2011; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 7, 'Exercises',
 '1. Write five decisions you make each season.

 2. List the numbers each decision needs.

 3. Design a form with the minimum fields.

 4. Time yourself making one entry.

 5. Set a monthly review date.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 8, 'Case study: the project form',
 'A dairy project distributed a form with 28 fields, expecting weekly completion for reporting.

 Farmers completed it in the first month while the field officer visited, then stopped. The project reported low compliance and blamed attitudes.

 A four-field version used by one group continued for two years, because the group used the data to price milk collectively.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 9, 'Indicative effort',
 'One entry: 30 to 60 seconds.

 Daily entries: two to four, so about three minutes a day.

 Monthly review: 15 minutes.

 Annual analysis: about one hour.

 The whole system is under 25 hours a year, and it replaces most of the guessing.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 10, 'Going deeper: the feedback loop',
 'The review is what makes records worth keeping. Without it, records are an obligation; with it, they are a decision tool.

 Design the review at the same time as the form: what will you look at, and what will you change based on it.

 If you cannot answer that question, the form is too big or the decision is not yet defined.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 11, 'Glossary',
 'Record burden: the time and effort an entry takes.

 Feedback loop: returning analysed data to the person who recorded it.

 Specification: the numbers a decision requires.

 Minimum viable record: the smallest record that supports a decision.

 Review: the scheduled examination of records for action.

 Data extraction: collecting data without returning value.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 12, 'Self-assessment',
 '1. Why do record systems fail? 2. What are the four minimum fields? 3. How long should an entry take? 4. What makes records worth keeping? 5. What is your review date?

 Key: 1. Design burden, not discipline. 2. Date, item, quantity, amount. 3. Under a minute. 4. A review that leads to a decision. 5. Any fixed date.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Define record burden. 2. What does a specification contain? 3. Name two reasons systems are abandoned. 4. What is a feedback loop? 5. True or false: more fields give better management.

 Key: 1. Time and effort per entry. 2. The numbers a decision needs. 3. Too many fields, no review. 4. Data returned as useful information. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. A 35-field form is abandoned by week three. Give two design fixes. (6)

 2. A farmer records faithfully but never reviews. What is missing? (4)

 Key: 1. Cut to the fields the decisions need, and add a monthly review that returns a summary. 2. The step that turns records into decisions, so the data has no effect.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 15, 'Case study: the farmer who tracked everything',
 'A farmer recorded daily rainfall, temperature, every plant count and every labour hour for one season.

 At the end he had 14 notebooks and could not answer whether maize or beans had been more profitable, because neither cost was totalled by enterprise.

 The data was abundant and unusable. Volume is not information.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 16, 'Case study: the four-column book',
 'A farmer used one book with four columns and a monthly review for two seasons.

 At the end of the second season he could compare cost per kilogram across both years and dropped one enterprise on the evidence.

 The book cost 200 shillings and answered the questions that mattered.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening 5,000. M1: out 3,000 for a book and phone credit, closing 2,000. M2: in 12,000, closing 14,000. M3: out 6,000, closing 8,000. M4: in 18,000, closing 26,000. M5: out 4,000, closing 22,000. M6: in 9,000, closing 31,000.

 Check: 5 - 3 + 12 - 6 + 18 - 4 + 9 = 31.

 The record system is the cheapest input on the farm and the only one that improves every other decision.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands: mixed enterprises need categories from day one.

 Semi-arid: seasonal records should note rainfall, since it explains most variation.

 Lake basin: two seasons per year allow faster learning cycles.

 Coastal: record storage and drying conditions alongside volumes.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 19, 'Worksheet',
 'Write your five decisions, the numbers each needs, and design a form with only those fields. Time one entry and set your review date.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 20, 'Mastery checklist',
 'My form takes under a minute per entry. It contains only fields my decisions need. I have a fixed review date. I have used my records to change one decision.');

-- ------------------------------------------------------------
-- Record Keeping lesson 2 — The Four Registers
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 1, 'Why four, and not one',
 'One register would mix production, money and labour, and no single summary could be read from it.

 Four registers separate what happened in the field, in the herd, in the wallet and in the labour book, while sharing the same date.

 They are sections of one book or tabs of one app, not four different systems.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 2, 'The crop register',
 'Fields: date, plot, activity, input and quantity, cost, and later yield.

 Record planting date, variety, plant population, fertiliser type and quantity, weeding dates, spray dates, harvest weight and price.

 Those entries answer most of the questions in a crop course without any extra data collection.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 3, 'The livestock and cash registers',
 'Livestock: date, animal or group, event, quantity, cost or yield. Events include birth, service, calving, milk, treatment and death.

 Cash: date, direction, category, amount, method. Include mobile money, and note whether the entry is farm or household.

 Labour: date, person or group, days, rate, total, and whether paid or family.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 4, 'Worked example: one week across four registers',
 'Crop: 4 March, plot 2, planted maize, 10 kg, 2,200. Livestock: 5 March, cow 3, milk 12 litres, 600. Cash: 6 March, out, feed, 900, mobile money. Labour: 7 March, two casuals, weeding, 2 days, 800.

 Each entry is short and each belongs to exactly one register.

 At month end, the cash register totals the money, the crop register totals the inputs, and the labour register totals the days.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 5, 'What commonly goes wrong',
 'Putting the same transaction in two registers, which double counts it. Recording cash only, so production is invisible.

 Leaving family labour out of the labour register. Mixing farm and household cash without a category.

 And recording milk but not the feed that produced it, which hides the enterprise true cost.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 6, 'What the evidence says',
 'Register-based record systems are the standard structure in farm management extension because they map to the decisions: production, herd performance, liquidity and labour.

 Systems that separate these domains produce usable enterprise accounts; single-ledger systems produce only a cash history.

 The separation is what makes later cost allocation possible (FAO, 2011; IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 7, 'Exercises',
 '1. Set up the four sections in your book or app.

 2. Make one entry in each today.

 3. List the events you will record for livestock.

 4. Check whether your cash register separates farm and household.

 5. Record family labour for one week.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 8, 'Case study: the same shilling twice',
 'A farmer recorded feed purchases in both the livestock register and the cash register, then treated the livestock total as an additional cost.

 His feed cost appeared double and he reduced the ration, losing milk yield. Two registers reported the same event and he summed them.

 The rule that fixes this is one event, one register, with a cross-reference if needed.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 9, 'Indicative fields',
 'Crop: 6 to 8 fields per row. Livestock: 6 fields. Cash: 5 fields. Labour: 5 fields.

 Most entries need only four of those fields filled.

 The register should fit one page per month for a small farm, or one tab per month in an app.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 10, 'Going deeper: the date is the join',
 'The common field across all four registers is the date. It is what allows you to reconstruct a month, a season or a single transaction.

 Write dates the same way every time, and never leave them blank.

 Records without dates cannot be totalled by period, which removes most of their analytical value.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 11, 'Glossary',
 'Register: a section holding one type of record.

 Cross-reference: a note linking two entries for the same event.

 Double counting: recording one event twice.

 Category: a label that groups transactions for analysis.

 Household cash: money spent on family needs rather than the farm.

 Herd event: a livestock occurrence such as calving or treatment.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 12, 'Self-assessment',
 '1. Name the four registers. 2. Which field joins them? 3. What happens if one event appears in two registers? 4. Where does family labour belong? 5. Have you recorded today?

 Key: 1. Crop, livestock, cash, labour. 2. The date. 3. It is double counted. 4. The labour register. 5. Any honest answer.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. List the crop register fields. 2. What does the labour register record? 3. Why separate farm and household cash? 4. What is a herd event? 5. True or false: one register is enough.

 Key: 1. Date, plot, activity, quantity, cost, yield. 2. Who worked, how long, at what rate. 3. To know what the farm earns. 4. A livestock occurrence. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. A feed purchase is recorded twice. What is the effect on the enterprise account? (5)

 2. Design the four fields you would use for a milk sale. (5)

 Key: 1. Costs are overstated, so the enterprise looks less profitable than it is, and decisions follow the error. 2. Date, animal or group, litres, amount.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 15, 'Case study: the missing labour register',
 'A farm kept crop and cash registers but not labour. The maize enterprise looked profitable at 92,000 per acre.

 Adding family labour at a stated rate reduced the margin to about 55,000, and the comparison with dairy reversed.

 The enterprise that looked best was the one whose costs were least recorded.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 16, 'Case study: the dairy that found its worst cow',
 'A dairy farmer began recording milk per cow per day alongside feed.

 Within two months one cow was visibly producing less than half the average while consuming the same feed.

 Culling her raised the herd average and reduced feed cost per litre without any other change.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening 7,000. M1: in 10,000, closing 17,000. M2: out 8,000, closing 9,000. M3: in 12,000, closing 21,000. M4: out 7,000, closing 14,000. M5: in 15,000, closing 29,000. M6: out 5,000, closing 24,000.

 Check: 7 + 10 - 8 + 12 - 7 + 15 - 5 = 24.

 With registers, the monthly totals here come from the cash book rather than from memory, and each line can be checked against its source.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands: mixed farms need enterprise categories from the start.

 Semi-arid: add a rainfall line to the crop register.

 Lake basin: two seasonal records per year, clearly labelled.

 Coastal: record storage and drying conditions for perishable outputs.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 19, 'Worksheet',
 'Set up four sections. Record one full week. At the end, total each register and write one thing you learned that you did not know before.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 20, 'Mastery checklist',
 'I use four registers and no duplicates. Every entry has a date. Family labour is recorded. Farm and household cash are separated. I can total any month from my registers.');

-- ------------------------------------------------------------
-- Record Keeping lesson 3 — Units, Conversions and Data Quality
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 1, 'Units are where analysis dies',
 'The same crop can be recorded in bags, kilograms, debe and tonnes within one season, and the totals will be meaningless.

 Analysis depends on comparability, and comparability depends on consistent units.

 Choosing units once and writing them on the first page is the cheapest quality control available.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 2, 'The conversion table',
 'One bag of maize is 90 kg. One acre is 0.4047 hectares. One hectare is about 2.47 acres. One tonne is 1,000 kg. One litre is 1,000 millilitres.

 Local measures such as the debe or gorogoro vary by region and commodity. Weigh one and write the figure down once.

 Keep the table at the front of the book, and convert on entry, not later.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 3, 'Data quality: the three tests',
 'Consistency: same units, same categories, same date format.

 Completeness: every transaction recorded, not only the memorable ones. Missing costs are the most common defect.

 Timeliness: recorded the same day, because memory reconstructs and memory is generous.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 4, 'Worked example: the unit error',
 'A farmer recorded 40 bags of maize as the harvest and 3,600 kg sold. The records appeared to show a shortfall.

 Both figures were the same crop: 40 bags at 90 kg is 3,600 kg.

 The apparent loss was a unit mismatch, and it nearly led to a dispute with a buyer.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 5, 'What commonly goes wrong',
 'Recording the unit that the buyer used, which varies by buyer. Converting only at the end of the season, when the original unit is forgotten.

 Mixing gross weight and net weight. And leaving out small cash purchases because they seem trivial, which understates costs by more than expected.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 6, 'What the evidence says',
 'Data quality studies in farm accounting identify unit inconsistency and incomplete cost capture as the two largest sources of error in smallholder enterprise analysis.

 Errors from units are systematic, not random, which means they bias decisions rather than merely adding noise.

 Simple rules, one unit and one date format, remove most of the problem (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 7, 'Exercises',
 '1. Weigh one local measure you use.

 2. Write your conversion table.

 3. Check last month entries for unit consistency.

 4. Count missing cost entries you can remember.

 5. Choose one unit for each commodity.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 8, 'Case study: the debe that changed size',
 'A farmer sold tomatoes by the debe from two different buyers. One used a larger container.

 Recorded as debe, the two sales looked comparable and the price per debe seemed similar. Converted to kilograms, one buyer was paying about 18 percent less.

 The unit hid the price difference for two seasons.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 9, 'Indicative figures',
 'Maize bag: 90 kg. Fertiliser bag: 50 kg. Acre: 0.4047 ha.

 Conversion errors typically distort totals by 10 percent or more when units are mixed.

 The cost of a record is seconds; the cost of a unit error is a season of wrong decisions.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 10, 'Going deeper: reconciliation as a quality check',
 'Reconcile where two records should agree: milk delivered against milk paid for, bags in store against bags sold, cash received against sales recorded.

 Differences reveal missing entries or errors far earlier than a year-end total.

 Pick one reconciliation and do it monthly; it is the fastest way to find the entries you are missing.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 11, 'Glossary',
 'Conversion: changing a quantity from one unit to another.

 Local measure: a container or unit specific to a area or commodity.

 Reconciliation: checking that two records agree.

 Bias: a systematic error that pushes results in one direction.

 Gross weight: weight including packaging.

 Net weight: weight of the product alone.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 12, 'Self-assessment',
 '1. How many kg in a bag of maize? 2. Convert 40 bags to kg. 3. Name the three quality tests. 4. What does reconciliation reveal? 5. What is your local measure worth in kg?

 Key: 1. 90 kg. 2. 3,600 kg. 3. Consistency, completeness, timeliness. 4. Missing or incorrect entries. 5. Any weighed figure.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define conversion. 2. What is a local measure? 3. Why are missing costs a problem? 4. What is net weight? 5. True or false: unit errors are random.

 Key: 1. Changing units. 2. A locally used container or unit. 3. They overstate profit. 4. Product weight without packaging. 5. False, they are systematic.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. You record 40 bags and sell 3,600 kg. Explain the apparent shortfall. (4)

 2. A debe of 18 kg versus one of 22 kg. What does comparing price per debe hide? (6)

 Key: 1. There is none: 40 bags at 90 kg is 3,600 kg. 2. A price difference of about 18 percent, because the units are not equal.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 15, 'Case study: the costs that were too small to record',
 'A farmer recorded only purchases above 1,000 shillings, treating smaller ones as insignificant.

 Small purchases, transport, twine, casual labour and phone costs added up to about 14 percent of total costs over the season.

 The enterprise had looked profitable by exactly the amount that was invisible.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 16, 'Case study: the monthly milk reconciliation',
 'A dairy farmer compared litres recorded at milking with litres paid for by the buyer each month.

 The first month showed a 6 percent gap, traced to a faulty measuring can. Correcting it recovered the equivalent of about 5,000 shillings a month.

 The reconciliation took ten minutes and found a fault no report would have shown.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 6,000. M1: in 9,000, closing 15,000. M2: out 5,000, closing 10,000. M3: in 11,000, closing 21,000. M4: out 6,000, closing 15,000. M5: in 13,000, closing 28,000. M6: out 4,000, closing 24,000.

 Check: 6 + 9 - 5 + 11 - 6 + 13 - 4 = 24.

 These totals are only meaningful because each entry used one unit and one date format.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: bags and kilos mix commonly; convert on entry.

 Semi-arid: livestock weights vary; use one measure consistently.

 Lake basin: fish and crop units differ; keep separate conversion notes.

 Coastal: crates and bags vary by buyer; weigh a sample of each.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 19, 'Worksheet',
 'Write your conversion table, weigh your local measure once, and reconcile one record this month (milk, bags or cash). Note what you found.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 20, 'Mastery checklist',
 'I use one unit per commodity. My conversion table is written down. I record small costs. I reconcile at least one record monthly.');

-- ------------------------------------------------------------
-- Record Keeping lesson 4 — From Records to Enterprise Accounts
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 1, 'Why enterprise accounts',
 'A farm total tells you whether the business earned. Enterprise accounts tell you which activity earned.

 Once records exist, producing enterprise accounts is mostly sorting: assign each entry to an enterprise, then total.

 This is the step most record systems never reach, and it is the step where records start paying.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 2, 'Direct costs and shared costs',
 'Direct costs go straight to an enterprise: seed to maize, feed to dairy, vaccine to livestock.

 Shared costs must be allocated: store, vehicle, water pump, administration. Choose a basis, such as usage, area or revenue share, and state it.

 Never leave shared costs unallocated, because unallocated costs disappear and every enterprise looks better than the farm.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 3, 'The enterprise sheet',
 'For each enterprise: revenue, variable costs, gross margin, allocated fixed costs, net margin, and the unit measure such as margin per acre or per cow.

 One page per enterprise per season. The page is built from the registers, not from memory.

 Keep the sheets from previous seasons: the comparison is the value.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 4, 'Worked example: two enterprises from one book',
 'Maize: revenue 121,500, variable costs 30,400, gross margin 91,100. Allocated fixed 12,900, net 78,200 per acre.

 Dairy: revenue 400,000, variable 214,000, gross margin 186,000. Allocated fixed 62,000, net 124,000, or about 62,000 per cow.

 On one acre the maize is strong. Per cow, dairy is stronger. The comparison needs a common basis before it means anything.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 5, 'What commonly goes wrong',
 'Allocating all shared costs to one enterprise, which distorts both. Leaving family labour out of one enterprise and including it in another.

 Comparing an enterprise with a full page against one with a partial page. And never updating the sheets after the season, so the numbers are annual rather than cumulative.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 6, 'What the evidence says',
 'Farm accounting guidance treats enterprise accounts as the basis for choosing what to produce, because only enterprise-level figures support that decision.

 The main practical constraint is allocation discipline: a stated, consistent method matters more than a sophisticated one.

 Accumulated enterprise accounts over several seasons are also the strongest evidence a small farm can present to a lender (IFRS Foundation, 2015; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 7, 'Exercises',
 '1. Assign every register entry to an enterprise.

 2. Choose an allocation basis for shared costs.

 3. Build one enterprise sheet.

 4. Compute margin per acre or per animal.

 5. Compare with last season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 8, 'Case study: the enterprise that was carried',
 'A farm kept three enterprises and pooled all costs.

 Enterprise sheets showed that one enterprise returned 12 percent of revenue while consuming 40 percent of labour and shared costs.

 Dropping it released labour to the dairy enterprise, and farm profit rose without any new investment.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 9, 'Indicative figures',
 'Sheet construction time: about one hour per enterprise per season once records exist.

 Allocation bases: usage, area, revenue share, animal units.

 Typical finding: one enterprise subsidises another, often hidden before allocation.

 Keep three seasons for comparison.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 10, 'Going deeper: monthly versus seasonal accounts',
 'Seasonal accounts suit cropping; monthly accounts suit dairy, poultry and horticulture where cash flows continuously.

 Running monthly enterprise accounts for a dairy herd catches problems early; seasonal accounts for maize are enough.

 Choose the period that matches the cycle of the enterprise, not one period for the whole farm.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 11, 'Glossary',
 'Enterprise account: revenue and costs for one activity.

 Allocation: dividing shared costs between enterprises.

 Allocation basis: the rule used to divide shared costs.

 Gross margin: revenue minus variable costs.

 Net margin: after allocated fixed costs.

 Common basis: a unit used to compare enterprises fairly.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 12, 'Self-assessment',
 '1. Why allocate shared costs? 2. Name two allocation bases. 3. Compute gross margin from 121,500 revenue and 30,400 costs. 4. Why compare per unit? 5. Which enterprise is biggest on your farm?

 Key: 1. Otherwise they disappear and distort ranking. 2. Usage, area, revenue share. 3. 91,100. 4. Enterprises differ in scale. 5. Any answer from your sheets.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. Define an enterprise account. 2. What is a direct cost? 3. Why state the allocation method? 4. What does net margin include? 5. True or false: farm totals show which enterprise earns.

 Key: 1. Revenue and costs for one activity. 2. Traceable to one enterprise. 3. So the comparison is reproducible. 4. Allocated fixed costs. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Vehicle costs 180,000, used 60/40. Allocate. (3)

 2. Maize net 78,200 per acre, dairy 62,000 per cow. Are they comparable? (4)

 3. An enterprise returns 12 percent of revenue with 40 percent of shared costs. What do you do? (3)

 Key: 1. 108,000 and 72,000. 2. Only if both are expressed per unit of the same kind, such as per shilling invested. 3. Investigate, and consider dropping or restructuring it.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 15, 'Case study: the enterprise sheet that ended a plan',
 'A farmer planned to expand poultry because it appeared to be the fastest-growing enterprise.

 The enterprise sheet, built from three months of records, showed feed and mortality consuming 92 percent of revenue.

 The growth was in activity, not profit. The expansion was cancelled and the poultry unit was restructured.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 16, 'Case study: three seasons of enterprise sheets',
 'A dairy and maize farm kept one enterprise sheet per season for three years.

 The comparison showed that maize margin per acre had fallen 18 percent while dairy had risen, and that fertiliser cost per kilogram of maize had doubled.

 Both findings came from the sheets, not from any new data collection.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: in 14,000, closing 22,000. M2: out 9,000, closing 13,000. M3: in 16,000, closing 29,000. M4: out 8,000, closing 21,000. M5: in 12,000, closing 33,000. M6: out 6,000, closing 27,000.

 Check: 8 + 14 - 9 + 16 - 8 + 12 - 6 = 27.

 Enterprise accounts explain why this cash pattern looks the way it does: the dairy contributes monthly, the maize arrives in one month.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: several enterprises, so allocation discipline matters most.

 Semi-arid: fewer enterprises, but seasonal comparison is more revealing.

 Lake basin: two seasons per year double the number of sheets.

 Coastal: perishable enterprises need monthly sheets, not seasonal.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 19, 'Worksheet',
 'Build one enterprise sheet from your records: revenue, variable costs, gross margin, allocated fixed costs, net margin, and one unit measure. Compare with last season.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 20, 'Mastery checklist',
 'I can build an enterprise sheet from my registers. I allocate shared costs with a stated method. I compare enterprises on a common basis. I keep sheets across seasons.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 1), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 2), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 3), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 4), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
