-- ============================================================
-- SEED 012 — Course 2: Financial Literacy for Farmers (lessons 5-8)
-- ============================================================
-- Second half of Course 2. Same 20-page arc as Course 1 and seeds 011.
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/012_lesson_pages_course2_b.sql

-- ------------------------------------------------------------
-- Lesson 5 (course 2) — Break-Even Points
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 1, 'Break-even as a decision threshold',
 'Break-even is the volume or yield at which an enterprise stops losing money on its fixed costs. Above it, each unit adds profit; below it, each unit reduces the loss.

 Financial literacy means knowing that threshold before you commit, in your own numbers, at more than one price. A break-even computed after harvest is history, not management (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 2, 'The formula and its inputs',
 'Break-even units equal fixed costs divided by contribution margin per unit, where contribution margin is price minus variable cost per unit.

 Three inputs must be honest: fixed costs allocated to the enterprise, variable cost per unit, and the price actually achievable in the month of sale.

 Any of the three taken from memory rather than records will produce a confident and wrong answer.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 3, 'Break-even in value as well as units',
 'Break-even revenue equals fixed costs divided by the contribution margin ratio, where the ratio is contribution divided by price.

 This is useful when a farm sells several products and volume cannot be expressed in one unit.

 For a mixed farm, the margin ratio approach gives a single revenue threshold that the whole business must reach (Barry and Ellinger, 2012).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 4, 'Worked example: three prices, one enterprise',
 'Fixed costs 40,000. Variable cost 12 per kg. Price 40: contribution 28, break-even 1,429 kg. Price 32: contribution 20, break-even 2,000 kg. Price 26: contribution 14, break-even 2,857 kg.

 Expected yield 2,600 kg. At 40 and 32 the enterprise clears comfortably; at 26 it does not clear at all.

 The decision is not whether the average season works, but how likely the pessimistic price is.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 5, 'What commonly goes wrong',
 'Using a price from the best month. Excluding transport from variable cost, which understates break-even. Applying whole-farm break-even to a single enterprise.

 Ignoring that fixed costs change when the enterprise changes, so comparing break-even before and after expansion is inconsistent.

 And treating break-even as fixed when input prices move during the season.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 6, 'What the evidence says',
 'Break-even and contribution analysis are standard farm management tools because they separate the question of whether to produce something from how much of it to produce.

 Market price data for staples shows substantial within-season variation, which is why a single break-even figure can mislead by the time of harvest.

 Computing at three prices is the practical response (Kay et al., 2019; OECD and FAO, 2023).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 7, 'Exercises',
 '1. List fixed costs for one enterprise.

 2. Compute contribution per unit at three prices.

 3. Compute break-even units for each.

 4. Compute break-even revenue for the middle price.

 5. State the yield below which you would not plant.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 8, 'Case study: the expansion that failed the threshold',
 'A poultry farmer doubled the flock on the expectation of a stable egg price. Fixed costs rose with a second house and hired labour.

 The egg price fell 15 percent in the same month. Break-even volume rose above the new capacity, and the enterprise lost money at full production.

 The planning had used one price and had not recomputed the threshold after fixed costs changed.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 9, 'Indicative thresholds',
 'Maize, per acre: fixed 10,000 to 15,000, contribution 25 to 35 per kg, break-even 300 to 600 kg.

 Dairy, per cow per year: fixed 60,000 to 90,000, contribution 25 to 35 per litre, break-even 2,000 to 3,500 litres.

 Layers, per bird: fixed 150 to 250, contribution 60 to 120 per tray equivalent, break-even reached in the first third of the cycle.

 Use these as sanity checks only.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 10, 'Going deeper: margin of safety and utilisation',
 'Margin of safety is expected output minus break-even, divided by expected output. It answers how far output can fall before losses begin.

 Utilisation is expected output divided by capacity. A high break-even with low utilisation means the enterprise has no room for error, which is the most common reason expansions disappoint.

 Report both, every season, for every enterprise.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 11, 'Glossary',
 'Contribution margin: price minus variable cost per unit.

 Break-even: output where contribution covers fixed costs.

 Margin of safety: headroom between expected output and break-even.

 Utilisation: expected output as a share of capacity.

 Fixed cost: cost that does not vary with output in the season.

 Threshold: the point at which a decision changes.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 12, 'Self-assessment',
 '1. State the break-even formula in units. 2. Why compute at three prices? 3. What does margin of safety measure? 4. Fixed 40,000, contribution 20: what is break-even? 5. What happens to break-even if transport is excluded?

 Key: 1. Fixed cost divided by contribution per unit. 2. Because price varies and one figure misleads. 3. How far output can fall before losses. 4. 2,000 units. 5. It is understated.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. Define break-even revenue. 2. What is contribution ratio? 3. Name two things that shift break-even during a season. 4. Why is whole-farm break-even misleading for enterprises? 5. True or false: break-even is fixed at planning.

 Key: 1. Fixed costs divided by contribution ratio. 2. Contribution divided by price. 3. Input prices and selling price. 4. It mixes enterprises and hides the loss-maker. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. Fixed 40,000, price 32, variable 12. Compute break-even. (3)

 2. Expected yield 2,600. Compute margin of safety. (3)

 3. Price falls to 26. Explain the consequence for a farm with 2,600 kg capacity. (4)

 Key: 1. 2,000 kg. 2. About 23 percent. 3. Break-even rises to 2,857 kg, above capacity, so the enterprise loses money even at full production.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 15, 'Case study: the break-even that used a best price',
 'A farmer computed break-even using the highest price he had ever received. The resulting threshold was low and comforting.

 When the actual price came in 20 percent lower, the true threshold was materially higher and the season returned a loss.

 He had not been dishonest, only optimistic with one number. Three prices would have exposed it.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 16, 'Case study: choosing between two enterprises',
 'A farmer compared dairy and poultry on break-even utilisation. Dairy needed 65 percent of capacity to break even; poultry needed 88 percent.

 Both were profitable on paper. He chose dairy because it had room for error, and added a small poultry unit only when a market was secured.

 The comparison was not about average profit but about resilience.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 10,000, closing -2,000. M2: out 4,000, closing -6,000. M3: in 6,000, out 5,000, closing -5,000. M4: in 12,000, out 6,000, closing 1,000. M5: in 24,000, out 7,000, closing 18,000. M6: in 9,000, out 7,000, closing 20,000.

 Check: 8 - 10 - 4 + 6 - 5 + 12 - 6 + 24 - 7 + 9 - 7 = 20.

 Break-even says the season is viable. This table says it needs 6,000 of bridging money in month 2.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: yields reliable, so break-even is mostly a price question.

 Semi-arid: compute break-even against a poor-year yield, not an average.

 Lake basin: two seasons allow a loss in one to be recovered in the other.

 Coastal: perishability raises variable cost, pushing break-even close to capacity.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 19, 'Worksheet',
 'For one enterprise, write fixed costs, variable cost per unit, and three prices. Compute break-even units and margin of safety for each. State the decision rule you will use: plant only if expected yield exceeds break-even by at least a third.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 20, 'Mastery checklist',
 'I can compute break-even in units and in revenue. I use three prices. I can compute margin of safety and utilisation. I know my decision rule before planting. I recompute when fixed costs change.');

