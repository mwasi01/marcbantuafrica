-- ============================================================
-- SEED 023 — Course 3 (Decision-Making): lessons 1-4 (20 pages each)
-- ============================================================
--   1  Decisions Under Uncertainty
--   2  Framing a Decision: Options, Criteria, Constraints
--   3  Marginal Analysis for Managers
--   4  Partial Budgets: Is the Change Worth It?
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/023_lesson_pages_decisions_1_4.sql

-- ------------------------------------------------------------
-- Decision lesson 1 — Decisions Under Uncertainty
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 1, 'Every farm decision is a bet on the weather and the market',
 'No farmer knows the rainfall, the price or the pest pressure at the moment of deciding. Waiting for certainty means deciding too late.

 Good management is not the absence of uncertainty; it is a repeatable process for deciding well despite it.

 The test of a decision is the process, not the outcome of one season (Hardaker et al., 2015).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 2, 'Good decisions, bad outcomes',
 'A decision can be sound and still produce a poor result if the season turns against it. Another can be reckless and produce a good result by luck.

 Judging decisions only by outcomes teaches the wrong lessons, because luck is not repeatable.

 Judge the process: were the options real, the information current, the downside considered?'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 3, 'The five-step process',
 'Frame the decision as a choice, not a yes or no. List at least three options including doing nothing.

 Gather the two or three figures that matter, from records rather than memory.

 Decide, write down the reasoning, and set a review date.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 4, 'Worked example: plant early or wait',
 'Option A, plant at first onset: 2,700 kg if the rains continue, 1,500 kg if they fail early. Option B, wait two weeks: 2,400 kg if the rains continue, 2,200 kg if they fail early.

 Suppose a 60 percent chance the rains continue. Early gives 0.6 times 2,700 plus 0.4 times 1,500, which is 2,220 kg. Waiting gives 0.6 times 2,400 plus 0.4 times 2,200, which is 2,300 kg.

 Waiting wins on average and loses on upside. Which you choose depends on how much the upside matters to you.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 5, 'What commonly goes wrong',
 'Waiting for certainty and planting late by default. Deciding on a single expected outcome and ignoring the range.

 Treating last season as a forecast. And judging a decision by its result, which encourages repeating a lucky gamble.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 6, 'What the evidence says',
 'Decision research finds people systematically overweight recent and vivid events, which makes last season feel more predictive than it is.

 Structured processes, using base rates and explicit probabilities, improve decisions even when the probabilities are rough.

 Farm risk literature therefore emphasises process, ranges and review rather than point forecasts (Hardaker et al., 2015).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 7, 'Exercises',
 '1. Write a decision you face this season.

 2. List three options including doing nothing.

 3. Write the best and worst outcome for each.

 4. Estimate rough probabilities.

 5. Note which option you chose and why.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 8, 'Case study: the right decision, the bad season',
 'A farmer planted on time with a well-adapted variety, adequate fertiliser and a clean field. The rains failed at flowering and the harvest was poor.

 A neighbour who planted late and skipped fertiliser had a similar harvest and concluded that inputs do not pay.

 The first decision was sound and the season was bad; the second decision was poor and the season hid it.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 9, 'Indicative figures',
 'Rainfall variability: yield swings of 30 to 50 percent between seasons are normal in rain-fed systems.

 Price variability: staple prices commonly range 30 to 40 percent within a year.

 Therefore any single-number forecast carries a large error band.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 10, 'Going deeper: expected value and its limits',
 'Expected value weights each outcome by its probability. It is a useful starting point and a poor sole criterion.

 It ignores how much a loss hurts. A 40 percent chance of losing the season is different for a farmer with a reserve than for one without.

 That is why the next lessons pair expected value with sensitivity and with the downside.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 11, 'Glossary',
 'Uncertainty: not knowing which outcome will occur.

 Probability: a rough likelihood of an outcome.

 Expected value: outcomes weighted by their probabilities.

 Base rate: the typical frequency of an event over many cases.

 Process: the steps used to reach a decision.

 Outcome: what actually happened.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 12, 'Self-assessment',
 '1. Why judge the process rather than the outcome? 2. What are the five steps? 3. Compute the expected value of the early planting option. 4. Why does expected value alone mislead? 5. What decision will you frame?

 Key: 1. Because luck is not repeatable. 2. Frame, options, information, decide, review. 3. 2,220 kg. 4. It ignores how much a loss hurts. 5. Any real decision.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Define uncertainty. 2. What is a base rate? 3. Why is last season a poor forecast? 4. What is expected value? 5. True or false: a good outcome proves a good decision.

 Key: 1. Not knowing the outcome. 2. Typical frequency over many cases. 3. It is one observation, often an outlier. 4. Outcomes weighted by probability. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. Option A gives 2,700 or 1,500 at 60/40. Compute expected yield. (3)

 2. Option B gives 2,400 or 2,200 at 60/40. Compute and compare. (3)

 3. Which would you choose with no reserve, and why? (4)

 Key: 1. 2,220 kg. 2. 2,300 kg, so B is higher on average. 3. B, because its worst case is far better, which matters when a bad season cannot be absorbed.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 15, 'Case study: the gamble that worked',
 'A farmer planted an unproven crop on most of the farm because a neighbour had done well the previous season.

 The season suited the crop and he made a large profit, then planted more of it the next year and lost heavily.

 The first decision was a gamble that happened to pay. The second was the same gamble with more money.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 16, 'Case study: the decision log that improved a farm',
 'A farmer began writing each major decision with its options, figures and expected outcome.

 Two years later the log showed that he consistently overestimated the yield of new crops by about 20 percent.

 He began applying a discount to his own estimates, and his plans became accurate.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 6,000, closing 2,000. M2: in 12,000, closing 14,000. M3: out 7,000, closing 7,000. M4: in 15,000, closing 22,000. M5: out 5,000, closing 17,000. M6: in 9,000, closing 26,000.

 Check: 8 - 6 + 12 - 7 + 15 - 5 + 9 = 26.

 Every decision in this course eventually appears in a table like this one, which is why the figures matter more than the reasoning alone.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands: rainfall onset and disease pressure are the dominant uncertainties.

 Semi-arid: rainfall dominates; probabilities should reflect local history.

 Lake basin: two seasons per year reduce the cost of a single bad decision.

 Coastal: price and pest pressure vary most.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 19, 'Worksheet',
 'Frame one decision using the five steps. Write the expected value of at least two options and note which one you chose and why.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 20, 'Mastery checklist',
 'I frame decisions as choices, not yes/no. I consider at least three options. I estimate ranges, not single numbers. I judge my process, not just the outcome.');

