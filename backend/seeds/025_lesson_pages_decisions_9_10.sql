-- ============================================================
-- SEED 025 — Course 3 (Decision-Making): lessons 9-10 (20 pages each)
-- ============================================================
--   9   Group Decisions and Family Farm Governance
--   10  Building a Decision Log and Learning Loop
--
-- Completes Course 3 at 10 lessons / 200 pages.
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/025_lesson_pages_decisions_9_10.sql

-- ------------------------------------------------------------
-- Decision lesson 9 — Group Decisions and Family Farm Governance
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 1, 'Most farms are decided by more than one person',
 'Even where one person is named the owner, land, labour and money are shared with a spouse, parents, siblings or adult children.

 Decisions made without those people are often undone by them, quietly and expensively.

 Governance is simply the answer to who decides what, agreed before a decision has to be made (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 2, 'Who decides what',
 'Write three columns: decisions I make alone, decisions we make together, decisions someone else makes.

 Money above a stated amount, land use, livestock sales and long-term investments usually belong in the shared column.

 The point is not democracy. It is that everyone knows which column a decision sits in before it arrives.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 3, 'Making shared decisions work',
 'A short agenda, a stated decision, the options and the figures, and a written outcome.

 Disagreement is useful when it is about the figures or the risk. It becomes destructive when it is about who is respected.

 Recording the decision and the reason prevents the same argument returning every season.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 4, 'Worked example: a shared land decision',
 'Two brothers own four acres jointly and want different crops. The options: split the land, alternate seasons, or agree a single enterprise with a stated reason.

 Splitting gives each control but reduces the benefits of scale and rotation. Alternating requires the same agreement problem each season. A single enterprise requires a rule for choosing it.

 They chose a rule: the enterprise with the highest margin per acre of the binding constraint, reviewed annually. The argument became a calculation.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 5, 'What commonly goes wrong',
 'No named decision owner, so nothing is decided until it is too late. Decisions by attrition, where the most tired person gives in.

 Unspoken expectations, especially about money and adult children share of the farm. And meetings without a record, so agreements dissolve.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 6, 'What the evidence says',
 'Collective action research finds that groups succeed where rules are clear, agreed in advance and enforced consistently, and fail where rules are implicit.

 Family farm studies identify unclear succession and decision rights as the main source of conflict and of underinvestment, because nobody invests in an asset whose ownership is uncertain.

 Written agreements, even simple ones, reduce both conflict and the cost of disagreement (FAO, 2011; IFAD, 2021).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 7, 'Exercises',
 '1. List your farm decisions by who makes them.

 2. Set a money threshold for shared decisions.

 3. Write the rule your family will use for land use.

 4. Hold one meeting with an agenda and a record.

 5. Note one expectation that was never spoken.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 8, 'Case study: the herd that was sold twice',
 'Two brothers shared a dairy herd. One sold three cows for school fees without telling the other.

 The second brother, believing the herd was intact, planned a loan on its value and was refused when the lender checked.

 The loss was not only the cows. It was the plan built on an assumption nobody had agreed.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 9, 'Indicative figures',
 'Farms with a written decision rule: disagreements fall sharply because the rule, not the person, decides.

 A simple family agreement can be one page: who owns what, who decides what, how income is split, how disputes are settled, what happens on exit.

 The cost is an evening; the alternative is often years.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 10, 'Going deeper: succession and investment',
 'Nobody invests in an asset whose ownership is uncertain. That is why unclear succession suppresses investment in trees, buildings and machinery.

 Naming the successor or the arrangement, even provisionally, changes what people are willing to build.

 This is a management decision with financial consequences, not merely a family matter.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 11, 'Glossary',
 'Governance: the rules for who decides what.

 Decision rights: the authority to make a particular choice.

 Succession: the transfer of the farm to the next generation.

 Collective action: people working together under shared rules.

 Attrition: a decision made by exhaustion rather than merit.

 Family agreement: a written statement of rights and rules.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 12, 'Self-assessment',
 '1. What is governance? 2. Which decisions should be shared? 3. Why does unclear succession suppress investment? 4. What did the brothers agree instead of arguing? 5. Who decides land use on your farm?

 Key: 1. Rules for who decides what. 2. Large money, land use, long-term investment. 3. Because ownership of the returns is uncertain. 4. A rule based on margin per constrained unit. 5. Any honest answer.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 13, 'Quiz A: recall (5 marks)',
 '1. Define decision rights. 2. What is succession? 3. Why do meetings need records? 4. What is decision by attrition? 5. True or false: governance is only relevant for large farms.

 Key: 1. Authority to make choices. 2. Transfer of the farm. 3. So agreements do not dissolve. 4. The most tired person gives in. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 14, 'Quiz B: application (10 marks)',
 '1. Two joint owners want different crops. Propose a rule and explain why it works better than argument. (6)

 2. A sibling sells livestock without notice. What two governance fixes apply? (4)

 Key: 1. A rule based on the highest margin per unit of the binding constraint, agreed in advance and reviewed annually. 2. A decision rights table with a money threshold, and a shared record of livestock sales.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 15, 'Case study: the farm that split over a motorbike',
 'Two cousins farmed together and disagreed over buying a motorbike for transport.

 The disagreement was not about the motorbike. It was about who had authority to spend 120,000 of shared money.

 Writing a spending threshold and a decision owner for vehicles ended a conflict that had run for two seasons.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 16, 'Case study: the family meeting that kept a farm together',
 'A family farm held a meeting every planting season with three items: the plan, the money, and the risks.

 Each meeting produced half a page of decisions with dates. Disagreements were recorded rather than resolved by silence.

 Over four seasons the family made two large investments that would have been impossible without the shared record.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: in 12,000, closing 22,000. M2: out 9,000, closing 13,000. M3: in 15,000, closing 28,000. M4: out 11,000, closing 17,000. M5: in 14,000, closing 31,000. M6: out 8,000, closing 23,000.

 Check: 10 + 12 - 9 + 15 - 11 + 14 - 8 = 23.

 Shared money needs a shared view of this table, which is why governance and cash records belong together.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 18, 'Regional variation notes',
 'Highlands: land fragmentation among heirs makes succession agreements urgent.

 Semi-arid: shared livestock and water points need clear use rules.

 Lake basin: joint ownership of boats and land is common; decision rights matter.

 Coastal: absent family members create authority gaps that need writing down.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 19, 'Worksheet',
 'Write your decision rights table and one rule your farm will use for the next contested decision. Note the decision owner.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 20, 'Mastery checklist',
 'I know who decides what on my farm. Large money decisions are shared and recorded. We have a rule for contested choices. I have thought about succession.');

