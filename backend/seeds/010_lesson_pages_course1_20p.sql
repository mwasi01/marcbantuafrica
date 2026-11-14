-- ============================================================
-- SEED 010 — Course 1: pages 13-20 (20 pages per lesson)
-- ============================================================
-- Batch 4, completing Course 1 at the top of the requested range.
--   13  Quiz A: recall and definitions (5 marks, with key)
--   14  Quiz B: application (10 marks, with key)
--   15  Case study: what going wrong looks like
--   16  Case study: a second success, different context
--   17  Worked six-month cash flow
--   18  Regional variation notes
--   19  Your turn: worksheet
--   20  Mastery checklist
--
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
-- Cash flow figures are internally consistent; each page states its own
-- opening balance so the arithmetic can be checked line by line.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/010_lesson_pages_course1_20p.sql

-- ------------------------------------------------------------
-- Lesson 1 — Why Most Farms Struggle
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Define the yield gap. 2. List three of the five costly management failures. 3. What is attainable yield? 4. Convert 2,700 kg to bags of 90 kg. 5. True or false: late planting is solved by spending more on inputs.

 Key: 1. The distance between attainable and actual yield. 2. Any three of late planting, thin stands, mistimed fertiliser, late weeding, post-harvest loss. 3. The yield reached on comparable land with available practice. 4. 30 bags. 5. False, it is solved by earlier decisions.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. A field yields 1,600 kg where 2,700 was expected. Name two likely management causes and the record that would confirm each. (4)

 2. A neighbour claims fertiliser is useless because his yield did not rise. Give two explanations consistent with the evidence. (4)

 3. State one decision you can move earlier next season and its deadline. (2)

 Key: 1. Late planting, confirmed by the crop register planting date; thin stand, confirmed by a plant count. 2. Response varies by soil and rainfall; other constraints such as weeds or low plant population masked it. 3. Any specific decision with a date.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 15, 'Case study: the farm that blamed the seed',
 'A farmer in Bomet changed maize variety three seasons running because yields stayed near 1.5 t per ha. Each season he blamed the seed and bought a different one.

 A record review showed planting dates moving later each year as land preparation was booked at the last minute, and a plant population of about 60 percent of the target because seed was broadcast.

 With the same variety and a proper stand, the next season reached 2.6 t per ha. The variety was never the constraint; the diagnosis was.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 16, 'Case study: a group that closed the gap together',
 'Twelve farmers in Kirinyaga formed a buying and learning group. They agreed on one variety, one planting window and one fertiliser rate, each testing a single change on a strip of their own land.

 Over two seasons average yields rose from about 2.1 to 3.2 t per ha across the group. The mechanism was not the inputs, which were similar to before. It was the shared date discipline and the strip results that showed which practice actually paid on their soils.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening balance 20,000. Month 1: out 12,000 for land preparation, closing 8,000. Month 2: out 9,000 for seed and fertiliser, closing -1,000. Month 3: out 6,000 weeding, closing -7,000. Month 4: in 25,000 early sales, closing 18,000. Month 5: in 40,000 harvest sales, closing 58,000. Month 6: in 15,000, closing 73,000.

 Check: 20,000 - 12,000 - 9,000 - 6,000 + 25,000 + 40,000 + 15,000 = 73,000.

 The lowest point is month 3 at -7,000. That is the number to finance, not the annual total.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands, 1,500 to 2,200 m: long season, high yield potential, main constraint is timely planting and adequate fertiliser.

 Semi-arid, below 1,000 mm: moisture dominates. Variety choice, planting window and dry-spacing matter more than fertiliser rate.

 Lake basin: reliable rainfall but pest and disease pressure higher; scouting and variety resistance carry more weight.

 Coastal lowlands: heat and short seasons; short-maturing varieties and post-harvest moisture control decide much of the outcome.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 19, 'Your turn: worksheet',
 'Complete for your last season. Plot area in acres. Planting date and the date you intended. Seed rate and resulting plant count. Bags of fertiliser applied and when. Number of weedings and timing. Harvest in kg. Price received.

 Then write the gap: expected yield at good management minus actual. Multiply by price to get the value of the gap.

 Finally write the single largest cause you can control, and the date by which you will act on it this season.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 20, 'Mastery checklist',
 'I can explain the yield gap and estimate it for my own field. I can name the five costly failures and rank them for my farm. I keep a planting date and plant count in my records. I have run at least one strip comparison. I know my cost per kilogram. I have one dated management change planned for next season.

 If any box is unticked, revisit pages 1 to 7 before moving to the next lesson.');