-- ------------------------------------------------------------
-- Decision lesson 2 — Framing a Decision
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 1, 'The frame decides the quality of everything after it',
 'A badly framed question cannot be rescued by good analysis. Should I expand maize? invites a yes or no, when the real question is what should occupy two spare acres.

 Framing is the cheapest and highest-leverage step in any decision.

 It takes ten minutes and often changes the answer more than new data would (Kahneman, 2011).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 2, 'Options: at least three, including nothing',
 'List the real alternatives, not just the two that come to mind. Include doing nothing, which is always an option with a real cost.

 Include the option that uses the same resources differently: lease the land, plant a different crop, keep the cash.

 A decision with only two options is usually a decision that has not been thought about.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 3, 'Criteria and constraints',
 'Criteria are what you are trying to achieve: margin per acre, cash before harvest, labour fit, risk.

 Constraints are the limits: available cash, labour at peak, water, storage.

 Write both before comparing options, or the comparison will be driven by whichever factor was mentioned first.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 4, 'Worked example: reframing a question',
 'Original question: should I expand maize? Reframed: what should occupy the two spare acres?

 Options: maize, beans, fodder for the dairy cow, lease to a neighbour, leave fallow.

 Criteria: net margin per acre, cash needed before harvest, labour at peak, downside risk.

 On margin, fodder plus the milk it produces wins. On cash, beans need least. On risk, the lease is safest. Maize finishes third, which the original question could not have shown.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 5, 'What commonly goes wrong',
 'Framing as a yes or no. Excluding the do-nothing option. Choosing criteria after the preferred option is known, which rigs the comparison.

 And forgetting the constraint that actually binds, such as labour in the three weeks after planting.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 6, 'What the evidence says',
 'Behavioural research on decision-making shows that the way a problem is stated shifts choices substantially, often more than the underlying facts.

 Checklists and structured framing reduce that bias by making options and criteria explicit before evaluation.

 In farm management, the practical version of this is writing the decision statement and the option list before collecting figures (Kahneman, 2011; Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 7, 'Exercises',
 '1. Write a decision you face as a question.

 2. Rewrite it as a choice between uses of resources.

 3. List five options including doing nothing.

 4. Write your criteria and constraints.

 5. Compare and decide.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 8, 'Case study: the yes-or-no question',
 'A farmer asked whether to buy a second dairy cow. The answer depended on feed, which was limited.

 Reframed as how best to use the next 80,000 shillings, the options were a second cow, a feed chopper, a water tank or feed purchase for the existing herd.

 The chopper won, because it reduced feed cost per litre for both cows. The original question could never have found that.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 9, 'Indicative figures',
 'Time to frame a decision properly: 10 to 20 minutes.

 Typical number of real options once listed: 4 to 6.

 Decisions where the best option was not in the original two: commonly half.

 These numbers are the case for the ten minutes.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 10, 'Going deeper: the decision statement template',
 'Write: we must decide X, by date Y, choosing between options A, B, C, judged by criteria 1, 2, 3, subject to constraints 1, 2.

 That sentence is the whole frame. If it cannot be written, the decision is not yet ready to be made.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 11, 'Glossary',
 'Frame: how a decision is stated.

 Option: one of the alternatives available.

 Criterion: a measure used to compare options.

 Constraint: a limit that rules options out.

 Do-nothing option: the choice of changing nothing.

 Decision statement: a one-sentence description of the choice.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 12, 'Self-assessment',
 '1. Why is framing important? 2. How many options should you list? 3. What is a constraint? 4. Why include doing nothing? 5. What is your decision statement?

 Key: 1. It decides what can be found. 2. At least three, ideally five. 3. A limit on what is possible. 4. It has a real cost and may be best. 5. Any written statement with options and criteria.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. Define framing. 2. What is a criterion? 3. Why are two options usually too few? 4. What is the do-nothing option? 5. True or false: criteria should be chosen after seeing the options.

 Key: 1. How a decision is stated. 2. A measure for comparison. 3. Real alternatives are usually more. 4. Changing nothing. 5. False, before, or the comparison is rigged.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. Reframe should I expand maize? into a choice between uses of two acres. (5)

 2. Name three criteria and one constraint for that choice. (5)

 Key: 1. What should occupy two spare acres, with options such as maize, beans, fodder, lease, fallow. 2. Criteria: margin per acre, cash before harvest, risk; constraint: labour at planting.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 15, 'Case study: the criteria that decided in advance',
 'A farmer wanted to buy a motorbike for transport. He wrote the criteria as cost per trip, time saved and resale value.

 Against hiring, the motorbike lost on cost per trip and won on time. The time saving was worth less than the cost difference.

 The criteria, written first, made the answer honest.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 16, 'Case study: the group that listed options',
 'A farmer group planning a store wrote five options instead of two: improve an existing room, buy hermetic liners, rent space, build a metal silo, or sell at harvest.

 Cost per tonne stored ranked liners first, which no member had proposed originally.

 The option list, not the analysis, produced the answer.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: in 10,000, closing 19,000. M2: out 8,000, closing 11,000. M3: in 13,000, closing 24,000. M4: out 9,000, closing 15,000. M5: in 11,000, closing 26,000. M6: out 6,000, closing 20,000.

 Check: 9 + 10 - 8 + 13 - 9 + 11 - 6 = 20.

 A frame that includes the cash timing constraint will produce options that fit this table; one that ignores it will not.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands: land is the common constraint, so options compete for area.

 Semi-arid: cash and risk dominate the criteria.

 Lake basin: labour peaks twice, so timing constraints matter more.

 Peri-urban: off-farm income and land rent enter the option list.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 19, 'Worksheet',
 'Write a full decision statement: the decision, the date, five options, three criteria, two constraints. Compare two options on paper.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 20, 'Mastery checklist',
 'I state decisions as choices. I list at least three real options including doing nothing. I write criteria and constraints before comparing. I record the frame with the decision.');