-- ------------------------------------------------------------
-- Lesson 6 (course 2) — Loan Affordability
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 1, 'What makes a loan affordable',
 'A loan is affordable when the enterprise it finances generates enough cash, on the repayment dates, to cover the instalment without starving the household or the working capital.

 Affordability is therefore a cash flow question, not a rate question alone. A cheap loan can be unaffordable if repayment falls in a dry month (Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 2, 'The three tests',
 'Test one, repayment capacity: does the enterprise net cash exceed the instalment with a margin? Lenders commonly require 1.3 to 1.5 times cover.

 Test two, term match: is the loan term shorter than the life of what it finances? A five-year loan for a ten-year asset is reasonable; a one-year loan for that asset is not.

 Test three, resilience: if the season is 20 percent worse, can the repayment still be met?'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 3, 'Cost of credit, expressed properly',
 'A rate quoted per month is not comparable with a rate quoted per year. Convert first: 2 percent per month is about 24 percent per year, before fees.

 Add arrangement fees, insurance and any forced savings. The effective annual cost is usually higher than the headline rate.

 Compare the effective cost with the return on the investment. If the investment returns less than the credit costs, borrowing destroys value (World Bank, 2021).');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 4, 'Worked example: can you service it',
 'A 120,000 loan over 12 months at 24 percent annual flat interest with a 2,000 fee. Total to repay about 150,800, monthly instalment about 12,567.

 The financed enterprise is a dairy cow expected to generate 14,000 monthly net cash. Cover is 1.11, below the usual 1.3 threshold.

 At a 20 percent worse season, net cash falls to 11,200, below the instalment. The loan is marginally affordable at best, and unaffordable under stress.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 5, 'What commonly goes wrong',
 'Repaying a long-term asset with short-term credit, which creates a refinancing crisis every year.

 Borrowing without a stated use, so the loan drifts into consumption. Ignoring fees and insurance when comparing offers.

 Assuming harvest proceeds will arrive before the instalment. And borrowing to cover a loss rather than to fund a profitable investment.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 6, 'What the evidence says',
 'Agricultural finance literature identifies repayment capacity and cash timing, rather than the quoted interest rate, as the main determinants of default among small borrowers.

 Index-based and value-chain credit models expand access, but the affordability test remains the same: cash generated must exceed instalments on the dates they fall due.

 Record keeping therefore improves credit access because it makes that test observable to a lender (World Bank, 2021; IFAD, 2021).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 7, 'Exercises',
 '1. Compute the monthly instalment for a loan you are considering.

 2. Compute net monthly cash from the enterprise it would finance.

 3. Compute the cover ratio.

 4. Recompute under a 20 percent worse season.

 5. Decide, and write the reason.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 8, 'Case study: the loan that was affordable only in a good year',
 'A farmer borrowed 200,000 for irrigation, repayable over 18 months. The irrigation raised yields by 25 percent and the first two instalments were comfortable.

 The third season failed. The instalment continued, the household borrowed from a neighbour, and the pump was sold to clear the balance.

 The term was correct, the asset was sound, and the cover ratio had been computed on the good year only.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 9, 'Indicative terms',
 'Input credit: 4 to 8 months, repaid at harvest. Effective annual cost 20 to 35 percent.

 Asset finance: 2 to 5 years. Effective annual cost 15 to 25 percent.

 Group or savings-based lending: 6 to 24 months, often lower cost but limited size.

 Digital lender: short term, fast disbursement, highest effective cost. Compare carefully.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 10, 'Going deeper: what lenders actually see',
 'A lender assesses whether repayment is likely, not whether the borrower is deserving. Three observable signals dominate: a cash history, a stated use of funds, and a second source of income.

 Records provide all three. A farmer with twelve months of entries can demonstrate repayment capacity with numbers; without records, the same farm looks like an assertion.

 Preparing those three items before applying changes the conversation more than shopping for a lower rate.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 11, 'Glossary',
 'Principal: the amount borrowed.

 Instalment: the regular payment covering principal and interest.

 Cover ratio: net cash divided by the instalment.

 Term: the period over which a loan is repaid.

 Effective cost: total cost of credit including fees, expressed annually.

 Refinancing: replacing one loan with another, usually to extend the term.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 12, 'Self-assessment',
 '1. What is a cover ratio and why does 1.3 matter? 2. Why match loan term to asset life? 3. Convert 2 percent per month to annual. 4. Cover is 1.11 and the season can fall 20 percent. What do you conclude? 5. Name three things a lender looks for.

 Key: 1. Net cash divided by instalment; lenders require a margin for error. 2. To avoid refinancing crises. 3. About 24 percent before fees. 4. The loan is not safely affordable. 5. Cash history, stated use, second income.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Define repayment capacity. 2. Name the three affordability tests. 3. What does effective cost include? 4. Why is a short loan for a long asset risky? 5. True or false: the lowest rate always means the cheapest loan.

 Key: 1. Cash available to service debt. 2. Capacity, term match, resilience. 3. Fees and insurance as well as interest. 4. It forces repeated refinancing. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. Loan 120,000 over 12 months at 24 percent flat plus 2,000 fee. Estimate total repayment and monthly instalment. (4)

 2. Net monthly cash 14,000. Compute cover. (3)

 3. A 25 percent fall in net cash: what happens to cover? (3)

 Key: 1. About 150,800 total, about 12,567 monthly. 2. 1.11. 3. Cover falls to about 0.83, below the instalment, so the loan is unaffordable under stress.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 15, 'Case study: borrowing to cover a loss',
 'A farmer took a loan to replace money lost in a failed season, with no new income planned.

 The loan funded consumption, the following season also disappointed, and the balance rolled over at higher cost.

 Borrowing to fund a loss only works if there is a clear repayment source. Otherwise it postpones and enlarges the problem.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 16, 'Case study: the group loan that worked',
 'A savings group lent 40,000 to a member for a dairy cow, repayable weekly over 18 months, at 1 percent per month.

 The weekly instalment matched daily milk income, the cover ratio was 1.6, and the cow was insured through the group. Repayment completed early with no default.

 Structure, not the interest rate, made it work.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 5,000. M1: in 30,000 loan, out 26,000 asset, closing 9,000. M2: in 12,000, out 9,000, closing 12,000. M3: in 13,000, out 9,000, closing 16,000. M4: in 13,000, out 9,000, closing 20,000. M5: in 14,000, out 9,000, closing 25,000. M6: in 14,000, out 9,000, closing 30,000.

 Check: 5 + 30 + 12 + 13 + 13 + 14 + 14 - 26 - 9 - 9 - 9 - 9 - 9 = 30.

 The 9,000 monthly outflow includes the instalment. The loan is affordable only because the asset produced income from month two.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: dairy and horticulture give monthly cash, which suits instalment loans.

 Semi-arid: single harvest means repayment dates must match harvest, not the calendar.

 Lake basin: two seasons allow two instalments per year.

 Coastal: tourism-linked income is seasonal; repayment schedules should follow it.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 19, 'Worksheet',
 'For a loan you are considering or hold, write the principal, term, effective annual cost and instalment. Write the enterprise net cash and the cover ratio. Recompute under a 20 percent worse season. State whether you would take it, and why.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 20, 'Mastery checklist',
 'I can compute an instalment and an effective cost. I can compute repayment cover. I test resilience at 20 percent worse. I match term to asset life. I can name my repayment source before I borrow.');