-- ------------------------------------------------------------
-- Lesson 2 — Treating Your Farm as a Business
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. Define drawings. 2. Why does an owner salary change the picture of profit? 3. Give one effect of mixing household and farm money. 4. What is owner equity? 5. True or false: family labour has no cost.

 Key: 1. Money the owner takes for personal use. 2. It makes a tested claim on the business, like rent. 3. Farm capital is consumed invisibly. 4. Assets minus liabilities. 5. False, it has an opportunity cost.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. A farm receives 38,000 monthly and says it is profitable, but no records exist. Name three checks to run. (6)

 2. Milk income is 38,000 and feed is 19,000. What is feed as a share of revenue, and why does it matter? (2)

 3. State two items that belong on the asset list but are usually forgotten. (2)

 Key: 1. Separate wallets, compute feed and transport shares of revenue, compare cash in against cash out excluding drawings. 2. 50 percent, because it is the largest single cost and small formulation errors matter. 3. Store and equipment, livestock, receivables.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 15, 'Case study: the farm that ate its capital',
 'A poultry farmer in Thika kept one wallet. When school fees were due, she sold a batch of layers earlier than planned. When the feed mill demanded cash, she sold eggs at a discount.

 After two years the flock was smaller and there was no equipment reserve. The business had not been unprofitable; it had been used as a household account, and each withdrawal looked small at the time.

 The fix was a fixed monthly drawing and a separate feed wallet.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 16, 'Case study: a farm that paid itself first',
 'A two-acre vegetable and dairy farm in Nyandarua set a rule: every Monday, 8,000 moved from the farm wallet to the household wallet as the owner salary, and never back.

 When a bad month came, the farm had to say so out loud rather than quietly absorbing the shortfall. The owner cut household costs instead of raiding working capital.

 Over three years, equity grew because the farm was never silently consumed.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening farm wallet 5,000. M1: in 10,000, out 9,000, closing 6,000. M2: in 10,000, out 11,000, closing 5,000. M3: in 9,000, out 11,000, closing 3,000. M4: in 12,000, out 10,000, closing 5,000. M5: in 14,000, out 11,000, closing 8,000. M6: in 16,000, out 12,000, closing 12,000.

 The owner salary of 8,000 is inside the out column each month. Check: 5,000 + 10 + 10 + 9 + 12 + 14 + 16 - 9 - 11 - 11 - 10 - 11 - 12 = 12,000.

 Note M2 and M3 were below the salary comfort zone, which is exactly what the separate wallet revealed.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands: dairy and horticulture make monthly cash common, so an owner salary is easy to formalise.

 Semi-arid: income is seasonal, so the salary should be paid from a smoothed reserve rather than monthly farm cash.

 Lake basin: mixed fishing and farming households often share cash; separation is harder but more valuable.

 Peri-urban: land rents and wage work compete with farming; opportunity cost of family labour is highest here and must be priced.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 19, 'Your turn: worksheet',
 'Write your monthly minimum household need. Write your expected monthly farm surplus from the last three months of records. If surplus exceeds need, set the salary at need and hold the difference as reserve. If not, set a lower salary and a date to review.

 Then list your assets with replacement values, your debts with monthly payments, and compute equity.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 20, 'Mastery checklist',
 'I have separate farm and household money. I pay myself a stated amount on a stated date. I can state feed or inputs as a share of revenue. I maintain an asset list and a debt list. I know my equity. I can explain to a lender what the business earns without counting household money.');

