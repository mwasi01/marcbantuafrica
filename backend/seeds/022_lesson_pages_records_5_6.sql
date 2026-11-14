-- ============================================================
-- SEED 022 — Course 4 (Record Keeping): lessons 5-6 (20 pages each)
-- ============================================================
--   5  Monthly Review: Turning Entries into Actions
--   6  Records for Credit, Contracts and Compliance
--
-- Completes Course 4 at 6 lessons / 120 pages.
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/022_lesson_pages_records_5_6.sql

-- ------------------------------------------------------------
-- Record Keeping lesson 5 — Monthly Review
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 1, 'The fifteen minutes that make records pay',
 'Records without a review are an archive. The review is where entries become decisions.

 Fifteen minutes at the end of each month, at a fixed time, with three questions and one written action.

 That single routine is the difference between a farm that has records and a farm that uses them (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 2, 'The routine in five steps',
 'First, total money in and out for the month. Second, total the largest cost lines. Third, compare with last month and with your budget.

 Fourth, ask the three questions. Fifth, write one action with a date and a person.

 Keep the output to half a page. A review that produces a report nobody reads has failed.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 3, 'The three questions',
 'What did I spend the most on? What surprised me? What will I change next month?

 The first question finds the cost that deserves attention. The second finds errors and anomalies. The third converts the review into an action.

 Write the answers down, because next month you will compare against them.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 4, 'Worked example: one month review',
 'Money in 42,000. Money out 38,000. Closing balance up 4,000.

 Largest lines: feed 14,000, which is 33 percent of revenue; labour 9,000; unexpected veterinary 4,500.

 Surprise: veterinary was double the usual month because of one sick cow. Action: review the cow feeding and cull decision before next month, and check feed prices at two suppliers.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 5, 'What commonly goes wrong',
 'Skipping the review when busy, which is precisely when it is most useful. Making it a long meeting, so it stops happening.

 Reviewing without writing anything down, so no action follows. And reviewing only the bank balance, which hides costs paid in kind or by family labour.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 6, 'What the evidence says',
 'Adoption research on farm records consistently finds that feedback is what sustains the practice: farmers continue recording when the data returns a decision or a saving.

 Programmes that add a monthly review report higher continuation rates than those that only distribute forms.

 The review is also where errors surface, which improves data quality as a side effect (FAO, 2011; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 7, 'Exercises',
 '1. Total last month money in and out from your records.

 2. List your three largest cost lines.

 3. Answer the three questions in writing.

 4. Set one action with a date.

 5. Put the next review date in your calendar.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 8, 'Case study: the review that cut a cost line',
 'A dairy farmer reviewed monthly for the first time and noticed that feed was 38 percent of milk revenue, against her assumption of 30.

 She compared two suppliers and reformulated the ration with the agrovet. Feed fell to 33 percent within two months.

 The saving was about 5,000 a month, from a fifteen-minute review.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 9, 'Indicative figures',
 'Review time: 15 minutes monthly, plus five minutes to total the registers.

 Actions per review: usually one, occasionally two.

 Annual review: about one hour, comparing seasons.

 A review that produces three actions a month is too ambitious to survive.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 10, 'Going deeper: the annual review',
 'Once a year, compare seasons: revenue, cost per unit, margin per acre or per cow, and the year biggest surprise.

 Write a one-page season summary and keep it with the enterprise sheets.

 Three seasons of summaries are the foundation of a business plan, and the evidence a lender values most.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 11, 'Glossary',
 'Monthly review: the scheduled examination of the month records.

 Action log: a written list of actions with dates.

 Variance: the difference between budget and actual.

 Season summary: a one-page annual comparison.

 Cost line: a category of expense.

 Feedback: information returned to the person who recorded it.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 12, 'Self-assessment',
 '1. How long should a review take? 2. What are the three questions? 3. Why write the actions down? 4. What does the annual review compare? 5. When is your review date?

 Key: 1. About fifteen minutes. 2. Largest cost, surprise, change. 3. So they happen and can be checked. 4. Seasons and unit costs. 5. Any fixed date.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. Define the monthly review. 2. What is an action log? 3. Name two reasons reviews fail. 4. What is variance? 5. True or false: reviewing the bank balance is enough.

 Key: 1. Scheduled examination of a month records. 2. A written list of actions with dates. 3. Skipped when busy, too long. 4. Budget versus actual. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. Revenue 42,000, feed 14,000. What share is feed, and why does it matter? (4)

 2. Veterinary was double the usual. What two actions follow? (6)

 Key: 1. 33 percent, the largest controllable line. 2. Investigate the cause and decide on treatment or culling, and check feed or management factors.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 15, 'Case study: the review that never happened',
 'A farmer recorded diligently for eight months but never reviewed.

 When he finally totalled the year, he found that one enterprise had lost money in six of eight months, and he had not noticed because cash kept arriving from another.

 The records had contained the answer for months. Nobody had asked the question.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 16, 'Case study: the group review',
 'A farmer group met on the last Saturday of each month to review individual records together, fifteen minutes each.

 Members caught errors in each other books, shared supplier prices, and adopted two practices that spread through the group within a season.

 The social format made the routine survive; the review alone would not have.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: in 12,000, closing 21,000. M2: out 9,000, closing 12,000. M3: in 14,000, closing 26,000. M4: out 11,000, closing 15,000. M5: in 16,000, closing 31,000. M6: out 10,000, closing 21,000.

 Check: 9 + 12 - 9 + 14 - 11 + 16 - 10 = 21.

 Each of these monthly totals is what a review examines; without the monthly boundary, the pattern is invisible.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: monthly review with a seasonal comparison at harvest.

 Semi-arid: review after each rain period, when decisions are made.

 Lake basin: two review cycles per year aligned to seasons.

 Coastal: monthly, because perishable enterprises change quickly.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 19, 'Worksheet',
 'Run one review now: totals, three largest lines, three questions, one action with a date. Write it on half a page.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 20, 'Mastery checklist',
 'I review monthly at a fixed time. I total before I judge. I answer the three questions in writing. I leave with one dated action. I compare seasons annually.');

-- ------------------------------------------------------------
-- Record Keeping lesson 6 — Records for Credit, Contracts and Compliance
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 1, 'Why outsiders ask for records',
 'A lender wants to see repayment capacity. A buyer wants consistent quality. A regulator or certification body wants traceability.

 Each asks for a different slice of the same underlying records, and all three are easier to answer when the records already exist.

 Building the record pack before it is needed changes the terms you are offered (World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 2, 'What a lender actually needs',
 'Evidence of monthly cash flow over at least a year, a simple profit statement, and a list of assets and debts.

 Then a clear statement of the loan use and the repayment source.

 Lenders assess capacity and consistency more than eloquence. A one-page summary backed by registers is stronger than a long plan without figures.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 3, 'Records for contracts and compliance',
 'Contracts specify quantity, quality and delivery. Records show whether you met them, and protect you when a buyer disputes.

 Traceability matters for export and processors: which plot, which inputs, which harvest date, which store.

 Food safety requirements such as aflatoxin limits are checked against records and samples, not against assurances.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 4, 'Worked example: the loan file',
 'A farmer requests 150,000 for a dairy shed. The file contains twelve months of cash totals, three enterprise sheets, an asset and debt list, and a one-page repayment plan showing 14,000 monthly net cash against a 12,500 instalment.

 Cover is 1.12, which is thin. Adding the records of a second enterprise raises the cover to 1.5.

 The records did not change the farm; they changed what the lender could see.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 5, 'What commonly goes wrong',
 'Applying without figures and relying on a relationship. Keeping receipts in a bag rather than totalled.

 Signing contracts without a quality specification or a payment date. And having no record of deliveries when a buyer disputes a load.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 6, 'What the evidence says',
 'Agricultural finance research consistently finds that observable cash history is one of the strongest predictors of loan approval and of better terms for small borrowers.

 Contract and value-chain studies show that farmers with delivery and quality records obtain and retain contracts more reliably.

 Compliance requirements are increasingly records-based, which makes record keeping a market-access investment (World Bank, 2021; IFAD, 2021).'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 7, 'Exercises',
 '1. Assemble twelve months of cash totals.

 2. Write a one-page profit summary.

 3. List assets and debts with values.

 4. Draft a repayment source statement.

 5. Check one contract for quality and payment terms.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 8, 'Case study: the buyer dispute resolved',
 'A farmer delivered vegetables and the buyer claimed a shortfall of 12 crates.

 The farmer produced signed delivery notes and photographs of the weighing, and the claim was withdrawn.

 The documentation took a minute per delivery. The dispute would have cost about 18,000.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 9, 'Indicative figures',
 'Loan file preparation: two to four hours once records exist.

 Documents lenders commonly ask for: cash history, profit summary, asset and debt list, loan use, repayment source.

 Contracts should state quantity, quality, price, delivery, payment date and penalties.

 Traceability requirements: plot, inputs, harvest date, storage.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 10, 'Going deeper: the twelve-month record pack',
 'Keep one folder, physical or digital, containing the last twelve months of: cash totals, enterprise sheets, delivery notes, contracts and receipts above a set value.

 Update it quarterly rather than at application time.

 A maintained folder takes minutes to update and hours to reconstruct.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 11, 'Glossary',
 'Repayment capacity: cash available to service debt.

 Traceability: the ability to trace produce back to its source.

 Delivery note: a signed record of goods supplied.

 Compliance: meeting legal or buyer requirements.

 Asset and debt list: a simple statement of what is owned and owed.

 Record pack: the set of documents a lender or buyer requests.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 12, 'Self-assessment',
 '1. Name the three documents a lender wants. 2. Why do delivery notes matter? 3. What is traceability? 4. What did the loan file show? 5. Is your record pack current?

 Key: 1. Cash history, profit summary, asset and debt list. 2. They settle disputes. 3. Tracing produce to its source. 4. Cover of about 1.5 with both enterprises included. 5. Any honest answer.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Define repayment capacity. 2. What is a delivery note? 3. Name two compliance record requirements. 4. Why update the record pack quarterly? 5. True or false: a relationship with the lender replaces records.

 Key: 1. Cash available to service debt. 2. A signed record of goods supplied. 3. Traceability, food safety. 4. Cheaper than reconstructing it later. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. Net monthly cash 14,000, instalment 12,500. Compute cover and comment. (5)

 2. A buyer claims a shortfall. What records settle it? (5)

 Key: 1. 1.12, which is thin; a lender would want additional income or a smaller loan. 2. Signed delivery notes, weighbridge records and photographs.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 15, 'Case study: the contract lost without records',
 'A farmer supplied a processor for two seasons without delivery notes or quality records.

 In the third season a disputed load led to termination, and he had no evidence of the earlier deliveries that would have supported his case.

 The records would have cost a notebook and a signature per delivery.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 16, 'Case study: the cooperative quality file',
 'A cooperative kept a quality file per member: moisture readings, delivery notes and grading results.

 A miller audited three members at random and found complete records. The cooperative obtained a supply contract with a quality premium.

 The files were ordinary; their completeness was the differentiator.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: in 20,000 loan, closing 32,000. M2: out 18,000 asset, closing 14,000. M3: in 10,000, closing 24,000. M4: out 9,000, closing 15,000. M5: in 14,000, closing 29,000. M6: out 8,000, closing 21,000.

 Check: 12 + 20 - 18 + 10 - 9 + 14 - 8 = 21.

 This is exactly the twelve-month history a lender reconstructs from records, compressed into six months of illustration.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: dairy and horticulture contracts common; quality records matter most.

 Semi-arid: group lending common, so group records and individual records both count.

 Lake basin: trader credit informal; written terms still help.

 Coastal: export and processor compliance requirements are strictest.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 19, 'Worksheet',
 'Assemble your record pack: twelve months cash totals, profit summary, asset and debt list, repayment source. Note what is missing and when you will complete it.'),
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 20, 'Mastery checklist',
 'I can produce a loan file in a day. I keep delivery notes and receipts. I read contracts for quality and payment terms. My record pack is updated quarterly.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 5), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 4 AND order_num = 6), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