-- ------------------------------------------------------------
-- Lesson 7 (course 2) — Investment Decisions
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 1, 'Investing versus spending',
 'An investment is spending today for returns over more than one season. Seed is spending; a borehole is an investment.

 The financial question is not whether the item is useful, but whether the return over its life exceeds the cost of the money used to buy it, including the cost of not using that money elsewhere (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 2, 'Payback: simple and flawed',
 'Payback is the number of years for cumulative returns to equal the cost. It is easy to explain and useful as a first screen.

 Its flaw is that it ignores everything after payback, and ignores the time value of money.

 Use it to reject obviously slow projects, then use a better measure for the final decision.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 3, 'Return on investment and its limits',
 'ROI equals annual net benefit divided by the investment cost, as a percentage. It is comparable across projects and easy to communicate.

 Its limits: it ignores timing and life, and it can be inflated by underestimating running costs.

 State whether the ROI is average annual or total. Most confusion comes from leaving that unstated.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 4, 'Worked example: a milking machine',
 'A milking machine costs 180,000, lasts eight years, and saves 3,000 per month in labour, with 500 per month in maintenance.

 Net annual benefit is 30,000. Payback is six years, within the eight-year life. ROI is 16.7 percent per year.

 If the farm can borrow at 24 percent effective, the machine does not cover its cost of finance. At 12 percent, it does. The same project can be sensible or not depending on the money used.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 5, 'What commonly goes wrong',
 'Counting the benefit but not the running cost. Comparing projects with different lives as if they were equal. Ignoring the cost of capital, especially when borrowing.

 Buying an asset for status rather than return. And forgetting that a new asset often needs training, spare parts and a service arrangement.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 6, 'What the evidence says',
 'Capital budgeting in farm management uses payback as a screen and discounted measures for decisions, precisely because timing and life matter.

 Evidence from mechanisation and irrigation programmes shows that returns depend heavily on utilisation: assets that are underused rarely repay their cost, regardless of technical merit.

 The utilisation assumption is therefore the most important number in any investment case (Kay et al., 2019; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 7, 'Exercises',
 '1. Take one asset you are considering and list its full cost including installation.

 2. Estimate annual net benefit after running costs.

 3. Compute payback and ROI.

 4. Compare ROI with your cost of capital.

 5. State the utilisation assumption you used.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 8, 'Case study: the chiller used four months a year',
 'A horticulture group bought a cold room for 450,000, expecting year-round use. Mango harvest lasts three months; vegetables filled two more.

 Utilisation was 40 percent of the assumption. Running costs were fixed, revenue was seasonal, and payback stretched beyond the equipment life.

 The technical case was sound. The utilisation case was not tested.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 9, 'Indicative returns',
 'Irrigation kit: payback 2 to 4 years when water is reliable.

 Milking machine: payback 4 to 6 years at moderate herd size.

 Cold storage: payback 3 to 6 years at high utilisation, much longer below 50 percent.

 Transport: payback 3 to 5 years, sensitive to fuel and repairs.

 Treat these as ranges to test your own assumptions against.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 10, 'Going deeper: comparing projects with different lives',
 'Two projects cannot be compared on total return if one lasts three years and the other eight.

 The simple fix is to compare annual equivalent return: ROI expressed per year, and payback relative to life.

 The fuller fix is to discount future returns, because money received in year five is worth less than money today. Even a rough discount rate, such as your borrowing cost, improves the comparison markedly.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 11, 'Glossary',
 'Payback: years for returns to equal the investment cost.

 ROI: annual net benefit as a percentage of cost.

 Cost of capital: the effective cost of the money used, whether borrowed or own.

 Utilisation: how much of the asset capacity is actually used.

 Discount rate: the rate used to convert future money to today value.

 Annual equivalent: a return expressed per year to compare projects.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 12, 'Self-assessment',
 '1. What does payback ignore? 2. Given 180,000 cost and 30,000 annual benefit, what is payback and ROI? 3. Why does utilisation dominate? 4. When is an investment acceptable? 5. What is the cost of capital for your farm?

 Key: 1. Returns after payback and timing. 2. Six years, 16.7 percent. 3. Because returns depend on use, not ownership. 4. When return exceeds the cost of capital and payback fits the life. 5. Your borrowing rate, or the return you forgo elsewhere.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 13, 'Quiz A: recall (5 marks)',
 '1. Define an investment. 2. State the payback formula. 3. What does ROI divide by what? 4. Name the biggest assumption in an investment case. 5. True or false: a technically sound asset is always a good investment.

 Key: 1. Spending now for multi-season returns. 2. Cost divided by annual net benefit. 3. Annual net benefit by cost. 4. Utilisation. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 14, 'Quiz B: application (10 marks)',
 '1. Cost 180,000, annual net benefit 30,000, life 8 years. Compute payback and ROI. (4)

 2. Borrowing costs 24 percent. Should you buy it with borrowed money? (3)

 3. Utilisation falls to 40 percent. What happens to payback? (3)

 Key: 1. Six years, 16.7 percent. 2. No, the return is below the cost of finance. 3. Payback extends roughly in proportion, likely beyond the asset life.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 15, 'Case study: the pickup that did not pay',
 'A farmer bought a pickup to reduce transport costs from 1,200 to 600 per trip, 40 trips a year.

 Savings were 24,000 annually against a purchase of 600,000 and running costs of 90,000. Net benefit was negative before depreciation.

 The pickup solved a comfort problem, not an economic one. Naming it as an investment made the arithmetic misleading.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 16, 'Case study: the borehole that paid twice',
 'A group invested 800,000 in a borehole and pump, used for irrigation in two seasons and for livestock water year-round.

 Net benefit was 210,000 annually from higher yields plus 60,000 from livestock, giving payback under three years and ROI above 30 percent.

 Utilisation was near capacity, which is why the return held.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 17, 'Worked six-month cash flow',
 'Opening 40,000. M1: out 180,000 asset, plus 30,000 loan in, closing -110,000. M2: in 12,000, out 9,000, closing -107,000. M3: in 13,000, out 9,000, closing -103,000. M4: in 13,000, out 9,000, closing -99,000. M5: in 14,000, out 9,000, closing -94,000. M6: in 14,000, out 9,000, closing -89,000.

 Check: 40 + 30 - 180 + 12 + 13 + 13 + 14 + 14 - 9 - 9 - 9 - 9 - 9 = -89 thousand.

 The project can be sound and still leave a large cash hole. Financing must cover the hole, not just the purchase.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 18, 'Regional variation notes',
 'Highlands: machine investment often pays because utilisation is high and labour costs are rising.

 Semi-arid: irrigation investments pay only where water is reliable; test yield response first.

 Lake basin: storage investments compete with pest losses; both must be costed.

 Peri-urban: land is expensive, so investments in land are usually dominated by intensification.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 19, 'Worksheet',
 'Write one investment case in four lines: cost including installation, annual net benefit after running costs, payback, and ROI. Add your utilisation assumption and your cost of capital. Decide and state the reason.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 20, 'Mastery checklist',
 'I can compute payback and ROI. I state utilisation and cost of capital. I know why payback alone is insufficient. I compare returns with the cost of finance. I can say no to an asset that does not pay.');

-- ------------------------------------------------------------
-- Lesson 8 (course 2) — Reading Financial Statements
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 1, 'Three statements, three questions',
 'The profit and loss statement asks: did we earn more than we spent? The cash flow asks: was there money when needed? The balance sheet asks: what do we own and owe today?

 Reading them together answers the question a single statement cannot: is this business getting stronger or weaker (IFRS Foundation, 2015).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 2, 'The balance sheet in farm terms',
 'Assets: land, livestock, equipment, inventory, cash, receivables. Liabilities: loans, supplier credit, accrued wages. Equity: assets minus liabilities.

 Two ratios matter most for small farms. Current ratio is short-term assets over short-term liabilities, a liquidity check. Debt to equity shows how much of the business is financed by borrowing.

 A farm with strong profit and weak equity is fragile.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 3, 'Reading the numbers as a story',
 'Read profit first: is the business earning? Read cash second: is it surviving? Read the balance sheet third: is it building or consuming?

 Then read the trend across three periods. One year is a snapshot; three years show direction.

 A statement that is consistent, simple and reviewed beats a sophisticated statement produced once.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 4, 'Worked example: the same profit, two farms',
 'Farm A: profit 150,000, debt 400,000, equity 300,000. Debt to equity 1.33. Current ratio 0.8.

 Farm B: profit 120,000, debt 50,000, equity 600,000. Debt to equity 0.08. Current ratio 2.4.

 Farm A earns more and is far more fragile. If the next season is poor, A faces repayment pressure that B does not.

 Profit alone would have ranked them the other way round.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 5, 'What commonly goes wrong',
 'Looking only at profit. Ignoring the balance sheet because it seems complicated. Comparing a farm with itself last year without adjusting for a loan taken in between.

 Valuing assets at optimistic prices. And mixing household assets and debts into the farm balance sheet.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 6, 'What the evidence says',
 'Lenders assess three things: repayment capacity from cash flow, collateral and equity from the balance sheet, and consistency from records.

 Simpler standards for small entities exist precisely so that these three can be produced without a full accounting function.

 The practical consequence is that a farm able to present all three statements, even simply, accesses better terms than one presenting only a profit figure (IFRS Foundation, 2015; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 7, 'Exercises',
 '1. List your assets with conservative values.

 2. List your liabilities with balances.

 3. Compute equity.

 4. Compute current ratio and debt to equity.

 5. Compare with last year and explain the change.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 8, 'Case study: the farm that looked rich',
 'A farm showed strong profit for three years and expanded each season on credit.

 The balance sheet, prepared for the first time, showed debt to equity of 2.1 and a current ratio of 0.6. Most assets were equipment that could not be sold quickly.

 One bad season triggered asset sales at poor prices. The statements had been available all along; nobody had read the second and third.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 9, 'Indicative ratios',
 'Current ratio: 1.5 to 2.5 is comfortable for a small farm; below 1.0 signals strain.

 Debt to equity: below 0.5 is conservative; above 1.5 is highly geared for a smallholder.

 Net profit margin: 20 to 35 percent on revenue is typical for mixed farms.

 Asset turnover: revenue divided by assets, useful for comparing intensity of use.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 10, 'Going deeper: what the ratios cannot tell you',
 'Ratios describe the past and cannot see price collapse, disease or a buyer disappearing. They also hide quality: inventory may be unsellable, receivables uncollectable.

 Use them as early warning, not as a verdict. Pair them with a risk list and a cash flow forecast.

 A farm with good ratios and no risk plan is well documented and still exposed.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 11, 'Glossary',
 'Balance sheet: assets, liabilities and equity at a date.

 Equity: assets minus liabilities.

 Current ratio: short-term assets over short-term liabilities.

 Gearing: the share of the business financed by debt.

 Asset turnover: revenue divided by total assets.

 Collateral: an asset pledged against a loan.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 12, 'Self-assessment',
 '1. Which statement shows liquidity? 2. Compute equity from assets 900,000 and liabilities 400,000. 3. What does debt to equity 2.1 imply? 4. Why do ratios need a risk list? 5. Which farm is stronger: A with profit 150,000 and debt 400,000, or B with profit 120,000 and debt 50,000?

 Key: 1. The balance sheet. 2. 500,000. 3. Heavy reliance on borrowing. 4. Because they describe the past and hide future exposure. 5. B, because it is far less fragile.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 13, 'Quiz A: recall (5 marks)',
 '1. Name the three statements and their questions. 2. Define current ratio. 3. What is gearing? 4. Why value assets conservatively? 5. True or false: profit is the best single measure of a farm.

 Key: 1. P&L, cash flow, balance sheet. 2. Short-term assets over short-term liabilities. 3. Share financed by debt. 4. To avoid overstating equity. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 14, 'Quiz B: application (10 marks)',
 '1. Assets 900,000, liabilities 400,000. Compute equity and debt to equity. (4)

 2. Current assets 120,000, current liabilities 150,000. Compute current ratio and interpret. (3)

 3. A farm has excellent ratios but one buyer. What is the risk? (3)

 Key: 1. Equity 500,000, debt to equity 0.8. 2. 0.8, which signals short-term strain. 3. Concentration risk that no ratio captures.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 15, 'Case study: the inventory that was not worth its value',
 'A farm balance sheet carried 300,000 of grain inventory at market price. Part was infested and part was pledged against a loan.

 On inspection the realisable value was 90,000. Equity had been overstated by 210,000, and a lender discovered it during due diligence.

 Conservative valuation is not pessimism; it is accuracy.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 16, 'Case study: the three statements that won better terms',
 'A cooperative member presented three years of simple statements: one page each.

 The lender saw stable margins, equity growing from 200,000 to 520,000, and a current ratio above 1.5 throughout.

 She received a two-year facility rather than the twelve-month facility offered to members without statements, at a lower effective cost.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 17, 'Worked six-month cash flow',
 'Opening 25,000. M1: in 40,000, out 35,000, closing 30,000. M2: in 38,000, out 36,000, closing 32,000. M3: in 35,000, out 38,000, closing 29,000. M4: in 45,000, out 37,000, closing 37,000. M5: in 60,000, out 40,000, closing 57,000. M6: in 42,000, out 38,000, closing 61,000.

 Check: 25 + 40 + 38 + 35 + 45 + 60 + 42 - 35 - 36 - 38 - 37 - 40 - 38 = 61.

 Cash rises 36,000 over the period. Whether the business is stronger also depends on debt and inventory, which is the balance sheet question.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 18, 'Regional variation notes',
 'Highlands: mixed enterprises produce larger, less comparable statements; keep one column each.

 Semi-arid: inventory values swing with harvest; value conservatively and note the date.

 Lake basin: two seasons per year make half-year statements meaningful.

 Coastal: receivables from hotels and exporters can be large; watch the current ratio.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 19, 'Worksheet',
 'Prepare a simple balance sheet: assets with conservative values, liabilities with balances, equity as the difference. Compute current ratio and debt to equity. Write two sentences on what changed since last year.'),
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 20, 'Mastery checklist',
 'I can read all three statements. I can compute equity, current ratio and gearing. I value assets conservatively. I can explain what the ratios cannot see. I review all three each season.');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 5), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 6), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 7), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 2 AND order_num = 8), 'ias41', 'IAS 41 Agriculture', 'IFRS Foundation', 2021, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/list-of-standards/ias-41-agriculture/');
