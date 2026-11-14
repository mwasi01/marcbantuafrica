-- ============================================================
-- SEED 008 — Course 1 deepening: pages 4-7 for every lesson
-- ============================================================
-- Batch 2 of the content programme. Each lesson gains four pages:
--   4  A worked example with real cost and price figures
--   5  What commonly goes wrong
--   6  What the evidence says
--   7  Exercises, checklist and key takeaways
--
-- Existing pages 1-3 are untouched; INSERT OR IGNORE plus the
-- UNIQUE(lesson_id, page_num) constraint makes this safe to re-run.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/008_lesson_pages_course1_deep.sql

-- ------------------------------------------------------------
-- Lesson 1 — Why Most Farms Struggle
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 4, 'Worked example: two farms, one road',
 'Two neighbouring farms in Kiambu each hold two acres of maize. Farm A plants on time, uses two bags of fertiliser per acre, weeds twice and harvests 3,600 kg. Farm B plants three weeks late, uses one bag per acre and weeds once, harvesting 2,100 kg.

 At KES 45 per kg, Farm A earns KES 162,000 and Farm B earns KES 94,500. Farm A spent about KES 8,000 more on fertiliser and KES 6,000 more on labour. It is still ahead by roughly KES 53,000 on the same land, in the same season, with the same rainfall.

 That difference is management, not luck. Notice that Farm B did work hard; the labour was simply applied at the wrong time and in the wrong quantity. Hard work without a plan produces a harvest, not a profit.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 5, 'The five failures that cost the most',
 'In order of cost, based on farm audits and extension reports: late planting, which cuts yield in rain-fed maize; thin plant populations from poor seed or careless broadcasting; missing or mistimed fertiliser; weeding after the critical period, when the crop has already lost the competition; and post-harvest loss from poor drying and storage.

 Each failure looks small in isolation and cheap to skip at the moment of the decision. Together they routinely explain the difference between two and five tonnes per hectare.

 The important management insight is that all five are timing problems. None of them is solved by spending more money. They are solved by deciding earlier and booking resources before the season starts.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 6, 'What the evidence says',
 'Yield gap studies across sub-Saharan Africa consistently find that attainable yields on farmers own fields exceed actual yields by a factor of two to four, and that the gap is explained by management and input timing more than by missing technology.

 Sustainable intensification reviews covering thousands of African field trials report that combining improved seed, organic matter, mineral fertiliser and timely weeding raises yields substantially, but that single interventions produce much smaller gains. The bundle matters more than any ingredient.

 Smallholder farms dominate African food production, so the gap is not a marginal issue: closing even part of it on existing land has more impact than expanding cultivated area (Pretty et al., 2011; Snapp et al., 2010; Lowder et al., 2016).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 7, 'Exercises and takeaways',
 'Exercise 1. Write the yield, price and total cost of your last three maize seasons. Calculate your cost per kilogram for each.

 Exercise 2. For your worst season, identify which of the five failures applied. Estimate what one extra tonne per hectare would have been worth at that season price.

 Exercise 3. Choose the one failure you can control next season with a date attached, and write the date.

 Key takeaways. Most of the gap is management, not technology. The five big failures are timing failures. Bundles beat single interventions. Measure your own gap before copying a neighbour.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');

