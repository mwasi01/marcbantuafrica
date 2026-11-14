-- ============================================================
-- SEED 024 — Course 3 (Decision-Making): lessons 5-8 (20 pages each)
-- ============================================================
--   5  Comparing Enterprises on the Binding Constraint
--   6  Risk, Probability and Expected Value
--   7  Sensitivity and Scenario Planning
--   8  Timing Decisions: When to Plant, Sell and Invest
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/024_lesson_pages_decisions_5_8.sql

-- ------------------------------------------------------------
-- Decision lesson 5 — Comparing Enterprises on the Binding Constraint
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 1, 'The resource that runs out first',
 'Every farm has one resource that limits what it can do: land, cash, labour at peak, water, or storage.

 Comparing enterprises per acre is only correct when land is the binding constraint.

 When cash or labour binds, per-acre comparison can recommend an enterprise you cannot actually run (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 2, 'Margin per unit of the constraint',
 'Divide gross margin by the amount of the binding resource the enterprise requires.

 Per hectare if land binds. Per shilling of working capital if cash binds. Per labour day in the peak week if labour binds.

 This single change of denominator reverses many familiar rankings.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 3, 'Finding the constraint',
 'Ask which limit you hit first in the busiest month. If you could remove one limit for free, which would raise income most?

 That is the constraint. It can change with the season: cash in the planting month, labour in the weeding weeks, storage at harvest.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 4, 'Worked example: one acre, 40,000 cash, limited labour',
 'Maize: gross margin 92,100 per acre, working capital 30,400, labour 40 days. Beans: margin 46,000, capital 26,000, labour 25 days. Tomatoes: margin 150,000, capital 90,000, labour 90 days.

 Tomatoes win per acre but need 90,000 of capital, which is not available. They are infeasible, not merely risky.

 Per shilling of capital: maize 3.03, beans 1.77, tomatoes 1.67. Per labour day: maize 2,303, beans 1,840, tomatoes 1,667.

 Maize wins on every feasible measure, so the choice is unambiguous. The analysis mattered because it excluded an option that looked best.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 5, 'What commonly goes wrong',
 'Comparing on land when cash is the real limit. Ignoring peak labour, so two enterprises that both need the same fortnight look compatible.

 Forgetting water and storage as constraints. And changing the denominator between options, which makes the comparison meaningless.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 6, 'What the evidence says',
 'Farm management analysis treats constrained optimisation as the core of enterprise selection: the best plan maximises return per unit of the resource in shortest supply.

 Extension programmes that ignore constraints recommend enterprise mixes that farmers cannot finance or staff, which is a common reason recommendations are not adopted.

 Identifying the constraint is therefore part of the recommendation, not an optional extra (Kay et al., 2019; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 7, 'Exercises',
 '1. Identify your binding constraint in your busiest month.

 2. Compute margin per unit of that constraint for two enterprises.

 3. Check feasibility of your preferred option.

 4. Compare with your current mix.

 5. Write the change you would make.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 8, 'Case study: the tomato plan that could not be financed',
 'A farmer planned two acres of tomatoes because the per-acre margin was the best on the farm.

 Inputs alone required about 180,000 before any income, which he did not have and could not borrow at affordable cost.

 He planted one acre of maize and a quarter acre of tomatoes instead, which fitted the capital he had.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 9, 'Indicative figures',
 'Working capital per acre of maize: 25,000 to 35,000.

 Per acre of beans: 20,000 to 28,000.

 Per acre of tomatoes: 60,000 to 110,000.

 Labour days per acre: maize 35 to 45, beans 20 to 30, tomatoes 70 to 100.

 Use your own figures where you have them.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 10, 'Going deeper: the shadow price of a constraint',
 'The shadow price is the extra profit you would gain by relaxing a constraint by one unit.

 If an extra 10,000 of working capital would raise profit by 18,000, that capital is worth 1.8 per shilling to you, which tells you what borrowing is worth.

 This is how the constraint and the financing decision connect.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 11, 'Glossary',
 'Binding constraint: the resource that limits the plan first.

 Margin per unit: gross margin divided by the constraint used.

 Feasibility: whether an option can actually be executed.

 Shadow price: the profit gain from one more unit of the constraint.

 Working capital: money tied up before income arrives.

 Peak labour: the busiest weeks for labour.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 12, 'Self-assessment',
 '1. Name four possible constraints. 2. When is per-acre comparison wrong? 3. Compute margin per shilling of capital for beans in the example. 4. Why were tomatoes excluded? 5. What is your constraint?

 Key: 1. Land, cash, labour, water, storage. 2. When land is not the binding limit. 3. 1.77. 4. They were infeasible with 40,000 of capital. 5. Any identified constraint.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. Define a binding constraint. 2. What is a shadow price? 3. Why does peak labour matter? 4. What is feasibility? 5. True or false: the highest per-acre margin is always the right choice.

 Key: 1. The limit that binds first. 2. Profit from relaxing the constraint by one unit. 3. Enterprises can clash for the same weeks. 4. Whether an option can be executed. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. Maize margin 92,100 with 30,400 capital; beans 46,000 with 26,000. Compute margin per shilling. (4)

 2. Cash is limited to 40,000. Which enterprises are feasible? (3)

 3. What does that do to the ranking? (3)

 Key: 1. 3.03 and 1.77. 2. Maize and beans only. 3. It removes tomatoes from consideration regardless of their per-acre margin.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 15, 'Case study: two enterprises, one fortnight',
 'A farmer grew maize and beans on separate plots, both needing weeding in the same two weeks.

 Labour was insufficient and one crop was weeded late. Measured per acre, both looked profitable; measured per peak labour day, the combination was impossible.

 Staggering the planting dates by three weeks solved it without dropping either crop.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 16, 'Case study: the storage constraint',
 'A farmer produced a surplus that exceeded his store. He sold immediately at harvest prices because there was nowhere to keep grain.

 The constraint was storage, not land or capital. A small hermetic investment changed the selling decision more than any cropping change.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: in 12,000, closing 21,000. M2: out 10,000, closing 11,000. M3: in 15,000, closing 26,000. M4: out 11,000, closing 15,000. M5: in 17,000, closing 32,000. M6: out 9,000, closing 23,000.

 Check: 9 + 12 - 10 + 15 - 11 + 17 - 9 = 23.

 The lowest closing balance identifies the month when cash is the binding constraint.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: land is often the constraint; per-acre margins dominate.

 Semi-arid: water and cash bind; per-shilling and per-cubic-metre margins matter.

 Lake basin: peak labour binds twice a year.

 Peri-urban: land rent makes land the constraint, and off-farm work competes for labour.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 19, 'Worksheet',
 'Identify your constraint, compute margin per unit of it for three enterprises, drop the infeasible options, and write your revised mix.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 20, 'Mastery checklist',
 'I know which resource binds first. I compare on that resource, not on habit. I check feasibility before ranking. I know what relaxing the constraint would be worth.');

-- ------------------------------------------------------------
-- Decision lesson 6 — Risk, Probability and Expected Value
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 1, 'Putting rough numbers on the future',
 'Probability does not require precision. Three buckets, unlikely, even chance and likely, are enough to compare options.

 The alternative, deciding as if one outcome is certain, is not neutral: it systematically ignores the bad case.

 Rough probabilities used consistently beat confident guesses used once (Hardaker et al., 2015).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 2, 'Expected value',
 'Expected value is each outcome multiplied by its probability, summed.

 It answers what would happen on average if the same decision were made many times.

 It is a starting point, not a verdict, because farms do not get to average across a bad year.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 3, 'The downside matters',
 'Two options with the same expected value are not equivalent if one has a catastrophic case.

 Useful additional numbers: the worst case, the probability of a loss, and whether the loss would threaten the business.

 A farm with a reserve can accept a variance that a farm without one cannot.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 4, 'Worked example: two options with different risk',
 'Option A: 70 percent chance of 120,000 profit, 30 percent chance of 40,000. Expected value is 84,000 plus 12,000, which is 96,000.

 Option B: 50 percent chance of 150,000, 50 percent chance of 30,000. Expected value is 75,000 plus 15,000, which is 90,000.

 A has the higher expected value and the better worst case. B offers a higher upside but a worse downside.

 A wins on both measures here, which is unusual. When expected value and downside disagree, the choice depends on how much a bad year would hurt.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 5, 'What commonly goes wrong',
 'Assigning probabilities that sum to more than certainty because each outcome feels plausible. Using a single point estimate.

 Ignoring the probability of a loss so large it ends the business. And updating probabilities on one year of experience.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 6, 'What the evidence says',
 'Decision analysis under risk uses expected value as a first filter and then explicitly considers the dispersion of outcomes and the decision maker risk attitude.

 Farm surveys show risk aversion is common and rational among smallholders, precisely because a single bad year can force asset sales.

 That is why the practical advice is to present a range and a worst case, not a single expected figure (Hardaker et al., 2015).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 7, 'Exercises',
 '1. Take a decision with two realistic outcomes.

 2. Assign rough probabilities that sum to 100 percent.

 3. Compute the expected value.

 4. Write the worst case and whether you could absorb it.

 5. Decide.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 8, 'Case study: the option that was safer and better',
 'A farmer compared keeping his maize marketing simple with a storage strategy.

 Simple sale: certain 121,500. Storage: 60 percent chance of 135,000 after costs, 40 percent chance of 108,000 if prices fell and losses occurred.

 Expected values were 121,500 and 124,200, close. The worst case for storage was 108,000 and required financing to wait.

 With a loan repayment due in the same month, he sold. The arithmetic supported either choice; the risk did not.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 9, 'Indicative figures',
 'Rough probability buckets: unlikely under 25 percent, even chance 40 to 60, likely over 75.

 Expected value is most useful when the range of outcomes is moderate.

 When the worst case threatens the business, weight it far more heavily than its probability suggests.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 10, 'Going deeper: the certainty equivalent',
 'A risk-averse decision maker prefers a certain amount to a risky prospect with the same expected value.

 The difference between the expected value and the amount they would accept with certainty is the risk premium they are willing to pay.

 You do not need the formal calculation. Simply asking what certain amount would make you indifferent reveals it.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 11, 'Glossary',
 'Probability: the likelihood of an outcome.

 Expected value: outcomes weighted by probability.

 Downside: the worst plausible outcome.

 Risk aversion: preferring a certain outcome to a risky one of equal expected value.

 Certainty equivalent: the certain amount equivalent to a risky prospect.

 Risk premium: the value placed on avoiding uncertainty.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 12, 'Self-assessment',
 '1. Compute the expected value of Option A. 2. Why is the worst case important? 3. What is a risk premium? 4. What probabilities should sum to? 5. What decision will you quantify?

 Key: 1. 96,000. 2. It can end the business. 3. The value placed on certainty. 4. 100 percent. 5. Any current decision.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Define expected value. 2. What is risk aversion? 3. Why do point estimates mislead? 4. What is the downside? 5. True or false: the highest expected value is always the right choice.

 Key: 1. Probability-weighted outcomes. 2. Preferring certainty. 3. They hide the range. 4. The worst plausible outcome. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. A: 70 percent of 120,000, 30 percent of 40,000. Compute expected value. (3)

 2. B: 50 percent of 150,000, 50 percent of 30,000. Compute and compare. (4)

 3. Which would a farmer with a loan repayment due prefer? (3)

 Key: 1. 96,000. 2. 90,000, so A is higher and safer. 3. A, because its worst case is better.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 15, 'Case study: the probabilities that summed to 140 percent',
 'A farmer estimated the chance of a good season at 80 percent, a normal season at 40 and a poor season at 20.

 The numbers were not a probability distribution but a set of hopes. Decisions built on them were over-optimistic.

 Forcing the three to total 100 percent changed the plan.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 16, 'Case study: the reserve that changed the choice',
 'Two farmers faced the same storage decision. One had three months of fixed costs in reserve; the other had none.

 The first could take the storage option with its better expected value and acceptable worst case. The second sold at harvest.

 Same arithmetic, different capacity to absorb risk, different correct decision.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: in 13,000, closing 23,000. M2: out 9,000, closing 14,000. M3: in 16,000, closing 30,000. M4: out 12,000, closing 18,000. M5: in 14,000, closing 32,000. M6: out 8,000, closing 24,000.

 Check: 10 + 13 - 9 + 16 - 12 + 14 - 8 = 24.

 Probability assessment is about the M1 and M3 inflows, which is where the season either arrives or does not.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: yield variability moderate, price variability larger.

 Semi-arid: yield variability dominates; weight the downside heavily.

 Lake basin: two seasons reduce the cost of one bad outcome.

 Coastal: price and perishability create large downside cases.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 19, 'Worksheet',
 'For one decision, list two to three outcomes with rough probabilities, compute expected value, and write the worst case and whether you could survive it.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 20, 'Mastery checklist',
 'I use rough probabilities consistently. I compute expected value. I always write the worst case. I account for my capacity to absorb risk.');