-- ------------------------------------------------------------
-- Decision lesson 3 — Marginal Analysis for Managers
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 1, 'The next unit, not the average',
 'Marginal analysis asks what one more unit of something adds and what it costs. It is the right tool for adjusting a system already running.

 Average figures describe the past; marginal figures describe the next decision.

 Most farm decisions are marginal: one more bag, one more cow, one more acre, one more labour day (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 2, 'Incremental costs and revenues',
 'Only the costs that change with the decision belong in the comparison. Fixed costs that occur anyway are irrelevant here.

 Sunk costs, money already spent, are always irrelevant, however painful that feels.

 The question is always: if I do this, what changes?'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 3, 'Diminishing returns',
 'Each additional unit generally adds less than the previous one, because the easiest gains come first.

 The optimum is where the added value of the next unit equals its added cost. Beyond that, more input reduces profit even though it raises yield.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 4, 'Worked example: concentrate for dairy',
 'Each kilogram of dairy concentrate costs 55 and is fed to raise milk. The first kilogram adds 1.5 litres, worth 75, so a gain of 20. The second adds 1.2 litres, worth 60, a gain of 5. The third adds 0.9 litres, worth 45, a loss of 10.

 The optimum is two kilograms: the third costs more than it returns.

 Note that the cow still gains 3.6 litres in total. The question is not whether more milk is produced, but whether the extra milk pays for the extra feed.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 5, 'What commonly goes wrong',
 'Using average yield to justify an additional input. Continuing an activity because money was already spent.

 Applying a recommendation without testing it locally. And stopping at the first unit, which is often the most profitable one.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 6, 'What the evidence says',
 'Marginal analysis is the standard tool for input optimisation in farm management, because recommendations that maximise yield rarely maximise profit.

 Long-term trials show response curves flattening at different points by soil and rainfall, which is why local testing matters.

 The practical implication is that the profit-maximising input level is usually below the yield-maximising level (Kay et al., 2019; CIAT, 2017).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 7, 'Exercises',
 '1. Pick one input you can vary.

 2. Estimate the added output from one more unit.

 3. Price the added output and the added input.

 4. Identify where the added value falls below the added cost.

 5. Plan a strip test to check.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 8, 'Case study: the third kilogram',
 'A dairy farmer fed four kilograms of concentrate because the salesman recommended it.

 Recording feed and milk for six weeks showed the third kilogram returned 45 against a cost of 55, and the fourth returned 30.

 He reduced to two kilograms, saved about 1,650 a month, and milk fell only 0.9 litres a day, worth about 1,350. The saving exceeded the loss.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 9, 'Indicative figures',
 'Concentrate: 45 to 70 per kilogram.

 Milk response to the first kilograms: 1 to 1.5 litres per kilogram of concentrate, falling thereafter.

 Rule of thumb: stop when added litres multiplied by price falls below the feed cost.

 Always confirm on your own cows.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 10, 'Going deeper: average versus marginal, a worked contrast',
 'A cow producing 12 litres on no concentrate has an average cost per litre that includes all her fixed costs.

 Adding concentrate raises total milk and raises total cost. The average cost per litre may fall, rise or stay flat, while the marginal return on the last kilogram falls steadily.

 Decisions belong at the margin. Averages tell you where you have been, not where to go next.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 11, 'Glossary',
 'Marginal: the change from one more unit.

 Incremental cost: the cost added by a decision.

 Sunk cost: money already spent and unrecoverable.

 Diminishing returns: each additional unit adds less.

 Optimum: the level where added value equals added cost.

 Response curve: the relationship between input and output.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 12, 'Self-assessment',
 '1. Why ignore fixed costs here? 2. What is a sunk cost? 3. Compute the gain from the second kilogram in the example. 4. Where is the optimum? 5. What input will you test?

 Key: 1. They do not change with the decision. 2. Money already spent. 3. 60 less 55 is 5. 4. Two kilograms. 5. Any input you can vary.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define marginal cost. 2. What does diminishing returns mean? 3. Why are sunk costs irrelevant? 4. What is the optimum rule? 5. True or false: maximising yield maximises profit.

 Key: 1. The cost of one more unit. 2. Each added unit adds less. 3. They cannot be recovered by the decision. 4. Added value equals added cost. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. Feed costs 55 per kg. Third kg adds 0.9 litres at 50. Should you feed it? (4)

 2. The second adds 1.2 litres. Should you feed it? (3)

 3. Why does the answer change between them? (3)

 Key: 1. No, 45 against 55. 2. Yes, 60 against 55. 3. Because the response falls with each additional kilogram.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 15, 'Case study: the acre that should not have been planted',
 'A farmer expanded from three to five acres of maize using the same labour and equipment.

 The third acre returned a healthy margin. The fourth and fifth needed hired labour at peak and a second spraying round, and their marginal return was negative.

 The farm average looked acceptable, which is exactly how the loss stayed hidden.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 16, 'Case study: the labour day that paid',
 'A vegetable farmer compared hiring one more worker at peak to losing part of the crop.

 The extra worker cost 400 a day and prevented about 120 kilograms of loss per week, worth 3,600.

 The marginal return was obvious once the question was posed as one more worker rather than as labour is expensive.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: in 14,000, closing 24,000. M2: out 12,000, closing 12,000. M3: in 16,000, closing 28,000. M4: out 13,000, closing 15,000. M5: in 18,000, closing 33,000. M6: out 11,000, closing 22,000.

 Check: 10 + 14 - 12 + 16 - 13 + 18 - 11 = 22.

 Marginal decisions show up here as small changes in one month, which is why they are easy to miss and easy to repeat.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: concentrate and fertiliser responses are the common marginal questions.

 Semi-arid: response depends on moisture, so marginal returns fall faster in dry years.

 Lake basin: labour marginal returns peak twice a year.

 Coastal: input response is limited by heat and pests, so test before scaling.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 19, 'Worksheet',
 'Choose one input. Record the response to one additional unit this season. Compute the marginal gain and compare with the marginal cost.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 20, 'Mastery checklist',
 'I decide at the margin, not on averages. I ignore sunk costs. I know where my response curve flattens. I test rather than assume.');