-- ------------------------------------------------------------
-- Lesson 3 — Understanding Your Costs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define a variable cost with one example. 2. Define a fixed cost with one example. 3. Name two commonly omitted non-cash costs. 4. If variable cost is 29,400 and yield 2,700 kg, what is cost per kg? 5. True or false: total cost comparisons rank enterprises correctly.

 Key: 1. Changes with output, such as seed. 2. Does not change in the season, such as rent. 3. Depreciation, family labour, shrinkage. 4. About 10.90. 5. False, compare per unit.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. A sprayer costs 18,000 and lasts six seasons, serving two acres. What is the depreciation per acre per season? (2)

 2. Input credit of 20,000 for four months at 24 percent annual interest: what is the interest cost? (2)

 3. A crop loses 4 percent of 3,000 kg in store. What is the loss in kg and its value at KES 45? (4)

 4. Name one decision each line above should change. (2)

 Key: 1. 1,500 per acre per season. 2. About 1,600. 3. 120 kg, worth 5,400. 4. Any decision that prices or times the asset, the credit and the storage respectively.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 15, 'Case study: the cost sheet that changed a variety',
 'A farmer in Embu compared two maize varieties on cost per kilogram rather than per acre. Variety A yielded 2,900 kg with a variable cost of 31,000, giving 10.69 per kg. Variety B yielded 2,500 kg with a variable cost of 31,000, giving 12.40 per kg.

 On total cost alone they looked identical, both about 31,000. Per kilogram, A was 14 percent cheaper to produce. He switched, and the same acreage produced more margin with no extra spend.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 16, 'Case study: transport, the quiet 10 percent',
 'A vegetable grower in Kajiado sold at two markets. The nearer market paid 10 less per crate; the farther market paid more but required 900 in transport per trip for 40 crates.

 Per crate, the far market gained 10 but cost 22.50 in transport. The nearer market was better by 12.50 per crate even though its price looked worse.

 Transport belongs inside the cost per unit, not in a separate mental category.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1 out 14,000 for seed and fertiliser, closing -2,000. M2 out 6,000 weeding, closing -8,000. M3 out 3,000 spray, closing -11,000. M4 in 0, closing -11,000. M5 in 45,000 harvest sales, closing 34,000. M6 out 9,000 transport and bags, in 20,000, closing 45,000.

 Check: 12 - 14 - 6 - 3 + 0 + 45 + 20 - 9 = 45.

 Costs cluster before income, which is why cost per kilogram and cash timing must be read together.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: fertiliser and labour dominate; transport is modest. Depreciation on sprayers and stores is the usual omission.

 Semi-arid: seed and moisture-related replanting raise variable cost; transport to water and market may exceed input costs.

 Lake basin: pest and disease costs are higher, so spray frequency enters the cost sheet as a major line.

 Coastal: labour can be scarcer in peak season and more expensive; post-harvest losses from humidity are high.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 19, 'Your turn: worksheet',
 'List every cost for one acre of your main crop. Mark V or F. Add lines for transport, shrinkage, interest and depreciation. Total variable cost. Divide by your actual yield in kg. Compare with the price you received.

 If cost per kg exceeds price, identify the single line with the largest possible reduction and price that change.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 20, 'Mastery checklist',
 'I can separate variable and fixed costs. I know my cost per kilogram, not just total spend. I include transport, shrinkage, interest and depreciation. I can compute depreciation and interest for my own equipment and credit. I can compare two enterprises on a unit basis.');

-- ------------------------------------------------------------
-- Lesson 4 — Introduction to Farm Records
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. State the four minimum fields for any entry. 2. Name the four registers. 3. Why is a smaller form more likely to survive? 4. How many kg is one bag of maize? 5. True or false: records are only for lenders.

 Key: 1. Date, item, quantity, amount. 2. Crop, livestock, cash, labour. 3. Because the daily burden determines whether it continues. 4. 90 kg. 5. False, they are for your own decisions first.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Write the entries for: bought two fertiliser bags at 3,800 each on 4 March, paid by mobile money. (2)

 2. A farmer records maize in bags in one month and kilograms in the next. Name two problems this creates. (4)

 3. Design a monthly review: when, how long, and three questions asked. (4)

 Key: 1. Date 4 March; item fertiliser, quantity 2 bags, amount 7,600, method mobile money. 2. Breaks comparison and totals; makes cost per kg wrong. 3. Last day of month, fifteen minutes, what did I spend most on, what surprised me, what will I change.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 15, 'Case study: the abandoned notebook',
 'A group of twenty farmers in Makueni each received a ten-page record form. Five fields were printed, then thirty more for detail. Within three weeks nineteen had stopped filling it in.

 The one who continued used a four-field exercise book. At the end of the season only she could say which cow was losing money.

 The lesson was not about motivation. It was about design: the form asked for more than the decision required.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 16, 'Case study: records that unlocked a contract',
 'A mango aggregator in Machakos required weekly delivery volumes and quality grades before signing. A farmer with two seasons of harvest records could show consistent supply and was signed at a fixed price.

 The neighbouring farm, with similar trees and yield, had no records and was offered spot pricing only. The difference in realised price was about 15 percent.

 Records are commercial infrastructure, not bookkeeping.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: in 6,000 milk, out 5,000 feed, closing 9,000. M2: in 6,500, out 6,000, closing 9,500. M3: in 6,000, out 7,000 vet, closing 8,500. M4: in 7,000, out 5,500, closing 10,000. M5: in 7,500, out 6,000, closing 11,500. M6: in 8,000, out 6,200, closing 13,300.

 Check: 8 + 6 + 6.5 + 6 + 7 + 7.5 + 8 - 5 - 6 - 7 - 5.5 - 6 - 6.2 = 13.3 thousand.

 The vet month is visible because it was recorded. That single line justified a preventive health plan.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: multiple enterprises make a subdivided book essential; one register per enterprise quickly becomes unmanageable.

 Semi-arid: rainfall records matter more than usual; add a simple rain gauge line.

 Lake basin: fish and farm income often mix; one cash register with clear categories keeps them separable.

 Coastal: humidity losses vary by month; record storage duration alongside quantity sold.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 19, 'Your turn: worksheet',
 'Open your record book or the Records screen. Create the four sections. Enter today transaction. Set a recurring reminder for the last day of each month for a fifteen-minute review.

 Then write the three questions you will ask at the next review and the date.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 20, 'Mastery checklist',
 'I record daily with four fields. I use one place. I keep consistent units and know the conversions. I review monthly and write an action. I can produce three months of figures on request. My records have already answered one decision.');