-- ------------------------------------------------------------
-- Decision lesson 7 — Sensitivity and Scenario Planning
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 1, 'Which assumption carries the answer',
 'Every plan rests on a few assumptions. Sensitivity analysis changes one at a time to see which matters most.

 The result is a ranking of assumptions, and therefore of the figures you should watch during the season.

 It is the cheapest form of risk analysis available (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 2, 'One at a time, then together',
 'Change price by 20 percent, then yield, then the largest cost. Note the effect on net margin each time.

 Then build three scenarios where several change together: pessimistic, expected and optimistic.

 Single-variable tests show importance. Scenarios show plausibility.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 3, 'Find the threshold',
 'For each key assumption, solve for the value at which profit becomes zero.

 That is the price below which you would not plant, or the yield below which the season loses money.

 A threshold is easier to act on than a probability.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 4, 'Worked example: three sensitivities',
 'Base case: revenue 121,500, variable 30,400, fixed 12,900, net 78,200.

 Price down 20 percent: revenue 97,200, net 53,900. Yield down 20 percent gives the same, because both multiply revenue.

 Variable cost up a third: variable 40,432, net 68,168.

 Price and yield dominate. That is where the monitoring and the marketing effort should go.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 5, 'What commonly goes wrong',
 'Changing several assumptions at once and attributing the result to one. Testing only the optimistic case.

 Testing irrelevant variables because they are easy to compute. And never checking the plan against actual results, which is the only way to learn which assumptions were wrong.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 6, 'What the evidence says',
 'Sensitivity and scenario analysis are standard components of farm planning because point estimates of price and yield are highly unreliable.

 Programmes that use scenarios report better contingency planning than those that use a single forecast.

 Threshold values, such as break-even price, are easier for farmers to use in season than probabilities (Kay et al., 2019; Hardaker et al., 2015).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 7, 'Exercises',
 '1. Take your last season budget.

 2. Change price by 20 percent and record the effect.

 3. Change yield by 20 percent.

 4. Change your largest cost by a third.

 5. Write the threshold for each.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 8, 'Case study: the assumption nobody tested',
 'A farmer budgeted for a yield of 3,000 kg because that was his best season. The plan was comfortable at every price.

 Actual yields over five seasons averaged 2,300, and the plan only worked in two of them.

 Testing the yield assumption first would have changed the plan, the loan size and the risk.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 9, 'Indicative figures',
 'Price swings within a year: 30 to 40 percent for staples.

 Yield swings between seasons: 30 to 50 percent in rain-fed systems.

 Cost swings for fertiliser: 20 to 40 percent between seasons.

 These are the ranges to test in any budget.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 10, 'Going deeper: the tornado ranking',
 'List each assumption with its plausible range, then compute the effect of each end of the range on profit.

 Sort the effects by size. The largest bars are the assumptions that govern the decision.

 This ranking is more useful than any single number, because it tells you what to monitor.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 11, 'Glossary',
 'Sensitivity analysis: changing one assumption at a time.

 Scenario: a combination of assumptions describing a possible future.

 Threshold: the value at which profit becomes zero.

 Tornado ranking: ordering assumptions by their effect.

 Contingency: a pre-planned response to a scenario.

 Base case: the expected set of assumptions.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 12, 'Self-assessment',
 '1. Why change one assumption at a time? 2. What did price and yield do in the example? 3. What is a threshold? 4. Why test the pessimistic case? 5. What assumption matters most in your plan?

 Key: 1. To isolate effects. 2. Both cut net margin by 24,300. 3. The value where profit is zero. 4. To know the downside. 5. Any from your own ranking.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 13, 'Quiz A: recall (5 marks)',
 '1. Define sensitivity analysis. 2. What is a scenario? 3. Why are thresholds useful? 4. Name two variables to test first. 5. True or false: testing many variables at once is better.

 Key: 1. One-at-a-time testing. 2. A combination of assumptions. 3. They are easy to act on. 4. Price and yield. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 14, 'Quiz B: application (10 marks)',
 '1. Net margin 78,200. Price falls 20 percent. Recompute. (4)

 2. Variable cost rises a third. Recompute. (3)

 3. Which matters more, and what follows? (3)

 Key: 1. 53,900. 2. 68,168. 3. Price, so marketing and timing deserve more management attention than cost trimming.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 15, 'Case study: the plan that failed at the first fence',
 'A farmer borrowed against a budget with a 15 percent margin cushion.

 A 25 percent price fall in the month of sale removed the cushion and the repayment became a strain.

 A sensitivity test before borrowing would have shown that the cushion was thinner than the normal price range.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 16, 'Case study: the scenario that changed a loan size',
 'A farmer built three scenarios and found that in the pessimistic case the loan cover fell to 0.9.

 He borrowed two thirds of the original amount and kept the rest as a reserve.

 The pessimistic scenario never happened that season, and the reserve funded a repair in the next one.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: in 11,000, closing 19,000. M2: out 9,000, closing 10,000. M3: in 14,000, closing 24,000. M4: out 10,000, closing 14,000. M5: in 15,000, closing 29,000. M6: out 7,000, closing 22,000.

 Check: 8 + 11 - 9 + 14 - 10 + 15 - 7 = 22.

 Scenario planning changes the inflows in M1 and M3, which is why it changes both the plan and the borrowing.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 18, 'Regional variation notes',
 'Highlands: test price more than yield.

 Semi-arid: test yield first, then price.

 Lake basin: test both across two seasons.

 Coastal: test quality and price together, since they move together.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 19, 'Worksheet',
 'Rank your three most important assumptions by effect on profit, and write the threshold for each.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 20, 'Mastery checklist',
 'I test assumptions one at a time. I build three scenarios. I know my break-even price and yield. I monitor the assumptions that matter most.');