-- ------------------------------------------------------------
-- Decision lesson 4 — Partial Budgets
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 1, 'For changes, not for whole enterprises',
 'A partial budget evaluates one change against the current situation. It answers: if I switch this, what happens to profit?

 It is faster than a full enterprise budget and more precise than intuition, because it captures only what changes.

 It is the right tool for most in-season adjustments (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 2, 'The four boxes',
 'Added costs: what the change costs that you do not pay now.

 Reduced revenue: what you give up by changing.

 Reduced costs: what you stop paying.

 Added revenue: what the change brings in.

 Net effect equals added revenue plus reduced costs, minus added costs minus reduced revenue.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 3, 'When a partial budget is enough',
 'Use it for a single change inside an existing enterprise: a different spray, a new variety, hiring versus weeding by hand, selling now or storing.

 Use a full enterprise budget when the whole activity is new, or when several things change at once.

 Mixing the two produces confusing comparisons.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 4, 'Worked example: herbicide instead of hand weeding',
 'Change: spray two acres instead of hand weeding.

 Reduced costs: 24 labour days at 400, which is 9,600. Added costs: herbicide 2,400 plus application labour 1,200, which is 3,600.

 Net effect is 9,600 minus 3,600, or 6,000, before any yield effect.

 But if spraying is less effective and yield falls 5 percent, that is 135 kg on 2,700 kg, worth 6,075. The net becomes about -75, so the change depends entirely on how well the herbicide works.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 5, 'What commonly goes wrong',
 'Forgetting the reduced revenue box, which is where most bad changes hide. Comparing the change against a perfect version of the current system.

 Ignoring second-round effects such as labour freed up having nowhere to go. And treating one season as sufficient to judge a change that has multi-season effects.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 6, 'What the evidence says',
 'Partial budgeting is the standard method for evaluating incremental changes in farm management, precisely because it isolates the decision.

 Its weakness is that it captures only the effects you think to include, so the quality of the answer depends on the completeness of the four boxes.

 Multi-season effects, such as soil organic matter or resistance, are outside its scope and need separate judgement (Kay et al., 2019; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 7, 'Exercises',
 '1. Choose one change you are considering.

 2. Fill the four boxes.

 3. Compute the net effect.

 4. Add the most likely yield or quality effect.

 5. Decide and write the reason.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 8, 'Case study: the variety switch',
 'A farmer considered switching to a higher-yielding variety costing 300 more per acre in seed.

 Added revenue at 8 percent more yield on 2,700 kg is 216 kg, worth 9,720. Added cost is 300.

 The partial budget shows a clear gain, before considering that the new variety matures later and might miss the rains.

 Adding that risk changed the decision in a dry area.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 9, 'Indicative figures',
 'Herbicide programme: 1,800 to 2,500 per acre including labour.

 Hand weeding: 8 to 12 labour days per acre.

 Partial budget preparation time: 15 to 30 minutes.

 Net effect below about 10 percent of revenue: treat as marginal and check assumptions.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 10, 'Going deeper: the partial budget for a sale decision',
 'Change: store 2,000 kg for four months instead of selling now.

 Reduced revenue: none if the grain is only delayed. Added costs: storage and loss. Added revenue: the expected price difference.

 The four boxes then reduce to a single comparison, which is exactly the storage arithmetic from the maize course.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 11, 'Glossary',
 'Partial budget: an analysis of one change against the current system.

 Added cost: a cost the change introduces.

 Reduced revenue: income given up by the change.

 Net effect: the sum of the four boxes.

 Incremental: applying only to the change.

 Second-round effect: a consequence that follows from the change.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 12, 'Self-assessment',
 '1. When is a partial budget appropriate? 2. Name the four boxes. 3. Compute the net effect in the herbicide example before yield. 4. Why does reduced revenue matter? 5. What change will you evaluate?

 Key: 1. For a single change in an existing enterprise. 2. Added costs, reduced revenue, reduced costs, added revenue. 3. 6,000. 4. It is where most bad changes hide. 5. Any real change.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. Define a partial budget. 2. What is a second-round effect? 3. Why not use it for a new enterprise? 4. What does net effect equal? 5. True or false: a positive partial budget always means proceed.

 Key: 1. Analysis of one change. 2. A consequence following from the change. 3. It only captures changes. 4. Added revenue plus reduced costs minus added costs minus reduced revenue. 5. False, check assumptions and risk.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Fill the boxes for switching weeding methods: labour saved 9,600, herbicide and application 3,600. (4)

 2. Yield falls 5 percent, worth 6,075. Recompute the net. (3)

 3. What does that tell you about the decision? (3)

 Key: 1. Net 6,000. 2. About -75. 3. The change is only worthwhile if the yield effect is smaller than assumed.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 15, 'Case study: the change with a hidden loss',
 'A farmer switched from selling milk to a cooperative to selling to a local trader at a higher price.

 The partial budget captured the price gain and the transport saving but not the fact that the trader paid two weeks late.

 Financing that delay cost more than the price gain, which the fourth box would have shown if it had been included.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 16, 'Case study: the budget that prevented a mistake',
 'A farmer wanted to add a second maize crop on residual moisture. The partial budget showed added seed, fertiliser and labour against a modest expected yield.

 Net effect was slightly positive on average but negative in dry years, and the cash came exactly when the household needed it.

 He planted half an acre instead of two, which was the risk-adjusted version of the same decision.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: in 12,000, closing 23,000. M2: out 9,000, closing 14,000. M3: in 14,000, closing 28,000. M4: out 10,000, closing 18,000. M5: in 13,000, closing 31,000. M6: out 8,000, closing 23,000.

 Check: 11 + 12 - 9 + 14 - 10 + 13 - 8 = 23.

 A partial budget tells you whether the change improves profit; this table tells you whether it improves or damages cash timing. Both matter.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: changes often involve labour substitution; include peak-labour effects.

 Semi-arid: include the probability of a dry year in any expected yield.

 Lake basin: two seasons allow testing a change before scaling.

 Coastal: quality and perishability effects belong in the reduced revenue box.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 19, 'Worksheet',
 'Write a partial budget for one change: the four boxes with amounts, the net effect, and the single assumption the answer depends on most.'),
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 20, 'Mastery checklist',
 'I fill all four boxes, including reduced revenue. I add the main risk effect. I do not use a partial budget for a whole new enterprise. I record the decision and review it.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 'hardaker2015', 'Coping with Risk in Agriculture: Applied Decision Analysis (3rd edition)', 'Hardaker J.B., Lien G., Anderson J.R., Huirne R.B.M.', 2015, 'CABI', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 'kahneman2011', 'Thinking, Fast and Slow', 'Kahneman D.', 2011, 'Farrar, Straus and Giroux', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 1), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 'kahneman2011', 'Thinking, Fast and Slow', 'Kahneman D.', 2011, 'Farrar, Straus and Giroux', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 2), 'hardaker2015', 'Coping with Risk in Agriculture: Applied Decision Analysis (3rd edition)', 'Hardaker J.B., Lien G., Anderson J.R., Huirne R.B.M.', 2015, 'CABI', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 'ciat2017', 'Soil fertility and fertiliser response in East African smallholder systems', 'International Center for Tropical Agriculture (CIAT)', 2017, 'CIAT', 'https://alliancebioversityciat.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 3), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 3 AND order_num = 4), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