-- ------------------------------------------------------------
-- Lesson 5 — Planning Your Season
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. What sets the season plan before anything else? 2. Name three items that must be booked before planting. 3. What is staggered planting for? 4. Which variety type tolerates late planting better? 5. True or false: planning for an average season is sufficient.

 Key: 1. Expected rainfall onset and length. 2. Land preparation, inputs, labour. 3. Spreading risk across dates. 4. Short-maturing. 5. False, plan for dry spells.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. Your window is 15 to 25 March. Land preparation takes ten days and must finish two days before planting. Set the latest start date. (3)

 2. Expected yield is 2,700 kg and three weeks delay costs about 25 percent. What yield and revenue loss at KES 45? (4)

 3. Name two contingency actions if the rains fail for two weeks after planting. (3)

 Key: 1. 13 March. 2. About 675 kg and 30,375. 3. Replant with a short-maturing variety; shift labour to another enterprise; draw on reserve.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 15, 'Case study: the season planned on a phone call',
 'A farmer in Kitui waited for a neighbour tractor. The neighbour had three farms ahead. Planting slipped from the first week of the rains to the fifth.

 Yield fell to about 1,300 kg per acre against 2,400 the season before. The tractor saving was 1,500. The loss was over 45,000.

 The plan existed in his head. Nothing had been booked, so nothing was guaranteed.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 16, 'Case study: staggered planting in Makueni',
 'A farmer with four acres split planting across three dates two weeks apart, using a short-maturing variety for the last date.

 In a season with a three-week dry spell at flowering, the first block lost heavily, the second lost moderately and the third largely escaped. Total harvest was about 85 percent of a normal season.

 A single planting date in that season would have lost roughly 40 percent. The cost of staggering was some inconvenience and a slightly lower average yield.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 8,000 land preparation, closing 2,000. M2: out 11,000 seed and fertiliser, closing -9,000. M3: out 5,000 weeding, closing -14,000. M4: in 0, closing -14,000. M5: in 38,000, closing 24,000. M6: in 12,000, closing 36,000.

 Check: 10 - 8 - 11 - 5 + 38 + 12 = 36.

 Planning the dates changed nothing in this table except that the inputs arrived in M2 rather than M3, which protected the planting window.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: one long season; the window is narrow and delays are expensive.

 Semi-arid: two short opportunities, often short rains as well; the second window is a real option, not an afterthought.

 Lake basin: two seasons with different pest pressure; plan scouting differently for each.

 Coastal: heat shortens the effective window; short-maturing varieties and early planting matter most.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 19, 'Your turn: worksheet',
 'Write your window, then the latest date for each prerequisite: land preparation start, seed on farm, fertiliser on farm, labour confirmed, spray available, store prepared. Add the name of the person responsible for each.

 Mark any line without a date as a risk and fix it this week.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 20, 'Mastery checklist',
 'I know my planting window and the latest dates for every prerequisite. Each prerequisite has a name and a date. I have a dry-spell contingency written down. I have considered staggering. I record the actual planting date so next season plan is informed.');

-- ------------------------------------------------------------
-- Lesson 6 — Enterprise Budgets
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Name the four blocks of an enterprise budget. 2. What does gross margin exclude? 3. What is sensitivity testing? 4. Why must units be consistent? 5. True or false: a budget is a forecast.

 Key: 1. Revenue, variable costs, gross margin, fixed and overhead. 2. Fixed and overhead costs. 3. Changing one assumption at a time to see the effect. 4. Mixed units make the arithmetic meaningless. 5. False, it is structured assumptions.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. Revenue 121,500, variable cost 29,400, fixed 12,900: compute gross and net margin. (4)

 2. Price falls 20 percent. Recompute net margin. (4)

 3. Name the two assumptions you would test first and why. (2)

 Key: 1. Gross 92,100, net 79,200. 2. Revenue 97,200, net 54,900. 3. Price and yield, because they vary most and drive the result.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 15, 'Case study: the budget with mixed units',
 'A farmer budgeted seed per kilogram, fertiliser per bag, yield per hectare and price per debe. The result showed a large profit on two acres.

 When units were normalised to kilograms and acres, the enterprise was actually making a small loss, because the price had been entered per debe but applied to kilograms.

 The error was not arithmetic. It was unit discipline, and it had survived three seasons.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 16, 'Case study: budgeting a second enterprise honestly',
 'A dairy and maize farm added a poultry enterprise. The budget used the farm existing labour and counted it as free, and assumed a 90 percent survival rate.

 Actual survival was 82 percent and labour was hired at peak. Net margin fell from a budgeted 48,000 per cycle to about 21,000.

 The enterprise was still worth running, but only after the budget was rebuilt with realistic mortality and paid labour.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 6,000. M1: out 9,000 inputs, closing -3,000. M2: out 4,000 labour, closing -7,000. M3: out 2,000 spray, closing -9,000. M4: in 20,000 early sales, closing 11,000. M5: in 30,000, closing 41,000. M6: in 10,000, closing 51,000.

 Check: 6 - 9 - 4 - 2 + 20 + 30 + 10 = 51.

 A budget showed a healthy net margin for the season. Only the cash flow showed that months 1 to 3 needed 9,000 of bridging money.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: budgets are input-heavy and relatively predictable; price is the main variable.

 Semi-arid: yields vary widely, so budget a pessimistic, expected and optimistic yield.

 Lake basin: pest control costs should be budgeted at a realistic frequency, not a minimum.

 Peri-urban: land rent and labour are the largest lines and should be budgeted at market rates, not family rates.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 19, 'Your turn: worksheet',
 'Build one enterprise budget for next season. Use last season actual costs. Then produce three versions: price down 20 percent, yield down 20 percent, largest cost up a third.

 Decide whether you would still plant under the pessimistic version. Write that decision down.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 20, 'Mastery checklist',
 'I can build the four blocks. I use one unit throughout. I include family labour and fixed costs. I have tested three sensitivities. I know the price at which the enterprise stops being worth planting. I compare budget with actual at harvest.');