-- ------------------------------------------------------------
-- Decision lesson 8 — Timing Decisions
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 1, 'Timing is a decision with a price',
 'Most farm operations have a window, and doing them outside it has a cost that can be estimated.

 Planting late costs yield. Selling late costs storage. Investing late costs a season of returns.

 Putting a number on delay turns an inconvenience into a decision (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 2, 'The cost of delay',
 'For planting, estimate the yield loss per week of delay and multiply by price.

 For selling, estimate storage loss and interest per month against the expected price gain.

 For investing, estimate the return forgone per month of waiting.

 Each produces a rate, and rates can be compared.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 3, 'Acting early versus waiting for certainty',
 'Waiting has value when it resolves real uncertainty, such as whether the rains have truly started.

 Waiting has a cost when the uncertainty will not be resolved in time to act.

 The decision is to wait only while the value of information exceeds the cost of delay.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 4, 'Worked example: a week of planting delay',
 'A district yield index falls about 8 percent per week after the window opens. On a 121,500 revenue that is about 9,720 per week, before any cost saving.

 Suppose waiting lets you hire labour 1,000 cheaper. The trade is 9,720 lost against 1,000 saved.

 Waiting is justified only if it prevents a much larger failure, such as planting into soil too dry for germination.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 5, 'What commonly goes wrong',
 'Letting timing be set by the availability of a contractor rather than by the window. Selling in a panic and calling it a price decision.

 Waiting for perfect information that arrives after the season. And treating each timing decision as unique when the same delay cost applies every year.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 6, 'What the evidence says',
 'Agronomic research consistently finds planting date among the strongest determinants of yield in rain-fed systems, with losses accelerating as the window closes.

 Marketing research finds that liquidity, not price expectation, drives harvest-time selling, which is a timing problem with a financing solution.

 Investment timing research finds that waiting has value only when it resolves uncertainty that materially changes the decision (KALRO, 2020; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 7, 'Exercises',
 '1. Estimate your cost of one week planting delay.

 2. Estimate your cost of holding grain one month.

 3. Estimate the monthly return forgone on a deferred investment.

 4. Compare with the benefit of waiting.

 5. Decide and record.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 8, 'Case study: the contractor calendar',
 'A farmer let the contractor schedule determine planting, which put him in week four of the window.

 His cost of delay was about 30,000; the contractor saved him about 2,000.

 Booking the contractor before the rains, with a deposit, moved planting to week one at a cost of 500.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 9, 'Indicative figures',
 'Yield loss from late planting: about 8 to 16 percent per week after the window opens.

 Storage cost: 2 to 5 percent loss per month plus interest on the grain value.

 Delay on an investment: the monthly return forgone, often 1 to 3 percent of the investment.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 10, 'Going deeper: the option value of waiting',
 'Waiting has value when it lets you avoid a clearly bad outcome, for example seeing whether a dry spell continues before spending on inputs.

 That value can be estimated as the loss avoided multiplied by the probability it would have occurred, compared with the cost of delay.

 Most farm timing decisions resolve on one side or the other once both numbers are written.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 11, 'Glossary',
 'Timing window: the period in which an operation is optimal.

 Cost of delay: the value lost per unit of time.

 Option value: the value of waiting for information.

 Liquidity: the ability to meet obligations as they fall due.

 Window closing: the point after which returns decline sharply.

 Deferral: postponing a decision or investment.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 12, 'Self-assessment',
 '1. How do you price a week of planting delay? 2. When is waiting justified? 3. Estimate the weekly cost in the example. 4. Why do farmers sell at harvest? 5. What timing decision will you price?

 Key: 1. Yield loss times price. 2. When it resolves uncertainty worth more than the delay. 3. About 9,720. 4. Liquidity needs, not price expectations. 5. Any real decision.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 13, 'Quiz A: recall (5 marks)',
 '1. Define the cost of delay. 2. What is option value? 3. Why does liquidity drive harvest sales? 4. What is a timing window? 5. True or false: waiting always improves information.

 Key: 1. Value lost per unit of time. 2. The value of waiting for information. 3. Farmers need cash before prices recover. 4. The optimal period for an operation. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 14, 'Quiz B: application (10 marks)',
 '1. Revenue 121,500, 8 percent weekly loss. Compute one week of delay. (3)

 2. Waiting saves 1,000. Is it justified? (3)

 3. When would waiting be justified? (4)

 Key: 1. About 9,720. 2. No, the loss exceeds the saving tenfold. 3. Only if it prevents a much larger loss, such as planting into dry soil.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 15, 'Case study: the harvest sold in a week',
 'A farmer sold his entire harvest in the week after harvest because a school fee was due.

 The price was 12 percent below the price three months later, and storage loss over that period would have been 3 percent.

 The liquidity problem had cost about 9 percent of the harvest value, which is the price of not having a reserve or a facility.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 16, 'Case study: the investment deferred by a year',
 'A farmer postponed a water tank for a year to keep cash for a family event.

 The tank would have reduced dry-season losses by an estimated 25,000 a year. The delay cost roughly that amount.

 The decision was legitimate; the cost was simply not named.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: in 14,000, closing 26,000. M2: out 11,000, closing 15,000. M3: in 18,000, closing 33,000. M4: out 13,000, closing 20,000. M5: in 16,000, closing 36,000. M6: out 10,000, closing 26,000.

 Check: 12 + 14 - 11 + 18 - 13 + 16 - 10 = 26.

 Timing decisions shift these inflows and outflows by weeks or months, and that shift is often worth more than the price negotiated.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 18, 'Regional variation notes',
 'Highlands: a narrow planting window makes delay especially costly.

 Semi-arid: waiting for reliable onset can be worth the delay; estimate both.

 Lake basin: two windows, so a missed one is less fatal.

 Coastal: heat and perishability shorten effective windows.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 19, 'Worksheet',
 'Price one delay you are currently accepting: the operation, the weekly or monthly cost, and the benefit you get from waiting. Decide.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 20, 'Mastery checklist',
 'I put a number on delay. I compare it with the benefit of waiting. I book critical services in advance. I distinguish liquidity timing from price timing.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 5), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 'hardaker2015', 'Coping with Risk in Agriculture: Applied Decision Analysis (3rd edition)', 'Hardaker J.B., Lien G., Anderson J.R., Huirne R.B.M.', 2015, 'CABI', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 6), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 'hardaker2015', 'Coping with Risk in Agriculture: Applied Decision Analysis (3rd edition)', 'Hardaker J.B., Lien G., Anderson J.R., Huirne R.B.M.', 2015, 'CABI', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 7), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 8), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