-- ------------------------------------------------------------
-- Decision lesson 10 — Building a Decision Log and Learning Loop
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 1, 'Experience is not the same as learning',
 'Twenty years of farming can produce twenty years of the same mistakes if nothing is written down.

 A decision log converts experience into evidence: what was decided, what was expected, and what happened.

 It is the cheapest improvement available to any farm, because it uses data you already generate (Kahneman, 2011).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 2, 'What an entry contains',
 'Date, decision, options considered, figures used, choice made, expected outcome, review date.

 Six lines. Written at the time, not at the end of the season.

 The expected outcome is the most important line, because it is what makes the review possible.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 3, 'The review cycle',
 'Monthly: did the actions happen. Seasonal: did the expected outcomes occur. Annual: which patterns recur.

 The three cycles answer different questions, and the annual one is where the rules come from.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 4, 'Worked example: three seasons of entries',
 'Season one: expected 2,700 kg, actual 2,400. Season two: expected 2,700, actual 2,700. Season three: expected 2,600, actual 2,100.

 Across three seasons the estimates averaged 2,667 against an actual average of 2,400, an 11 percent optimism bias.

 Applying a 10 percent discount to future yield estimates made the next budget accurate. The log revealed a bias no single season could show.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 5, 'What commonly goes wrong',
 'Recording decisions after seeing the outcome, which guarantees the log agrees with you. Recording only successes.

 Writing expectations vaguely, so the review cannot disagree. And keeping the log separate from the records it depends on.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 6, 'What the evidence says',
 'Decision journals are used in professional practice precisely because memory reconstructs and rationalises after the fact.

 Reviews that compare expectation with outcome improve calibration: people become more accurate about their own forecasts.

 On farms, the same mechanism turns three seasons of records into written decision rules (Kahneman, 2011; Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 7, 'Exercises',
 '1. Write one log entry today, including the expected outcome.

 2. Set review dates for the month, season and year.

 3. Review last season decision against what happened.

 4. Estimate your own optimism bias.

 5. Write one decision rule from your log.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 8, 'Case study: the rule that came from the log',
 'A farmer logged four seasons of planting dates and yields.

 The log showed that every season planted after the second week of the rains lost at least 20 percent of yield, regardless of inputs.

 He wrote a rule: plant by week two, or switch to a shorter variety. The rule came from his own data, not from a poster.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 9, 'Indicative figures',
 'A log entry: three to five minutes.

 Entries per season: ten to twenty major decisions.

 A written decision rule after three seasons: two to five, which is enough to change the farm.

 The cost of the system is under two hours a year.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 10, 'Going deeper: from log to business plan',
 'The recurring rules, the enterprise margins and the risk responses, taken together, are a farm business plan written in your own evidence.

 This is the difference between a plan copied from a template and a plan that describes your farm.

 Three seasons of a log make the second possible.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 11, 'Glossary',
 'Decision log: a written record of decisions and their expected outcomes.

 Calibration: how close your forecasts are to reality.

 Review cycle: the schedule of monthly, seasonal and annual reviews.

 Optimism bias: a consistent tendency to overestimate favourable outcomes.

 Decision rule: a standing choice derived from your own evidence.

 Learning loop: the cycle from decision to outcome to adjustment.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 12, 'Self-assessment',
 '1. What does a log entry contain? 2. Why record the expected outcome? 3. What bias appeared in the example? 4. What does an annual review produce? 5. What rule could come from your data?

 Key: 1. Date, decision, options, figures, choice, expected outcome, review date. 2. It makes review possible. 3. Optimism, about 11 percent. 4. Decision rules. 5. Any rule grounded in your records.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 13, 'Quiz A: recall (5 marks)',
 '1. Define a decision log. 2. What is calibration? 3. Why is memory unreliable here? 4. What is a decision rule? 5. True or false: logs should be written after the outcome.

 Key: 1. A written record of decisions. 2. Forecast accuracy. 3. It reconstructs and rationalises. 4. A standing choice from evidence. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 14, 'Quiz B: application (10 marks)',
 '1. Expected 2,667 average, actual 2,400. Compute the bias. (4)

 2. How would you use that finding in next season budget? (3)

 3. What does this show that one season could not? (3)

 Key: 1. About 11 percent optimistic. 2. Discount yield estimates by 10 percent. 3. A systematic pattern, rather than a single random error.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 15, 'Case study: the log written from memory',
 'A farmer wrote his log at the end of the season, after harvest, when the outcomes were known.

 Every entry concluded that the decision had been reasonable, and the log taught him nothing.

 Written at the time, the same decisions would have revealed two expensive errors.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 16, 'Case study: three rules from three seasons',
 'A dairy farmer logged concentrate use, milk response and culling decisions for three seasons.

 The log produced three rules: feed up to two kilograms, cull below 8 litres per day for two months, and buy feed only when the price is below a stated level.

 Together the rules raised margin by about 12 percent without new investment.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: in 13,000, closing 24,000. M2: out 10,000, closing 14,000. M3: in 16,000, closing 30,000. M4: out 12,000, closing 18,000. M5: in 15,000, closing 33,000. M6: out 9,000, closing 24,000.

 Check: 11 + 13 - 10 + 16 - 12 + 15 - 9 = 24.

 The log explains why this table looks as it does, which is the point of keeping it alongside the records.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 18, 'Regional variation notes',
 'Highlands: seasonal reviews at planting and harvest.

 Semi-arid: review after each rain period, since decisions cluster there.

 Lake basin: two cycles a year, one per season.

 Coastal: monthly, because prices and perishability move quickly.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 19, 'Worksheet',
 'Start your decision log today with one entry, including the expected outcome and a review date. Write one rule you already suspect is true and will test.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 20, 'Mastery checklist',
 'I write decisions at the time, with expected outcomes. I review monthly, seasonally and annually. I know my own optimism bias. I have written decision rules from my own evidence.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 9), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 'kahneman2011', 'Thinking, Fast and Slow', 'Kahneman D.', 2011, 'Farrar, Straus and Giroux', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 10), 'hardaker2015', 'Coping with Risk in Agriculture: Applied Decision Analysis (3rd edition)', 'Hardaker J.B., Lien G., Anderson J.R., Huirne R.B.M.', 2015, 'CABI', NULL);