-- ------------------------------------------------------------
-- Lesson 7 — Cash Flow Basics
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 13, 'Quiz A: recall (5 marks)',
 '1. Define liquidity. 2. Why can a profitable farm fail? 3. What is a reserve sized to? 4. When is selling at harvest rational? 5. True or false: profit and cash are the same.

 Key: 1. Ability to meet payments as they fall due. 2. Obligations arrive before income. 3. One month of fixed costs. 4. When the cost of waiting exceeds the expected price gain. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 14, 'Quiz B: application (10 marks)',
 '1. Opening 15,000. Weeks 1-3 out 18,000. Weeks 4-6 out 6,000 and 12,000 household. What is the gap? (4)

 2. Price is 38 now and 48 in four months. Storage loss 4 percent. Is holding better than selling, before financing? (4)

 3. Name two ways to fund a forecast gap. (2)

 Key: 1. About -21,000. 2. Holding gains 10,000 per tonne less about 1,920 loss, so yes before financing costs. 3. Reserve, staged sales, short-term credit, delayed purchase.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 15, 'Case study: the loan taken too late',
 'A farmer in Bungoma realised in week eight that money would not reach harvest. He approached a lender then and received funds in week eleven.

 Between weeks eight and eleven he sold 600 kg at 32 instead of the later 45, losing about 7,800, and paid a rushed transport premium.

 The gap had been foreseeable in week one. Waiting turned a financing problem into a loss.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 16, 'Case study: the reserve that paid for itself',
 'A dairy farmer in Kiambu set aside one month of fixed costs, about 18,000, after three months of building it from surplus.

 Two seasons later a milk buyer delayed payment by five weeks. The reserve covered feed and wages, and no cow was sold.

 The reserve earned no interest. It saved an asset worth far more than the interest.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 17, 'Worked six-month cash flow',
 'Opening 18,000. M1: in 12,000, out 14,000, closing 16,000. M2: in 10,000, out 16,000, closing 10,000. M3: in 9,000, out 15,000, closing 4,000. M4: in 24,000, out 12,000, closing 16,000. M5: in 30,000, out 11,000, closing 35,000. M6: in 14,000, out 13,000, closing 36,000.

 Check: 18 + 12 + 10 + 9 + 24 + 30 + 14 - 14 - 16 - 15 - 12 - 11 - 13 = 36.

 The reserve is visible in the opening balance, and it is the only reason month 3 does not go negative.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 18, 'Regional variation notes',
 'Highlands: monthly milk income smooths cash, so gaps are shorter but larger at planting.

 Semi-arid: single harvest, long gap; reserve sizing of two to three months of fixed costs is more realistic.

 Lake basin: two seasons reduce gap length but double input peaks.

 Coastal: tourism and fishing incomes can bridge farm gaps, so opportunity cost of cash differs.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 19, 'Your turn: worksheet',
 'Build a thirteen-week or six-month cash flow with your own dates. Find the lowest closing balance. Write the week or month it occurs and the amount.

 Then write the funding plan: which source, arranged by which date.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 20, 'Mastery checklist',
 'I can build a cash flow forecast. I know my lowest point and its date. I have a funding plan arranged in advance. I hold or am building a reserve. I can compute whether storage pays after losses and interest.');

