-- ============================================================
-- SEED 011 — Course 2: Financial Literacy for Farmers (lessons 1-4)
-- ============================================================
-- Same 20-page arc as Course 1 so learners know where to find things:
--   1-7   concept, mechanics, application, exercises
--   8-10  case studies, reference figures, deeper dive
--   11    glossary
--   12    self-assessment
--   13-14 scored quizzes with keys
--   15-16 case studies: failure and success
--   17    worked six-month cash flow
--   18    regional variation
--   19    worksheet
--   20    mastery checklist
--
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/011_lesson_pages_course2_a.sql

-- ------------------------------------------------------------
-- Lesson 1 (course 2) — Reading Your Profit & Loss
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 1, 'What a profit and loss statement is',
 'A profit and loss statement answers one question for a stated period: did the business earn more than it spent?

 It lists revenue at the top, then costs in groups, then arrives at profit. A season, a month or a year are all valid periods, as long as the revenue and the costs belong to the same period.

 For a farm, the discipline that matters is completeness. A P&L that omits family labour, depreciation or home consumption of produce is not a conservative estimate. It is a different business being described (IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 2, 'Revenue: sales, not harvest',
 'Revenue is what you sold, not what you grew. Harvest adds inventory, which becomes revenue only when sold. This distinction prevents the most common farm illusion: a good harvest recorded as a good year while the grain sits unsold and unvalued.

 If you sell on credit, revenue arises when the sale is agreed, with the amount owed shown as a receivable.

 Home consumption of your own produce is a real transaction: the household received value. Best practice is to record it as revenue with an offsetting household cost, so the enterprise looks neither better nor worse than it is (IAS 41; IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 3, 'Costs in three groups',
 'Group one, variable or direct costs: seed, fertiliser, feed, casual labour, sprays. These scale with output.

 Group two, fixed operating costs: rent, permanent labour, insurance, licences, repairs.

 Group three, non-cash and financing costs: depreciation, interest, and losses from shrinkage.

 Grouping matters because gross margin uses only group one, while profit uses all three. Many arguments about whether a farm is profitable are really arguments about which group was counted (Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 4, 'Worked example: a one-season P&L',
 'Maize and dairy, one season. Revenue: maize 2,700 kg at 45 is 121,500, milk 8,000 litres at 50 is 400,000, total 521,500.

 Variable costs 214,000. Gross margin 307,500. Fixed operating costs 96,000. Depreciation 28,000. Interest 14,000. Total costs 352,000. Net profit 169,500.

 Now the check: if family labour worth 60,000 were included, profit would fall to 109,500. Both numbers are defensible, but only one is honest about the whole cost. State which you are reporting.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 5, 'What commonly goes wrong',
 'Counting a loan as income. The cash arrives, but it is a liability, not revenue.

 Omitting closing inventory. Grain or livestock still owned has value and its cost has already been incurred.

 Mixing household spending into farm costs, or ignoring home consumption entirely.

 Using cash dates rather than earning dates, so a season straddles two statements.

 Forgetting depreciation until equipment fails, then recording a large replacement cost as a single bad year (IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 6, 'What the evidence says',
 'Lenders assessing small farms weight repayment capacity, which comes from the profit and cash flow statements rather than from narrative plans.

 The IFRS for SMEs framework provides a simplified presentation for small entities precisely because full corporate statements are disproportionate, while IAS 41 addresses biological assets such as livestock and growing crops.

 The practical implication: a simple, complete P&L beats a sophisticated incomplete one, and consistency between periods matters more than precision in any single line (IAS 41; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 7, 'Exercises',
 '1. Write your last season revenue from sales only, excluding any loan received.

 2. List your variable costs and total them.

 3. Add depreciation for one major asset.

 4. Compute gross margin and net profit.

 5. State whether family labour is included, and why.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 8, 'Case study: the good harvest, bad year',
 'A farmer harvested 12 tonnes of maize, recorded the full value as revenue, and reported a strong profit.

 Six months later, 30 percent had been lost to weevils and the rest sold below the assumed price. The actual season was a loss.

 Nothing in the original statement was dishonest. It simply valued a harvest that had not yet become cash, at a price that did not hold (FAO, 2019).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 9, 'Indicative reference figures',
 'Typical smallholder P&L shape, mixed farm: variable costs 35 to 50 percent of revenue, fixed operating 15 to 25 percent, depreciation and interest 5 to 12 percent, net profit margin 20 to 35 percent.

 Maize alone: variable cost 25,000 to 35,000 per acre, revenue 90,000 to 160,000, net 50,000 to 110,000.

 Dairy alone: feed often 50 to 60 percent of milk revenue.

 These are teaching ranges to sanity-check your own statement, not benchmarks to hit.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 10, 'Going deeper: closing inventory and the cut-off',
 'Two rules protect the P&L. First, cut-off: revenue and costs belong to the period in which they were earned, not the period in which cash moved. Second, closing inventory: goods still held at period end are carried forward, and their cost is not charged twice.

 For livestock, biological growth complicates this. A simpler practical method is to value animals at a conservative market value and record changes as they occur, stating the method used.

 Any consistent method beats no method, provided it is written down and applied the same way next time (IAS 41).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 11, 'Glossary',
 'Revenue: value of sales in the period.

 Gross margin: revenue minus variable costs.

 Net profit: what remains after all costs including depreciation and interest.

 Closing inventory: goods held at period end, carried to the next period.

 Cut-off: assigning revenue and costs to the correct period.

 Receivable: money owed to you for a sale already made.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 12, 'Self-assessment',
 '1. Why is harvest not revenue? 2. Name the three cost groups. 3. What does a loan do to a P&L? 4. Given revenue 521,500 and total costs 352,000, what is net profit? 5. What is the cut-off rule?

 Key: 1. Value arises on sale, not production. 2. Variable, fixed operating, non-cash and financing. 3. It is a liability, not income. 4. 169,500. 5. Record items in the period earned or incurred, not when cash moves.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 13, 'Quiz A: recall (5 marks)',
 '1. Define net profit. 2. Which group includes depreciation? 3. What is home consumption from an accounting view? 4. Name one effect of omitting closing inventory. 5. True or false: revenue equals cash received.

 Key: 1. Profit after all costs. 2. Non-cash and financing. 3. Revenue with an offsetting household cost. 4. Costs appear without matching revenue. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 14, 'Quiz B: application (10 marks)',
 '1. Revenue 400,000, variable costs 180,000, fixed 90,000, depreciation 20,000, interest 10,000. Compute gross margin and net profit. (4)

 2. A 12,000 loan is received. Where does it appear? (2)

 3. A farmer values a 12-tonne harvest as revenue. Explain the two-year effect. (4)

 Key: 1. Gross margin 220,000, net profit 100,000. 2. As a liability on the balance sheet, not revenue. 3. Year one overstates profit; year two carries losses and lower revenue, so the pattern is distorted twice.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 15, 'Case study: the loan that looked like profit',
 'A farmer received a 200,000 input loan, recorded it as revenue, and reported the best season of her life. She bought a second-hand pickup.

 The following season the repayment and interest arrived against normal revenue, and the reported profit collapsed. The pickup was sold within a year.

 The loan had never been income. The statement simply had no line that said so.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 16, 'Case study: the simple statement that won a lease',
 'A horticulture farmer wanted to lease two additional acres. She produced three seasons of one-page statements: revenue, variable costs, gross margin, fixed costs, depreciation, profit.

 The consistency, not the precision, persuaded the lessor. Every line was traceable to her records.

 She was offered a three-year lease with annual rent paid in two instalments, matching her cash pattern.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 17, 'Worked six-month cash flow',
 'Opening 20,000. M1: in 35,000, out 28,000, closing 27,000. M2: in 30,000, out 26,000, closing 31,000. M3: in 28,000, out 30,000, closing 29,000. M4: in 40,000, out 31,000, closing 38,000. M5: in 55,000, out 34,000, closing 59,000. M6: in 38,000, out 30,000, closing 67,000.

 Check: 20 + 35 + 30 + 28 + 40 + 55 + 38 - 28 - 26 - 30 - 31 - 34 - 30 = 67.

 Profit for the period and closing cash differ, which is exactly the point of the next lesson.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 18, 'Regional variation notes',
 'Highlands: mixed enterprises make the statement longer; keep one column per enterprise.

 Semi-arid: single harvest means seasonal profit swings; state the period clearly.

 Lake basin: two seasons per year allow a half-year statement that is genuinely comparable.

 Coastal: high spoilage means closing inventory should be valued conservatively.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 19, 'Worksheet',
 'Prepare a one-page statement for your last season in this order: revenue, variable costs, gross margin, fixed operating costs, depreciation, interest, net profit. Add a note stating whether family labour is included and how inventory was valued.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 20, 'Mastery checklist',
 'I can produce a one-page P&L from records. I know why harvest is not revenue. I include depreciation and interest. I can state my inventory valuation method. I can explain my profit to someone else without notes.');

-- ------------------------------------------------------------
-- Lesson 2 (course 2) — Understanding Your Costs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 1, 'Why cost structure is the real story',
 'Two farms with the same revenue can have very different futures depending on how their costs behave. A farm with high fixed costs must produce volume to survive a bad price. A farm with high variable costs can scale down, but earns a thin margin on every unit.

 Reading your cost structure tells you which lever exists: volume, price or cost reduction. Without it, farmers reach for whichever lever is familiar rather than whichever is effective (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 2, 'Direct, indirect and allocated',
 'A direct cost can be traced to one enterprise without argument: feed to dairy, seed to maize. An indirect cost serves several enterprises: a store, a vehicle, a borehole.

 Indirect costs must be allocated, and the method should be defensible. Allocate by revenue share, by land area, or by usage, and state which you used.

 Inconsistent allocation creates phantom profitability, where an enterprise looks good because it carries too little of the shared cost, and another carries too much (Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 3, 'Semi-variable costs',
 'Some costs are fixed in steps: a second worker is hired when area exceeds a threshold; a vehicle costs the same until a certain distance, then rises.

 Treat the fixed part as fixed and the variable part as variable, or the cost per unit will mislead at low volumes.

 The practical test: if output doubled, would this line double, stay the same, or rise at a point? The answer places it in the right group.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 4, 'Worked example: allocating one vehicle',
 'A farm pays 180,000 per year to run a pickup used 60 percent for milk collection and 40 percent for crop inputs. Revenue shares are 70 percent milk, 30 percent crops.

 Allocation by usage charges 108,000 to dairy and 72,000 to crops. Allocation by revenue share would charge 126,000 and 54,000.

 Both are defensible; the choice changes which enterprise looks profitable by 18,000. State the method and keep it constant across periods (Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 5, 'What commonly goes wrong',
 'Costs are grouped by who paid rather than by what they are for. Family labour disappears. Interest is buried in a loan repayment figure. Repairs are recorded as capital.

 Allocation methods change between seasons without disclosure. And the largest invisible cost, shrinkage, is never on the page.

 Each error can be fixed with one column and one note stating the method used.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 6, 'What the evidence says',
 'Enterprise cost analysis in farm management textbooks rests on separating costs that vary with output from those that do not, because that separation is what makes comparison and marginal decisions possible.

 Studies of smallholder profitability frequently find that invisible costs, particularly family labour and post-harvest losses, change the ranking of enterprises when they are included.

 Cost structure, not cost level, determines which response to a price fall is available (Kay et al., 2019; FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 7, 'Exercises',
 '1. List every cost for one enterprise and mark each direct or indirect.

 2. Choose an allocation method for shared costs and write the reason.

 3. Compute cost per unit of output.

 4. Identify the line most sensitive to volume.

 5. State one cost you will measure next season that you do not measure now.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 8, 'Case study: two enterprises, one shed',
 'A farm kept dairy and poultry under one shed. The shed, electricity and water were paid from a single account and never allocated.

 Dairy appeared profitable and poultry marginal, so the farmer planned to expand poultry. Reallocating shared costs by floor area showed that poultry was using 60 percent of the shed.

 Correctly loaded, poultry was loss-making and dairy was carrying the farm. The expansion was cancelled.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 9, 'Indicative cost structure',
 'Maize: variable share of total cost 70 to 80 percent, fixed 20 to 30.

 Dairy: variable 55 to 65 percent, mainly feed, fixed 35 to 45.

 Poultry: variable 70 to 80 percent, mostly chicks and feed.

 Horticulture: variable 60 to 75 percent, with high transport and packaging.

 The higher the fixed share, the more vulnerable the enterprise is to a volume fall.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 10, 'Going deeper: cost per unit of the right unit',
 'Cost per acre is useful for land decisions. Cost per kilogram, per litre or per crate is useful for price decisions. Cost per labour day is useful for mechanisation decisions.

 Choose the unit that matches the decision, then keep it stable across seasons.

 A farm that compares seasons in different units cannot tell whether it improved or merely changed how it counts (Kay et al., 2019).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 11, 'Glossary',
 'Direct cost: traceable to one enterprise.

 Indirect cost: shared across enterprises and allocated.

 Semi-variable cost: fixed up to a threshold, then variable.

 Allocation: dividing shared costs between enterprises by a stated method.

 Cost structure: the mix of fixed and variable costs.

 Shrinkage: loss of product between harvest and sale.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 12, 'Self-assessment',
 '1. Why allocate indirect costs? 2. Name two allocation bases. 3. What makes a cost semi-variable? 4. Which enterprise type is most exposed to a volume fall? 5. Why match the unit to the decision?

 Key: 1. Otherwise enterprises carry the wrong share of cost. 2. Usage, revenue share, area. 3. It rises in steps as output crosses a threshold. 4. One with a high fixed cost share. 5. Because different decisions require different units.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 13, 'Quiz A: recall (5 marks)',
 '1. Define allocated cost. 2. Give an example of a semi-variable cost. 3. What is cost structure? 4. Name the most commonly omitted variable cost. 5. True or false: allocation method does not change enterprise ranking.

 Key: 1. A shared cost divided among enterprises. 2. Labour hired at an area threshold. 3. The mix of fixed and variable costs. 4. Transport. 5. False, it can reverse the ranking.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 14, 'Quiz B: application (10 marks)',
 '1. Vehicle costs 180,000, used 60/40 by usage. Allocate. (2)

 2. The same vehicle allocated by revenue share 70/30. What changes? (2)

 3. A price fall of 20 percent hits a high-fixed-cost farm. Explain the effect on required volume. (6)

 Key: 1. 108,000 and 72,000. 2. Dairy carries 126,000 instead of 108,000. 3. Contribution per unit falls, so volume must rise sharply to cover the same fixed cost, which may not be physically possible.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 15, 'Case study: the repairs that were capital',
 'A farmer recorded a new engine for the pump as a repair cost in one month. The month showed a loss and he concluded the enterprise was failing.

 Spread over the pump life, the cost was a depreciation charge that belonged partly to previous seasons.

 He had confused a capital expense with an operating one, and made a strategic decision on a one-month artefact.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 16, 'Case study: the enterprise that was quietly subsidised',
 'A farm kept three enterprises and pooled all costs. Each looked marginally profitable.

 Splitting direct costs and allocating shared ones by usage revealed that one enterprise, beans, was absorbing 40 percent of labour and returning 12 percent of revenue.

 Removing it released labour to the dairy enterprise, raising whole-farm profit without any new investment.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 17, 'Worked six-month cash flow',
 'Opening 14,000. M1: out 18,000 inputs, closing -4,000. M2: out 9,000 feed, closing -13,000. M3: in 12,000 milk, out 10,000, closing -11,000. M4: in 14,000, out 10,000, closing -7,000. M5: in 22,000, out 11,000, closing 4,000. M6: in 26,000, out 12,000, closing 18,000.

 Check: 14 - 18 - 9 + 12 - 10 + 14 - 10 + 22 - 11 + 26 - 12 = 18.

 The high fixed cost share shows up as a longer negative stretch than a variable-heavy enterprise would have.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 18, 'Regional variation notes',
 'Highlands: labour and inputs dominate variable costs; mechanisation raises fixed costs and risk.

 Semi-arid: moisture makes inputs riskier, so a higher variable share with lower fixed costs is safer.

 Lake basin: pest costs create a semi-variable step pattern through the season.

 Peri-urban: land rent is a large fixed cost; enterprise choice must cover it before profit begins.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 19, 'Worksheet',
 'For your farm, list direct costs per enterprise and shared costs separately. Choose an allocation method, apply it, and compute cost per unit for each enterprise.

 Then state which enterprise carries the most shared cost and whether that is fair.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 20, 'Mastery checklist',
 'I separate direct and indirect costs. I allocate shared costs with a stated method. I know my cost structure. I compute cost per unit in the unit that matches my decisions. I can explain why an enterprise looks better than it is.');

-- ------------------------------------------------------------
-- Lesson 3 (course 2) — Profit vs Cash Flow
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 1, 'Two different questions',
 'Profit asks whether the business earned more than it consumed. Cash flow asks whether there was money in the account when it was needed.

 A farm can be profitable and illiquid, or liquid and unprofitable. The first survives if financed; the second survives only until the assets run out.

 Financial literacy begins when a farmer can answer both questions separately and knows which one is binding this month (Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 2, 'Where the two diverge',
 'Four common sources of divergence: credit sales, purchases on account, inventory changes, and non-cash costs such as depreciation.

 Depreciation reduces profit but never appears in cash. A loan repayment reduces cash but is not a cost, except for its interest.

 Add a fifth for farms: home consumption, which reduces sellable output without a cash sale.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 3, 'The reconciliation',
 'To move from profit to cash: start with profit, add back depreciation, then adjust for changes in inventory, receivables and payables, then subtract loan principal repayments and asset purchases.

 This is why a farm can report a healthy profit and still be short. The adjustments are not optional extras; they are the bridge between the two statements (IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 4, 'Worked example: the bridge',
 'Profit 169,500. Add depreciation 28,000, giving 197,500. Inventory rose by 40,000, so cash falls to 157,500. Receivables rose by 15,000, so cash falls to 142,500. Principal repayment 30,000, so cash falls to 112,500. Equipment purchase 50,000, so cash falls to 62,500.

 Reported profit 169,500, actual cash movement 62,500. Both true. Without the bridge, the gap looks like theft or error.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 5, 'What commonly goes wrong',
 'Judging the year by the bank balance at harvest. Assuming a profitable season means the loan will be comfortable. Treating a loan as income. Ignoring the timing of receivables from buyers who pay late.

 And the most common of all: not separating the household drawing, so cash disappears without a recorded reason.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 6, 'What the evidence says',
 'Liquidity constraints, not profitability, dominate smallholder behaviour: farmers sell at harvest because cash is needed, even when storage would pay.

 Agricultural finance literature therefore treats working capital and timing as the core problem, with profitability a necessary but insufficient condition.

 The practical conclusion for a farm is to run both statements and to know which one is binding this month (Barry and Ellinger, 2012; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 7, 'Exercises',
 '1. Write your last season profit.

 2. Add back depreciation.

 3. Adjust for inventory change.

 4. Subtract principal repayments and asset purchases.

 5. Compare the result with the actual change in your bank balance.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 8, 'Case study: profitable and broke',
 'A dairy farmer reported a profit of 220,000 and could not pay a 15,000 feed bill in March.

 The bridge showed why: 90,000 of profit sat in unsold hay inventory, 60,000 was owed by a buyer paying late, and 70,000 had gone into a chiller.

 The business was sound and the month was unfundable. A 30-day facility solved it, but only because the bridge explained it.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 9, 'Indicative patterns',
 'Cereal farms: profit recognised at harvest, cash received over the following months; the gap can be large.

 Dairy: profit and cash close together because sales are monthly.

 Poultry: short cycles, so divergence is small but peaks are sharp.

 Horticulture: divergence mainly through spoilage and delayed buyer payments.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 10, 'Going deeper: working capital cycle',
 'The working capital cycle is the time from paying for inputs to receiving cash for output. For maize it can be eight months; for milk, days.

 A longer cycle needs more financing for the same profit. That is why two farms with equal profits can have very different financing needs.

 Shortening the cycle, through earlier payment terms or faster sales, is equivalent to raising finance without borrowing (World Bank, 2021).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 11, 'Glossary',
 'Liquidity: ability to meet payments as they fall due.

 Working capital cycle: time between paying for inputs and being paid for output.

 Reconciling: explaining the difference between two figures.

 Receivable: money owed to you.

 Payable: money you owe.

 Non-cash cost: a cost with no cash movement, such as depreciation.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 12, 'Self-assessment',
 '1. Give two reasons profit and cash differ. 2. Where does depreciation appear in the bridge? 3. Why is a loan repayment not a cost? 4. What does a long working capital cycle require? 5. Compute cash movement from profit 200,000, depreciation 30,000, inventory up 25,000.

 Key: 1. Credit sales and inventory changes, also depreciation. 2. Added back to profit. 3. Only the interest is a cost; principal is a balance sheet movement. 4. More financing. 5. 205,000.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 13, 'Quiz A: recall (5 marks)',
 '1. Define liquidity. 2. Name two non-cash costs. 3. What is the working capital cycle? 4. Which statement explains a cash shortage despite profit? 5. True or false: a loan repayment is an expense.

 Key: 1. Ability to meet obligations on time. 2. Depreciation, shrinkage (when written off). 3. Time from input payment to output cash. 4. The reconciliation. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 14, 'Quiz B: application (10 marks)',
 '1. Profit 169,500, depreciation 28,000, inventory up 40,000, receivables up 15,000. Cash movement before financing? (6)

 2. Why can a profitable farm fail? (4)

 Key: 1. 142,500. 2. Because obligations fall due before cash arrives, and there is no reserve or facility to bridge the gap.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 15, 'Case study: the harvest that was sold too late',
 'A farmer held maize for a price rise. The price rose 18 percent over five months, but storage loss was 6 percent and the household borrowed at high cost meanwhile.

 Net of loss and financing, the hold returned less than selling at harvest. Profit looked better; cash was worse.

 The decision was made on price alone, without the bridge.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 16, 'Case study: collecting earlier',
 'A vegetable supplier agreed with a buyer to be paid weekly instead of monthly. Nothing else changed.

 The working capital cycle shortened by three weeks and the farm stopped needing a seasonal overdraft. The cost of the change was a small discount on price.

 Financing avoided by negotiation is usually cheaper than financing bought from a lender.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 17, 'Worked six-month cash flow',
 'Opening 16,000. M1: in 30,000, out 26,000, closing 20,000. M2: in 28,000, out 27,000, closing 21,000. M3: in 25,000, out 29,000, closing 17,000. M4: in 38,000, out 30,000, closing 25,000. M5: in 60,000, out 32,000, closing 53,000. M6: in 30,000, out 28,000, closing 55,000.

 Check: 16 + 30 + 28 + 25 + 38 + 60 + 30 - 26 - 27 - 29 - 30 - 32 - 28 = 55.

 Profit for the half year exceeds the change in cash here because inventory rose. Both are correct.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 18, 'Regional variation notes',
 'Highlands: monthly milk income keeps the cycle short, so divergence is smaller.

 Semi-arid: one harvest, long cycle, largest financing need.

 Lake basin: two shorter cycles per year reduce the peak requirement.

 Coastal: buyer payment terms and spoilage are the main divergence drivers.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 19, 'Worksheet',
 'Produce the bridge from profit to cash for your last season. List each adjustment with its amount and a note explaining it. Compare the result with the actual change in your bank balance and explain any remaining difference.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 20, 'Mastery checklist',
 'I can compute both profit and cash movement. I can explain the difference line by line. I know my working capital cycle in weeks. I know which statement is binding this month. I have a plan for the gap.');

-- ------------------------------------------------------------
-- Lesson 4 (course 2) — Gross Margin Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 1, 'What gross margin tells you',
 'Gross margin is revenue minus variable costs for one enterprise. It answers: if I do this activity, what does it contribute towards the fixed costs of the farm and then to profit?

 It deliberately excludes fixed costs, because those are incurred whether or not you run this enterprise. That makes gross margin the right tool for choosing what to produce and how much (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 2, 'Per hectare or per unit',
 'Compute gross margin per unit that constrains you. If land is scarce, per hectare. If capital is scarce, per shilling of variable cost. If labour is scarce, per labour day.

 A crop with the highest per-hectare margin may be the wrong choice when cash is the constraint and it requires heavy upfront spending.

 Stating the unit is part of the analysis, not a detail (Barry and Ellinger, 2012).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 3, 'Comparing enterprises honestly',
 'Three rules. First, same period. Second, same unit basis and clearly stated. Third, include all variable costs, especially transport and casual labour.

 Comparing a gross margin that excludes transport with one that includes it is a common source of wrong decisions.

 Where an enterprise produces two outputs, such as maize and stover, value both or state that the second is ignored.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 4, 'Worked example: three enterprises',
 'Maize: revenue 121,500, variable 29,400, gross margin 92,100 per acre.

 Beans: revenue 72,000, variable 26,000, gross margin 46,000 per acre.

 Dairy, per cow: revenue 200,000, variable 118,000, gross margin 82,000.

 On land, maize wins. On capital, beans return 1.77 per shilling of variable cost against maize at 3.13, so maize still wins. On labour days, results differ again. State the constraint before ranking.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 5, 'What commonly goes wrong',
 'Leaving out family labour, which inflates the margin of labour-intensive enterprises.

 Using last year costs with this year prices. Mixing units between enterprises. Ignoring the share of fixed costs each enterprise causes, which matters when fixed costs are not truly fixed.

 And ranking on average seasons while ignoring the range, which is the risk hiding behind the margin.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 6, 'What the evidence says',
 'Gross margin analysis is the standard tool for enterprise selection in farm management because it isolates the decision of what to produce from the scale of the business.

 Its limitation is well documented: it says nothing about capital, timing or risk, so it must be paired with cash flow and sensitivity analysis.

 Farms that select enterprises with gross margin but ignore the cash cycle often choose activities they cannot finance (Kay et al., 2019; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 7, 'Exercises',
 '1. Compute gross margin per acre for your two main crops.

 2. Compute gross margin per shilling of variable cost for the same two.

 3. Identify which enterprise wins on land and which on capital.

 4. Add transport to both and recompute.

 5. State which constraint binds you most.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 8, 'Case study: the margin that ignored transport',
 'A farmer compared tomatoes and maize on gross margin per acre and chose tomatoes by a wide margin.

 The tomato margin had excluded transport, packaging and market fees. Included, the tomato margin fell below maize, and the season also carried higher price risk.

 The enterprise selection was correct arithmetic on the wrong cost list.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 9, 'Indicative gross margins',
 'Maize, per acre: 50,000 to 110,000. Beans: 30,000 to 60,000. Dairy, per cow per year: 60,000 to 100,000. Poultry layers, per bird per cycle: 300 to 700.

 These bands reflect typical costs and prices and will move with both. Use them to sense-check your own figures, not to replace them.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 10, 'Going deeper: margin per constrained resource',
 'Divide gross margin by the resource you cannot expand quickly. If land is fixed, per acre. If cash is fixed, per shilling of variable cost. If labour is fixed, per labour day. If water is fixed, per cubic metre.

 The enterprise that ranks highest per unit of the binding constraint is the correct choice, even if it loses on other measures.

 This single reframing explains most disagreements about which crop is best.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 11, 'Glossary',
 'Gross margin: revenue minus variable costs for one enterprise.

 Constraint: the resource that limits expansion.

 Margin per unit: gross margin divided by the constraining resource.

 Contribution: the amount an enterprise contributes to fixed costs.

 Enterprise: one production activity.

 Opportunity cost: the return from the next best alternative.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 12, 'Self-assessment',
 '1. What does gross margin exclude and why? 2. When should you use margin per shilling of variable cost? 3. What did the tomato farmer omit? 4. Given margin 92,100 and variable cost 29,400, what is return per shilling of variable cost? 5. Name the first step before ranking enterprises.

 Key: 1. Fixed costs, because they do not change with the enterprise. 2. When cash is the binding constraint. 3. Transport, packaging and market fees. 4. About 3.13. 5. Identify the binding constraint.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 13, 'Quiz A: recall (5 marks)',
 '1. Define gross margin. 2. Name the three common units for comparison. 3. Why include transport? 4. What is a constraint? 5. True or false: highest gross margin per acre is always the best choice.

 Key: 1. Revenue minus variable costs. 2. Per hectare, per shilling of variable cost, per labour day. 3. Because it is a real variable cost. 4. The resource that limits expansion. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 14, 'Quiz B: application (10 marks)',
 '1. Maize margin 92,100 on 29,400 variable cost; beans margin 46,000 on 26,000. Compute return per shilling and rank. (4)

 2. Land is the constraint. Which ranks first and why? (3)

 3. Name two risks the margin does not show. (3)

 Key: 1. Maize 3.13, beans 1.77, so maize ranks first on capital too. 2. Maize, because per acre margin is highest. 3. Price and yield variability, and cash timing.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 15, 'Case study: the crop that lost on labour',
 'A farm with limited family labour chose a high-margin vegetable that required daily attention. The margin per acre was the best on the farm.

 Labour ran out, weeding slipped, and the actual margin fell below the alternative crop. Measured per labour day, the vegetable was the worst option all along.

 The constraint was labour, and the analysis had used land.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 16, 'Case study: ranking per shilling',
 'A farmer with 40,000 of working capital compared three enterprises on return per shilling of variable cost rather than per acre.

 The best per acre needed 90,000 she could not raise. The best per shilling produced a smaller farm-level margin but was fully fundable and finished in one season.

 She ran the fundable option twice, and total margin exceeded the unfundable alternative.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 12,000 inputs, closing -2,000. M2: out 5,000, closing -7,000. M3: in 4,000, out 4,000, closing -7,000. M4: in 20,000, closing 13,000. M5: in 26,000, out 6,000, closing 33,000. M6: in 10,000, out 7,000, closing 36,000.

 Check: 10 - 12 - 5 + 4 - 4 + 20 + 26 - 6 + 10 - 7 = 36.

 The margin analysis chose the enterprise. This table says whether the choice was fundable.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 18, 'Regional variation notes',
 'Highlands: land is often the constraint, so per-acre margins dominate.

 Semi-arid: capital and risk dominate; margin per shilling and worst-case margins matter more.

 Lake basin: labour peaks twice a year; margin per labour day is a useful second ranking.

 Peri-urban: land rent makes per-acre margins misleading unless rent is allocated.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 19, 'Worksheet',
 'Compute gross margin for three enterprises per acre and per shilling of variable cost. Identify your binding constraint. Rank the enterprises for that constraint and state your choice with a reason.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 20, 'Mastery checklist',
 'I compute gross margin per enterprise. I state the unit and the constraint. I include all variable costs. I can explain why the top margin per acre may not be my choice. I have compared three enterprises on one page.');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 'ias41', 'IAS 41 Agriculture', 'IFRS Foundation', 2021, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/list-of-standards/ias-41-agriculture/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 1), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 2), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 3), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 4), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');