-- ------------------------------------------------------------
-- Lesson 2 — Treating Your Farm as a Business
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 4, 'Worked example: one farm, two wallets',
 'A two-acre dairy and maize farm receives KES 38,000 in milk payments each month. Historically the same M-Pesa account paid school fees, bought feed and covered transport, and the farm never knew whether it was solvent.

 The change: a second wallet used only for farm money. Every milk payment goes in; feed, labour, vet and transport come out. The owner pays themselves KES 12,000 per month into the household wallet, recorded as a farm cost.

 After three months the farm wallet showed what the household wallet had hidden: feed was 44 percent of milk income, not the 30 percent the farmer assumed, and transport was eating another 9 percent. That single separation produced the biggest cost correction of the year.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 5, 'What commonly goes wrong',
 'First, family labour is treated as free. It is not: it has an opportunity cost, and ignoring it makes a poor enterprise look profitable. Second, farm money and household money share one account, so capital is silently consumed. Third, the owner takes no stated salary and then borrows to cover household shocks. Fourth, assets are bought for status rather than return, a motorbike or a sprayer that sits idle.

 Fifth, and most damaging, there is no separation between what the business owns and what it owes. Without that, a loan looks like income and a sale looks like profit.

 Each failure is fixed on one page: a wallet, a wage line, an asset list and a debt list.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 6, 'What the evidence says',
 'Farm business training programmes that combine production skills with financial management and market access produce larger income effects than production-only training, because the financial constraints bind first.

 Studies of smallholder finance find that formal records and separated business finances are among the strongest predictors of access to credit, since lenders cannot assess a business that has no observable cash history. The value of records here is not bookkeeping for its own sake; it is eligibility.

 International accounting standards for small entities provide a simplified framework for exactly this purpose, which is why the concepts in this course follow that structure rather than full corporate accounting (IFRS Foundation, 2015; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 7, 'Exercises and takeaways',
 'Exercise 1. Open a second wallet or notebook for farm money only, starting today.

 Exercise 2. Decide your monthly owner salary and write it down. Pay it on a fixed date for three months.

 Exercise 3. List every asset the farm owns with a replacement value, then every debt with its monthly payment.

 Key takeaways. Separate the business from the household on paper. Price family labour. Pay yourself deliberately. What you own and what you owe are two different lists, and both matter.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

-- ------------------------------------------------------------
-- Lesson 3 — Understanding Your Costs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 4, 'Worked example: a full maize season',
 'One acre of maize, rain-fed, Kiambu. Land preparation KES 4,500. Seed 10 kg at KES 220, which is 2,200. Fertiliser, two bags of planting and one top-dress, 11,400. Herbicide and one spray, 2,300. Casual labour for weeding, 12 days at 400, which is 4,800. Harvest labour, 3,000. Transport to the depot, 1,800. Bags and twine, 900. Total variable cost is 30,900.

 At a harvest of 2,700 kg and a farm-gate price of KES 45, revenue is 121,500 and the gross margin 90,600 per acre.

 Now add fixed costs allocated to that acre: land rent 8,000, depreciation on the sprayer and store 1,500, interest on input credit 2,400. Net margin is 78,700. Dropping the price to 35 and holding costs, revenue falls to 94,500 and net margin to 51,700.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 5, 'What commonly goes wrong',
 'Cost sheets usually omit five real costs: the transport that quietly absorbs 5 to 10 percent of revenue; drying and storage losses, which are a cost even when no money changes hands; interest on input credit, which is often the cost of being late; family labour, which the farm consumes without recording; and depreciation, which arrives as a surprise when a sprayer dies.

 A second error is counting only cash. A season that consumed 60 days of family labour and returned KES 20,000 may have returned less than casual employment would have paid.

 A third is comparing enterprises on total cost instead of cost per unit, which makes the smaller enterprise look cheaper.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 6, 'What the evidence says',
 'Post-harvest losses in sub-Saharan Africa for grains are commonly estimated at 10 to 20 percent between harvest and consumption, varying with drying, storage and transport. Those losses are a real cost, often larger than the fertiliser bill, and they fall on the farmer.

 Cost structure studies of African smallholder systems show that labour and inputs dominate variable costs, while losses and transport dominate the costs that are invisible in normal farm records.

 The practical consequence is that improvements in drying, threshing and storage frequently return more than another bag of fertiliser per shilling spent, which is why cost analysis and loss analysis must be done together (FAO, 2019; IFAD, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 7, 'Exercises and takeaways',
 'Exercise 1. Complete a cost sheet for one acre of your main crop, marking each line V or F.

 Exercise 2. Estimate your post-harvest loss by weighing a sample after storage and comparing with harvest weight.

 Exercise 3. Compute your cost per kilogram at your actual yield, then at 50 percent more yield.

 Key takeaways. Cash spent is not the whole cost. Unit costs reveal what totals hide. Losses and interest belong on the sheet. Fixed costs exist even in a bad season.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

-- ------------------------------------------------------------
-- Lesson 4 — Introduction to Farm Records
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 4, 'Worked example: one week of records',
 'Monday. Bought two bags of fertiliser, KES 7,600, farm wallet. Tuesday. Four casual labourers weeded plot two, one day each, KES 1,600. Wednesday. Sold 120 kg of maize at KES 45, KES 5,400. Thursday. Vet visited one cow, KES 1,200 plus KES 800 medicine. Friday. Paid transport for milk, KES 600. Saturday. Sold 40 litres of milk at KES 50, KES 2,000. Sunday. No entries.

 Seven lines. Money in, 7,400. Money out, 11,800. Six fields each, under five minutes a day.

 At the end of the month those lines answer questions no memory can: which week consumed the most cash, whether the vet cost is rising, and what the milk enterprise actually contributes after transport.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 5, 'What commonly goes wrong',
 'The most common failure is designing a form that captures everything, then abandoning it in week two. The second is keeping records in three places: a notebook, a phone note and a memory. The third is recording only sales, so costs are invisible.

 Fourth, records are never read. A register that is never reviewed is a cost with no benefit. Fifth, units drift: maize recorded in bags one week and kilograms the next, which quietly breaks every later calculation.

 The fix is boring and it works: one place, four fields minimum, one monthly review, consistent units.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 6, 'What the evidence says',
 'Extension and finance studies consistently find that record-keeping correlates with access to credit, because records are the only way a lender can observe repayment capacity. Smallholders who can show three seasons of consistent records are treated very differently from those who cannot.

 Digital record tools improve consistency and allow aggregation, but evidence from field programmes shows that adoption depends on the record burden and on whether the data is returned to the farmer as useful feedback. A tool that only extracts data is abandoned; a tool that gives back a monthly summary survives.

 That is why the monthly review matters more than the form design (FAO, 2011; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 7, 'Exercises and takeaways',
 'Exercise 1. Record every farm transaction for seven days, four fields each: date, item, quantity, amount.

 Exercise 2. At the end of the week, total money in and out and write one observation.

 Exercise 3. Choose a fixed monthly review date and put it in your calendar.

 Key takeaways. Small and consistent beats complete and abandoned. One place, four fields. Review monthly. Records are the entry ticket to credit.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'ifpri2022', 'Global Food Policy Report', 'IFPRI', 2022, 'International Food Policy Research Institute', 'https://www.ifpri.org/publication/2022-global-food-policy-report');

-- ------------------------------------------------------------
-- Lesson 5 — Planning Your Season
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 4, 'Worked example: the cost of three weeks',
 'A farmer in Nakuru intends to plant on the first reliable rain. Land preparation is booked late, so planting slips three weeks. Nothing else changes: same seed, same fertiliser, same weeding.

 In rain-fed maize, each week of delay after the optimum window typically costs a measurable share of yield, and the last weeks of the window are much worse than the first. A realistic result is a drop from 2,700 kg to about 2,100 kg on the acre.

 At KES 45 per kg that is 27,000 in lost revenue against a land preparation saving of perhaps 2,000. The plan was not wrong about agronomy; it was wrong about dates.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 5, 'What commonly goes wrong',
 'Planning failures cluster around four points: land preparation starts too late because the tractor or oxen were never booked; inputs are bought with cash that arrives after planting; labour is assumed rather than agreed, so weeding waits until hands are free; and storage is not prepared, so a good harvest is damaged in a bad store.

 A fifth failure is planning for an average season. Rainfall variance in East Africa is large, so a plan with no dry-spell contingency is a plan for one scenario only.

 The remedy is simple and unglamorous: a dated checklist agreed before the rains, with named people responsible for each item.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 6, 'What the evidence says',
 'Agronomic research across East African maize systems shows planting date is among the strongest determinants of yield, interacting with variety maturity and rainfall distribution. Early planting within the window consistently outperforms late planting across sites and seasons.

 Climate projections for the region point to more variable onset and more frequent dry spells within the season, which raises the value of short-maturing varieties, staggered planting and contingency planning rather than a single fixed date.

 Planning is therefore not a formality: it is the management response to climate variability (KALRO, 2020; IPCC, 2022).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 7, 'Exercises and takeaways',
 'Exercise 1. Write your target planting window and the date by which land preparation must finish.

 Exercise 2. List every input needed and the date it must be on the farm.

 Exercise 3. Name the person responsible for labour at planting and at first weeding.

 Key takeaways. Dates drive yield more than most inputs. Plan backwards from the rains. Book labour and inputs, not just seeds. Plan for a dry spell, not an average year.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

-- ------------------------------------------------------------
-- Lesson 6 — Enterprise Budgets
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 4, 'Worked example: the four blocks',
 'One acre of maize. Revenue block: 2,700 kg at KES 45 is 121,500.

 Variable costs block: seed 2,200, fertiliser 11,400, sprays 2,300, casual labour 7,800, harvest labour 3,000, transport 1,800, bags 900. Total 29,400.

 Gross margin block: 121,500 minus 29,400 is 92,100 per acre.

 Fixed and overhead block: land rent 8,000, depreciation 1,500, interest 2,400, share of administration 1,000. Total 12,900. Net margin is 79,200.

 Now the test: drop the price to 38. Revenue becomes 102,600 and net margin 60,300. Still positive, so the enterprise survives a 16 percent price fall. Raise the fertiliser cost by a third and the margin falls by 3,800. The budget has told you which risk matters.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 5, 'What commonly goes wrong',
 'Unit mixing is the classic error: seed cost per kilogram, fertiliser per bag, yield per hectare and price per debe, all combined in one arithmetic. The result is confidently wrong.

 The second error is omitting family labour while including hired labour, which makes the enterprise look better than it is. The third is forgetting that a budget is per unit of land, not per season, so comparing a one-acre and a three-acre enterprise without per-acre figures misleads.

 The fourth is treating the budget as a forecast rather than a set of assumptions to test, and the fifth is never comparing the budget with what actually happened.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 6, 'What the evidence says',
 'Enterprise budgeting is the standard analytical tool in farm management for comparing alternatives before committing resources, precisely because it forces assumptions into the open. Its value in extension settings comes less from the arithmetic than from the conversation it starts about prices and yields.

 Evidence from farm business programmes shows that farmers who budget before the season revise input choices more often and detect loss-making enterprises earlier than those who do not.

 Budgets do not improve prices or rainfall. They improve the decisions made before either is known (Kay et al., 2019; Barry and Ellinger, 2012).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 7, 'Exercises and takeaways',
 'Exercise 1. Build the four blocks for your main enterprise using last season actual figures.

 Exercise 2. Recalculate with price down 20 percent and with yield down 20 percent.

 Exercise 3. Write the three assumptions your result depends on most, and where you will track them.

 Key takeaways. One enterprise, one unit, one page. Test assumptions one at a time. Compare budget with actual at harvest. A budget that survives a bad price is a robust enterprise.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'ifpri2022', 'Global Food Policy Report', 'IFPRI', 2022, 'International Food Policy Research Institute', 'https://www.ifpri.org/publication/2022-global-food-policy-report'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

-- ------------------------------------------------------------
-- Lesson 7 — Cash Flow Basics
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 4, 'Worked example: the week six gap',
 'Thirteen weeks from planting. Opening balance KES 15,000. Weeks one to three: inputs and land preparation take 18,000, closing balance negative 3,000 by week three.

 Weeks four to six: weeding labour 6,000, household drawing 12,000, no income. The gap deepens to about 21,000.

 Week seven: first milk sales resume, 9,000 weekly. The gap closes by week eleven, but the farm needed 21,000 of bridging finance in week six.

 That number, 21,000 in week six, is what a cash flow forecast produces and what a profit statement cannot. With it, the farmer can negotiate before the crisis rather than sell maize early at a discount.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 5, 'What commonly goes wrong',
 'The main failure is believing profit and cash are the same, so a profitable plan is assumed affordable. The second is underestimating the household drawing, which is the largest unplanned outflow for most farms.

 The third is selling at harvest because cash is needed, then buying back later at a higher price. The fourth is using short-term credit for long-term assets. The fifth is having no reserve, so every shock becomes a distress sale.

 A cash flow forecast does not prevent the gap; it makes the gap visible early enough to choose how to fund it.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 6, 'What the evidence says',
 'Research on smallholder market behaviour repeatedly finds liquidity constraints, not price expectations, driving immediate post-harvest sales. Farmers sell when cash is needed, even when storage would pay, because the alternative is borrowing at high cost or losing an asset.

 This links directly to the wider evidence on agricultural finance: the binding constraint for many small farms is working capital timing rather than profitability.

 The practical response is to smooth the gap with a reserve, staged purchases or a committed buyer arrangement, rather than to chase higher prices that cannot be reached without cash to wait (Barry and Ellinger, 2012; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 7, 'Exercises and takeaways',
 'Exercise 1. Build a thirteen-week cash flow for the coming season with your known dates.

 Exercise 2. Find the lowest closing balance and write the month it occurs.

 Exercise 3. Decide now how you would fund that gap: reserve, credit, staged sales, or reduced household drawing.

 Key takeaways. Profit is not cash. The gap has a date and an amount. Forecast so you can negotiate early. A reserve is cheaper than a distress sale.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');

-- ------------------------------------------------------------
-- Lesson 8 — Break-Even Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 4, 'Worked example: three price scenarios',
 'Fixed costs for the acre are 12,900. Variable cost is 29,400, or about KES 10.90 per kg at 2,700 kg. At a price of 45, contribution is 34.10 per kg and break-even is 12,900 divided by 34.10, or about 378 kg.

 At a price of 38, contribution is 27.10 per kg and break-even rises to 476 kg. At a price of 30, contribution is 19.10 and break-even is 675 kg.

 All three are far below a realistic harvest, which means this enterprise is robust to price for this cost structure. A different enterprise, say tomatoes with high variable costs and perishability, would show a break-even much closer to its expected yield.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 5, 'What commonly goes wrong',
 'The first error is using an average price that never applied in the month of sale. The second is excluding some variable costs, which flatters contribution and understates break-even.

 The third is applying a whole-farm break-even to a single enterprise, then blaming the wrong crop. Break-even belongs at enterprise level.

 The fourth is forgetting that break-even changes with yield when variable cost is expressed per hectare rather than per kilogram. The fifth is treating break-even as a one-time calculation rather than a monthly check as prices move.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 6, 'What the evidence says',
 'Farm management texts treat break-even and contribution margin as the core comparison tools for enterprise selection, because they separate the decision of what to produce from the scale of production.

 Market price data for staple crops in the region shows substantial within-season variation, which is why a break-even calculated once at planting can mislead by harvest.

 The practical implication is to compute break-even at three prices, plan against the pessimistic one, and treat the optimistic one as upside (Kay et al., 2019; OECD and FAO, 2023).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 7, 'Exercises and takeaways',
 'Exercise 1. Compute break-even for your main enterprise at the last three prices you received.

 Exercise 2. Compare each with your realistic yield and decide whether the enterprise is robust.

 Exercise 3. Repeat for a second enterprise and rank them.

 Key takeaways. Break-even is output where profit is zero. Use price minus variable cost per unit. Compute at three prices. Plan against the pessimistic case.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

-- ------------------------------------------------------------
-- Lesson 9 — Marginal Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 4, 'Worked example: the fourth bag',
 'An acre of maize with no fertiliser yields 1,500 kg. One bag raises it to 2,000, two bags to 2,400, three to 2,650, four to 2,750.

 The added kilos are 500, 400, 250 and 100. Each bag costs 3,800. At KES 45 per kg, the added revenue is 22,500, 18,000, 11,250 and 4,500.

 The first three bags pay. The fourth returns 4,500 for 3,800, a margin of just 700 before the extra labour and risk. In a dry year, that fourth bag can lose money. Marginal analysis says stop at three, which is exactly the decision a blanket recommendation cannot make for your plot.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 5, 'What commonly goes wrong',
 'The most expensive mistake is applying a national recommendation without testing it on your own soil. The second is continuing an activity because money was already spent on it, which is the sunk cost trap.

 The third is expanding area instead of intensifying the best land, where marginal returns are usually higher. The fourth is ignoring the interaction between inputs: more fertiliser without timely weeding often returns very little.

 The fifth is comparing average returns rather than marginal ones, which hides the point where the next unit stops paying.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 6, 'What the evidence says',
 'Long-term trials across East and Southern Africa show large variation in fertiliser response by soil type, organic matter and rainfall, with some sites responding strongly and others barely at all to the same rate.

 Reviews of sustainable intensification find that combining mineral fertiliser with organic matter and improved practices raises response rates substantially, which means marginal returns depend on the whole system, not on the bag alone.

 That is the case for on-farm testing: the response curve is local, and only your own strips can tell you where the next bag stops paying (Snapp et al., 2010; KALRO, 2020).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 7, 'Exercises and takeaways',
 'Exercise 1. Run a three-strip trial next season with zero, one and two extra bags.

 Exercise 2. Record yield per strip and compute added revenue and added cost.

 Exercise 3. Identify where your marginal return falls below the cost of the input.

 Key takeaways. Decide at the margin, not on averages. Returns diminish. Blanket recommendations are a starting point, not an answer. Test on your own soil.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'ciat2017', 'Soil fertility and fertiliser response in East African smallholder systems', 'International Center for Tropical Agriculture (CIAT)', 2017, 'CIAT', 'https://alliancebioversityciat.org'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107');

-- ------------------------------------------------------------
-- Lesson 10 — Risk Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 4, 'Worked example: one enterprise versus two',
 'Farm A grows two acres of maize only. Good year: 5,400 kg at 45 is 243,000. Bad year, half the yield: 121,500. The range is 121,500 wide.

 Farm B grows one acre of maize and keeps two dairy cows. Good year: maize 2,700 kg at 45 is 121,500, plus 7,200 litres of milk at 50 is 360,000, total 481,500. Bad year: maize halves to 60,750, milk falls 15 percent to 306,000, total 366,750. The range is about 115,000 wide on a larger base.

 Farm B has more income and less proportional variation, because the two enterprises do not fail together. That is diversification working, and it is measurable on one page.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 5, 'What commonly goes wrong',
 'The biggest error is concentration: one crop, one buyer, one market day. The second is holding no reserve, so a single shock forces a distress sale at the worst possible time.

 The third is informal risk sharing that quietly fails, because neighbours face the same shock in the same season. The fourth is buying insurance without understanding the trigger and basis risk. The fifth is treating risk management as a cost rather than as part of the return.

 A useful discipline is to write the three risks that could halve income this season, and the response for each, before planting.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 6, 'What the evidence says',
 'Household risk studies in rural Africa find that shocks, particularly drought and illness, are strongly associated with distress asset sales and with subsequent poverty persistence, which is why risk management affects long-run income, not only this season variance.

 Index-based insurance has expanded access where claims assessment was the barrier, but evaluations also document basis risk and low take-up when the trigger does not match local experience.

 Diversification, staggered planting and reserves remain the most reliable tools available to smallholders without formal insurance (IPCC, 2022; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 7, 'Exercises and takeaways',
 'Exercise 1. List your three biggest risks and write a response for each.

 Exercise 2. Compute your income range for one enterprise versus two.

 Exercise 3. Size your reserve at one month of fixed costs and set a date to reach it.

 Key takeaways. Name the risk before it arrives. Diversify across enterprises that fail differently. A reserve is a management tool. Understand any insurance trigger before paying for it.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');

-- ------------------------------------------------------------
-- Lesson 11 — Using Data to Decide
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 4, 'Worked example: beans or maize',
 'You must choose what follows maize on one acre. Records from three seasons show maize gross margins of 92,100, 61,000 and 78,000, average 77,033 but ranging by 31,000. Beans show 58,000, 54,000 and 60,000, average 57,333 and much steadier.

 The averages favour maize by about 20,000. But the worst maize season (61,000) is only slightly better than the best beans season (60,000), and maize costs more cash up front.

 The decision therefore depends on something the averages do not contain: whether you can fund the maize inputs and tolerate the bad year. That is a data-informed decision, not a data-only one.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 5, 'What commonly goes wrong',
 'Averages hide risk, so a single good season can dominate a three-year mean. Memory is generous: farmers reliably over-recall good years, which is an argument for written records rather than recollection.

 Sunk costs distort choices: money already spent on a crop is not a reason to keep funding it. Small samples mislead: one season is an anecdote, three is a pattern.

 Finally, data is collected and never used. The fix is a decision log with the options, figures used, choice and later outcome.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 6, 'What the evidence says',
 'Studies of agricultural decision support consistently find that the value of data comes from the feedback loop, not the dataset: farmers who review outcomes against expectations improve faster than those who simply record more.

 Evidence on digital advisory services shows larger effects when recommendations are tailored to the farm and to the season than when they are generic, which requires farm-level history.

 That is the practical case for three seasons of honest records: they convert generic advice into advice about your farm (IFPRI, 2022; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 7, 'Exercises and takeaways',
 'Exercise 1. Write a decision you face next season and list three options.

 Exercise 2. For each option, fill expected yield, price and variable cost from your records.

 Exercise 3. Note the worst case for each and whether you could absorb it.

 Key takeaways. State the decision as a comparison. Look at range, not only averages. Ignore sunk costs. Keep a decision log and review it.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'ifpri2022', 'Global Food Policy Report', 'IFPRI', 2022, 'International Food Policy Research Institute', 'https://www.ifpri.org/publication/2022-global-food-policy-report'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

-- ------------------------------------------------------------
-- Lesson 12 — Your Farm Business Plan
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 4, 'Worked example: a two-acre plan',
 'Position: two acres, one acre maize, one acre beans, two cows, no debt, last season net margin 79,000.

 Goals: raise net margin to 120,000; milk per cow from 12 to 16 litres; record every transaction.

 Enterprise plan: maize two bags per acre, 2,700 kg expected at 45; beans 600 kg at 120; milk 8,000 litres at 50.

 Cash flow: gap of 21,000 in week six, funded from the reserve built in the previous season.

 Risks: dry spell at flowering, milk price fall, illness. Responses: staggered planting, two buyers, one month reserve.

 Measurement: monthly record review, margin per acre at harvest.

 One page. Every number traceable to a record.

 Page 4 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 5, 'What commonly goes wrong',
 'Plans are written for a lender, then filed and forgotten. Goals are written as adjectives rather than numbers, so progress cannot be measured. Risks are omitted, so the first shock invalidates the whole document.

 Costs are copied from a neighbour rather than taken from records, which reproduces the errors of someone else. And the plan is rewritten from scratch each season, discarding the evidence of what was assumed last time.

 The most common failure is length: a twenty-page plan for a two-acre farm is a sign that the plan is for someone else.

 Page 5 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 6, 'What the evidence says',
 'Business planning guidance for small farms emphasises that plans are management instruments, and that their value comes from periodic review against actual results rather than from the document itself.

 Agricultural finance studies note that lenders weight repayment capacity and cash history more heavily than narrative, which is why the cash flow and records sections carry the most weight in practice.

 The evidence therefore supports a short plan, grounded in records, reviewed four times a year (Kay et al., 2019; World Bank, 2021).

 Page 6 of 7'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 7, 'Exercises and takeaways',
 'Exercise 1. Write the six sections in two pages using your own records.

 Exercise 2. Set four review dates and put them in your calendar.

 Exercise 3. At each review, write one line on what changed and why.

 Key takeaways. Plan to run the farm, not to impress a lender. Numbers, not adjectives. Include risks and responses. Review four times a year, do not rewrite.

 Page 7 of 7');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'ifad2021', 'Rural Development Report 2021: Transforming food systems for rural prosperity', 'IFAD', 2021, 'International Fund for Agricultural Development', 'https://www.ifad.org/en/rural-development-report');

-- ------------------------------------------------------------
-- Pagination belongs to the reader UI, not to the prose. Strip the
-- in-body "Page X of Y" footers (from both batches) so a lesson reads
-- cleanly and the reader stays the single source of "page N of M".
-- Safe to re-run: the patterns are simply absent afterwards.
-- ------------------------------------------------------------
UPDATE lesson_pages
SET body = TRIM(
    REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(REPLACE(
        REPLACE(REPLACE(REPLACE(body, 'Page 1 of 3', ''), 'Page 2 of 3', ''), 'Page 3 of 3', ''),
        'Page 4 of 7', ''), 'Page 5 of 7', ''), 'Page 6 of 7', ''), 'Page 7 of 7', ''),
        'Page 1 of 7', ''), 'Page 2 of 7', ''), 'Page 3 of 7', ''))
WHERE lesson_id IN (SELECT id FROM lessons WHERE course_id = 1);