-- ------------------------------------------------------------
-- Lesson 8 — Break-Even Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 13, 'Quiz A: recall (5 marks)',
 '1. State the break-even formula for one enterprise. 2. Define contribution margin. 3. What is margin of safety? 4. Which is more sensitive, price or fixed cost? 5. True or false: break-even is fixed for the season.

 Key: 1. Fixed costs divided by contribution per unit. 2. Price minus variable cost per unit. 3. Expected output minus break-even as a share of expected output. 4. Price. 5. False, it moves with price and cost.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 14, 'Quiz B: application (10 marks)',
 '1. Fixed 12,900, price 38, variable cost 10.90: compute break-even. (3)

 2. Yield is 2,700 kg. What is the margin of safety? (3)

 3. Two enterprises share fixed costs. Explain how to compute a blended break-even. (4)

 Key: 1. About 476 kg. 2. About 82 percent. 3. Weight each contribution by revenue share, divide fixed costs by the blended margin.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 15, 'Case study: the average price that never happened',
 'A farmer computed break-even at KES 48, the average of prices he remembered. In the month he actually sold, the price was 36.

 Break-even at 36 was about a third higher than his estimate, and his harvest cleared it only narrowly. He had planned against a number that did not exist.

 From then on he computed three break-evens, at the remembered average, the lowest recent price and a pessimistic price.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 16, 'Case study: break-even that stopped an expansion',
 'A tomato grower planned to double area. Break-even at his pessimistic price required 82 percent of expected yield, and his three-season average utilisation was 75 percent.

 The expansion would have increased the chance of loss, not profit. He expanded by half instead and kept the remainder for a second crop.

 The arithmetic did not predict the season. It priced the risk.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 17, 'Worked six-month cash flow',
 'Opening 4,000. M1: out 8,000 inputs, closing -4,000. M2: out 3,000, closing -7,000. M3: out 2,000, closing -9,000. M4: in 26,000, closing 17,000. M5: in 22,000, closing 39,000. M6: in 8,000, closing 47,000.

 Check: 4 - 8 - 3 - 2 + 26 + 22 + 8 = 47.

 Break-even told you whether to plant. This table tells you whether you can survive to harvest: 9,000 of bridging money is needed by month 3.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 18, 'Regional variation notes',
 'Highlands: stable yields mean break-even is driven mainly by price.

 Semi-arid: yield variance dominates; compute break-even against a poor-year yield, not an average.

 Lake basin: two seasons allow recovery, so a single weak break-even is less fatal.

 Coastal: perishability raises variable costs and shrinks contribution, pushing break-even close to expected yield.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 19, 'Your turn: worksheet',
 'List fixed costs for your main enterprise. Compute contribution per unit at three prices: last season, half of last season, and a pessimistic case. Compute break-even for each.

 Write the yield below which you would not plant.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 20, 'Mastery checklist',
 'I can compute break-even from my own numbers. I use three prices, not one. I can compute margin of safety. I know the yield below which the enterprise is not worth planting. I understand blended break-even for a mixed farm.');

-- ------------------------------------------------------------
-- Lesson 9 — Marginal Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 13, 'Quiz A: recall (5 marks)',
 '1. Define marginal return. 2. What is diminishing returns? 3. What is a sunk cost? 4. Why do blanket recommendations underperform? 5. True or false: if an enterprise is profitable, more of it is always better.

 Key: 1. Added output or revenue from one more unit of input. 2. Each extra unit adds less than the previous. 3. Money already spent and unrecoverable. 4. They ignore local soil and rainfall variation. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 14, 'Quiz B: application (10 marks)',
 '1. Added yield from a bag is 200 kg, price 45, bag cost 3,800. Should you apply it? (3)

 2. Same bag, added yield 60 kg. Should you apply it? (3)

 3. Explain why a strip trial beats a demonstration plot. (4)

 Key: 1. Yes, 9,000 against 3,800. 2. No, 2,700 against 3,800. 3. It compares against your own control on your own soil, which is the only comparison that answers your question.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 15, 'Case study: the sunk cost that ran for three seasons',
 'A farmer planted a crop in a field that had failed twice. Each season he reasoned that he had already invested in soil preparation and could not abandon it.

 Three seasons produced a cumulative loss of about 60,000. The investment was gone in season one; continuing simply added to the loss.

 Sunk costs cannot be recovered, which is precisely why they should not influence the next decision.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 16, 'Case study: intensifying before expanding',
 'A farmer had one acre with reliable water and three acres of marginal land. He planned to expand to four acres.

 A marginal comparison showed added net return per acre of about 28,000 on the irrigated acre through better seed, fertiliser and timing, against about 9,000 on a new marginal acre.

 He intensified the good acre first, then expanded one acre. The sequencing mattered more than the ambition.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 17, 'Worked six-month cash flow',
 'Opening 5,000. M1: out 6,000 inputs, closing -1,000. M2: out 3,000 extra fertiliser, closing -4,000. M3: out 2,000, closing -6,000. M4: in 18,000, closing 12,000. M5: in 16,000, closing 28,000. M6: in 6,000, closing 34,000.

 Check: 5 - 6 - 3 - 2 + 18 + 16 + 6 = 34.

 The extra 3,000 in month 2 was the marginal decision under test. It returned about 11,000 in month 4. Not every marginal spend pays; this one did.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 18, 'Regional variation notes',
 'Highlands: high potential means the response curve is usually longer, so more input pays before flattening.

 Semi-arid: response flattens early because moisture limits it; small rates with good timing often beat large rates.

 Lake basin: strong variety response but disease pressure can consume gains; sequence matters.

 Coastal: salinity and heat can cap response; test before applying blanket rates.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 19, 'Your turn: worksheet',
 'Choose one input. Design a three-strip trial: zero, current rate, current plus one unit. Record yield per strip.

 Compute added revenue and added cost per step. State the rate you will use next season and why.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 20, 'Mastery checklist',
 'I decide at the margin. I have run or planned a strip trial. I know my response curve for at least one input. I ignore sunk costs deliberately. I can explain why intensification usually beats expansion on marginal land.');

-- ------------------------------------------------------------
-- Lesson 10 — Risk Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 13, 'Quiz A: recall (5 marks)',
 '1. Name the five risk families. 2. Define basis risk. 3. What does diversification require of enterprises? 4. How large a reserve for a single-harvest system? 5. True or false: risk management lowers average return.

 Key: 1. Production, price, finance, institutional, personal. 2. Mismatch between index and actual loss. 3. That they fail differently. 4. Two to three months of fixed costs. 5. Usually true in exchange for a lower worst case.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 14, 'Quiz B: application (10 marks)',
 '1. Rank three risks for a maize-only farm by likelihood times impact. (4)

 2. Give two responses that cost no premium. (4)

 3. When would you not buy index insurance? (2)

 Key: 1. Any justified ranking, usually drought, price, pest. 2. Diversification, staggered planting, reserve, staggered sales. 3. When basis risk is high or the premium exceeds the reserve it would replace.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 15, 'Case study: the single buyer',
 'A farmer supplied one hotel with vegetables. The hotel changed ownership and paused orders for two months.

 With no second buyer, produce was sold at farm gate at half the contract price. The income loss exceeded the value of the discount the hotel had offered.

 The risk was institutional, not agronomic, and a second buyer would have cost almost nothing to maintain.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 16, 'Case study: the reserve that became an asset',
 'A group savings scheme in Meru required members to hold one month of farm fixed costs and to lend internally at modest interest.

 Over four years the group funded three seasons of replanting after failed rains without external borrowing. No member sold land.

 What looked like idle cash was working capital for the group as a whole.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 17, 'Worked six-month cash flow',
 'Opening 15,000, held as reserve. M1: in 10,000, out 9,000, closing 16,000. M2: in 9,000, out 10,000, closing 15,000. M3: in 8,000, out 11,000, closing 12,000. M4: in 7,000, out 12,000, closing 7,000. M5: in 20,000, out 10,000, closing 17,000. M6: in 12,000, out 9,000, closing 20,000.

 Check: 15 + 10 + 9 + 8 + 7 + 20 + 12 - 9 - 10 - 11 - 12 - 10 - 9 = 20.

 The reserve absorbed a four-month decline without any distress sale.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 18, 'Regional variation notes',
 'Highlands: hail and disease are the production risks; frost in some zones.

 Semi-arid: drought dominates, so reserves and drought-tolerant varieties matter most.

 Lake basin: flooding and pest outbreaks; transport disruption is a real risk.

 Coastal: cyclones and salinity; also market dependence on tourism seasonality.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 19, 'Your turn: worksheet',
 'Write your top three risks. For each, give likelihood, impact and one response you can execute. Mark the response as cost-free, low cost or insurance.

 Choose the two cheapest responses and start them this month.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 20, 'Mastery checklist',
 'I have named my top risks. I have at least one response per risk. I hold or am building a reserve. I have more than one buyer or market. I understand any insurance trigger I buy. I review risks each season.');

-- ------------------------------------------------------------
-- Lesson 11 — Using Data to Decide
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 13, 'Quiz A: recall (5 marks)',
 '1. What is a decision log? 2. Why does an average mislead? 3. How many seasons before a structural decision? 4. What is a sunk cost? 5. True or false: memory is a reliable substitute for records.

 Key: 1. A written record of decisions, figures and outcomes. 2. It hides the range of outcomes. 3. At least three. 4. Money already spent. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 14, 'Quiz B: application (10 marks)',
 '1. Margins: 92,100; 61,000; 78,000. Compute mean and range. (3)

 2. Which figure would you use to size the cash needed and why? (4)

 3. Name two biases that records counteract. (3)

 Key: 1. Mean 77,033, range 31,100. 2. The worst case, 61,000, because financing must survive the bad season. 3. Memory bias and sunk cost reasoning.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 15, 'Case study: the decision made on one good year',
 'A farmer grew a new crop after one exceptional season. He assumed the yield and price would repeat, borrowed for inputs and planted twice the area.

 The next season yield was 60 percent lower and the price 25 percent lower. The loan consumed the following season working capital.

 One season is an anecdote. The decision would have looked different with three seasons of data.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 16, 'Case study: three seasons that changed the rotation',
 'A farmer in Tharaka Nithi recorded three seasons of maize, beans and green grams. Green grams had the only margin that never fell below the cost of the land, though the average was the lowest.

 He shifted one acre to green grams permanently, which stabilised household cash. The average would have hidden this entirely.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: in 11,000, out 10,000, closing 10,000. M2: in 12,000, out 11,000, closing 11,000. M3: in 9,000, out 12,000, closing 8,000. M4: in 14,000, out 11,000, closing 11,000. M5: in 18,000, out 12,000, closing 17,000. M6: in 15,000, out 13,000, closing 19,000.

 Check: 9 + 11 + 12 + 9 + 14 + 18 + 15 - 10 - 11 - 12 - 11 - 12 - 13 = 19.

 Six months of data shows the pattern: M3 is the weak month in three of the last four seasons. That is now a forecast input, not a surprise.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 18, 'Regional variation notes',
 'Highlands: data tends to be more consistent, so averages are more informative but price data matters more.

 Semi-arid: variance is high, so ranges and worst cases dominate decision-making.

 Lake basin: two seasons allow quicker learning cycles; three seasons may be one and a half years.

 Coastal: market seasonality dominates, so price records by month are essential.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 19, 'Your turn: worksheet',
 'Take one decision you face. Write the options. Fill expected yield, price and variable cost from records. Compute margin and note the worst case.

 Write the decision, the date and the figure you will check to know whether you were right.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 20, 'Mastery checklist',
 'I record enough to compute margins. I always look at range with average. I have a decision log. I check outcomes against expectations. I refuse structural decisions on one season of data.');

-- ------------------------------------------------------------
-- Lesson 12 — Your Farm Business Plan
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 13, 'Quiz A: recall (5 marks)',
 '1. Name the six plan sections. 2. How long should a smallholder plan be? 3. Name the four review points. 4. Why not rewrite the plan each season? 5. True or false: a plan is written for lenders.

 Key: 1. Position, goals, enterprise plans, cash flow, risks, measurement. 2. About two pages. 3. Planting, mid-season, harvest, season end. 4. You lose the record of assumptions. 5. False, it is written to run the farm.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 14, 'Quiz B: application (10 marks)',
 '1. A lender rejects your plan. Name two likely reasons and the fix. (4)

 2. Write one goal that is measurable. (2)

 3. Name two things a review should capture. (4)

 Key: 1. No repayment capacity, no cash flow, unknown figures. Fix with records and a monthly cash flow. 2. Any target with a number and a date. 3. What changed and why, and the adjusted forecast for the remaining months.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 15, 'Case study: the ten-page plan nobody read',
 'An extension officer helped a farmer produce a ten-page plan with mission statements and photographs. It was submitted to a fund and never opened again.

 The following season the farmer could not remember the planting targets, and the cash flow was never compared with actuals.

 The plan had been written for the fund, and it worked exactly as intended: it secured a small grant and changed no decision.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 16, 'Case study: the plan that was reviewed four times',
 'A two-acre farm in Muranga wrote a two-page plan and reviewed it at planting, mid-season, harvest and season end, writing one line each time.

 After three years the file showed which goals were consistently missed and why. Cost per acre had improved 18 percent, and two enterprises had been dropped on evidence.

 The plan itself was never longer than two pages.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: out 10,000 planting, closing 2,000. M2: out 7,000, closing -5,000. M3: in 9,000 milk, out 6,000, closing -2,000. M4: in 10,000, out 6,000, closing 2,000. M5: in 26,000 harvest, out 9,000, closing 19,000. M6: in 11,000, out 8,000, closing 22,000.

 Check: 12 - 10 - 7 + 9 - 6 + 10 - 6 + 26 - 9 + 11 - 8 = 22.

 The plan flagged a 5,000 gap in month 2. The reserve covered it and the plan stayed on track.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 18, 'Regional variation notes',
 'Highlands: plan for two enterprises minimum, with monthly cash from milk or horticulture.

 Semi-arid: plan reserves and contingencies first; the enterprise plan comes second.

 Lake basin: plan each season separately, as pest pressure and prices differ.

 Coastal: include market seasonality and transport risk in the plan explicitly.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 19, 'Your turn: worksheet',
 'Write your two-page plan with the six sections. Put a date on every goal. Add four review dates to your calendar.

 Then show the plan to one person who will ask you a hard question about the numbers.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 20, 'Mastery checklist',
 'My plan fits on two pages. Every goal has a number and a date. It contains a monthly cash flow and a risk section. I have four review dates fixed. I can explain the plan without reading it. I have already reviewed it once.');
