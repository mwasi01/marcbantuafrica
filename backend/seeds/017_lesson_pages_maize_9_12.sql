-- ============================================================
-- SEED 017 — Maize content: lessons 9-12 (20 pages each)
-- ============================================================
--   9   Storage, Aflatoxin and Loss Control
--   10  Marketing, Grading and Price Strategy
--   11  Cost of Production and Budgeting
--   12  Record Keeping for Maize
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/017_lesson_pages_maize_9_12.sql

-- ------------------------------------------------------------
-- Maize lesson 9 — Storage, Aflatoxin and Loss Control
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 1, 'What storage actually protects',
 'Grain in store is money at risk. Every month of storage carries insect damage, moisture uptake, rodent loss and quality decline.

 Storage is worth paying for only when the price rise exceeds these losses plus the cost of the money tied up.

 Treating the store as a free warehouse is the most common hidden loss on a maize farm (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 2, 'The main storage pests',
 'The larger grain borer is the most destructive: it reduces grain to dust and spreads quickly through infested bags.

 Weevils cause steady, less spectacular loss. Mould develops wherever moisture and warmth combine.

 Infestation usually starts in the store, not the field, which is why cleaning and inspection matter more than any single treatment.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 3, 'Aflatoxin: the invisible problem',
 'Aflatoxin is produced by moulds that grow when grain is not dried quickly or is stored damp. It is invisible, heat-stable and regulated in trade.

 Contamination can occur in the field, especially after late harvest or during drying in humid weather, and continues in poor storage.

 Prevention is the only control: timely harvest, fast and even drying to 13 or 14 percent, and dry, ventilated storage.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 4, 'Worked example: bags versus hermetic liners',
 'A farmer stores 2,000 kg for six months. Traditional bags: losses around 15 percent, which is 300 kg, worth 13,500 at KES 45.

 Hermetic liners at about 250 per 90 kg bag need roughly 23 liners, which is 5,750, and cut losses to near zero.

 Savings are about 7,750 for one season, and the liners can be reused, so the return improves further next year (FAO, 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 5, 'What commonly goes wrong',
 'Bagging grain above 14 percent moisture. Storing new grain on top of old grain that harbours insects.

 Treating with chemicals and then not inspecting. Keeping the store dark, warm and sealed without ventilation.

 And selling the visibly mouldy bags while unknowingly selling contaminated grain.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 6, 'What the evidence says',
 'Hermetic storage trials in Africa consistently show losses below 2 percent over several months, against far higher losses in conventional bags, with no chemical treatment needed.

 Aflatoxin studies show the strongest predictor is drying and storage moisture, not the variety or the region.

 The economics therefore favour investing in the storage method before investing in storage capacity (FAO, 2019; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 7, 'Exercises',
 '1. Record the moisture at which you bagged last season.

 2. Count and inspect stored bags for dust and holes.

 3. Price hermetic liners for your typical volume.

 4. Estimate your own storage loss by weighing a sample.

 5. Write your storage inspection schedule.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 8, 'Case study: the batch that became dust',
 'A farmer bought grain from two sources and stored everything together in one room. One consignment carried larger grain borer.

 Within three months most bags were infested and roughly a third of the value was lost. Only then did he notice the holes and dust.

 Infestation had been visible in week four, which is why inspection frequency matters more than the treatment chosen.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 9, 'Indicative figures',
 'Traditional bag storage, six months: 10 to 20 percent loss.

 Hermetic storage, six months: under 2 percent.

 Safe moisture for storage: 13 to 14 percent.

 Liner cost: about 200 to 300 per 90 kg bag, reusable for several seasons.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 10, 'Going deeper: the inspection routine',
 'Inspect every two weeks for six months. Look for dust at the bag base, holes, webbing and a warm or musty smell.

 Take a sample, spread it in good light, and look for live insects and fines. Record what you see.

 A two-week inspection catches an infestation while it is one bag, not the whole store.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 11, 'Glossary',
 'Hermetic storage: sealed storage that removes oxygen, killing insects.

 Larger grain borer: a destructive storage pest that turns grain to dust.

 Fines: broken grain and dust, a sign of insect damage.

 Aflatoxin: a mycotoxin produced by moulds, harmful and regulated.

 Ventilation: airflow that carries away moisture and heat.

 Quality downgrade: a lower price because of moisture, mould or damage.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 12, 'Self-assessment',
 '1. What is the most destructive storage pest? 2. Why is aflatoxin hard to detect? 3. At what moisture should grain be bagged? 4. What is the loss effect of hermetic liners? 5. What is your inspection interval?

 Key: 1. Larger grain borer. 2. It is invisible and heat-stable. 3. 13 to 14 percent. 4. Losses fall to under 2 percent. 5. Any interval of two weeks or so.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 13, 'Quiz A: recall (5 marks)',
 '1. Name three types of storage loss. 2. What does hermetic mean? 3. What causes aflatoxin? 4. Why is moisture the key variable? 5. True or false: chemical treatment removes the need to inspect.

 Key: 1. Insects, mould, rodents. 2. Sealed against air. 3. Mould growth in damp grain. 4. It drives mould and insect development. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 14, 'Quiz B: application (10 marks)',
 '1. 2,000 kg stored, 15 percent loss, price 45. What is the loss worth? (3)

 2. Liners cost 5,750 and prevent that loss. Is it worth it in one season? (4)

 3. Name the two cheapest prevention steps. (3)

 Key: 1. 300 kg, worth 13,500. 2. Yes, 7,750 net in one season. 3. Dry to 13 to 14 percent, and store dry and ventilated.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 15, 'Case study: the contract lost to testing',
 'A farmer stored grain at estimated 16 percent moisture and sold to a trader who tested every consignment.

 The aflatoxin reading exceeded the buyer threshold and the load was rejected at the gate, while transport had already been paid.

 The price of prevention, proper drying, was a few days of time. The price of failure was the whole load plus freight.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 16, 'Case study: the group store with a rule',
 'A cooperative built a store with pallets, ventilation and a strict rule that no grain entered above 14 percent.

 Losses fell from an estimated 12 percent to under 3 percent, and the group began selling to a buyer who required quality assurance.

 The rule was the innovation; the building was ordinary.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: out 6,000 liners, closing 6,000. M2: in 15,000 sales, closing 21,000. M3: out 4,000, closing 17,000. M4: in 18,000, closing 35,000. M5: out 5,000, closing 30,000. M6: in 12,000, closing 42,000.

 Check: 12 - 6 + 15 - 4 + 18 - 5 + 12 = 42.

 Storage spending happens before the price rise, which is exactly why farmers skip it, and exactly why it pays.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 18, 'Regional variation notes',
 'Highlands: damp conditions make drying the bottleneck.

 Semi-arid: low humidity helps drying but rodents and temperature swings matter.

 Lake basin: high humidity; hermetic storage shows its biggest advantage here.

 Coastal: aflatoxin risk highest; never store above 14 percent.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 19, 'Worksheet',
 'Measure moisture before bagging. Count your bags and estimate months of storage. Price a hermetic option. Compare with your estimated loss and decide.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 20, 'Mastery checklist',
 'I bag only dry grain. I inspect every two weeks. I can price storage against expected loss. I never mix old and new grain. I understand aflatoxin prevention.');

-- ------------------------------------------------------------
-- Maize lesson 10 — Marketing, Grading and Price Strategy
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 1, 'Price is not one number',
 'The price you receive depends on grade, moisture, timing, buyer and location. A single quoted market price hides all five.

 Farmers often compare a farm-gate price with a market price without deducting transport, fees and losses, and conclude they are being cheated.

 The right comparison is net price at your gate after every deduction (FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 2, 'Grading and quality premiums',
 'Buyers pay for cleanliness, dryness, broken-grain content and absence of mould. A downgrade of one grade can cost more than a month of storage gains.

 Simple grading at home, sieving, drying and removing broken grain, can move a load up a grade at almost no cost.

 Ask the buyer what the grade thresholds are and measure against them.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 3, 'Channels and aggregation',
 'Channels include farm-gate traders, local markets, aggregators, processors and institutional buyers. Each has different price, payment terms and volume requirements.

 Aggregating with neighbours reaches volume thresholds and improves bargaining power, at the cost of coordination.

 Payment terms matter as much as price: a higher price paid two months late can be worse than a lower price paid on delivery.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 4, 'Worked example: three channels compared',
 '2,700 kg. Farm gate at 45 is 121,500 with no costs.

 Local market at 48 is 129,600, less transport 3,000 and market fees 1,500, giving 125,100.

 Aggregator at 52 but requiring grade one, which you achieve, less transport 2,000, giving 138,400. If your grain only reaches grade two, the price drops to 48 and the net is 127,600.

 Grade, not the headline price, decides the ranking.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 5, 'What commonly goes wrong',
 'Selling at harvest out of necessity and calling it a price decision. Comparing gross prices between channels.

 Ignoring payment risk with a new buyer. Selling ungraded grain and accepting the lowest grade by default.

 And holding grain without checking whether storage loss and interest exceed the expected price rise.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 6, 'What the evidence says',
 'Market access studies find that aggregation and grading raise realised prices more reliably than waiting for price movements, because quality premiums are more predictable than price forecasts.

 Liquidity constraints remain the main reason farmers sell at harvest, which is why storage and credit interventions are complementary rather than alternatives.

 Payment reliability is a substantial hidden factor in channel choice (FAO, 2017; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 7, 'Exercises',
 '1. List three buyers and their quoted prices and payment terms.

 2. Deduct transport and fees to get net price at your gate.

 3. Ask each buyer their grade thresholds.

 4. Grade a sample of your grain.

 5. Decide your channel and write why.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 8, 'Case study: the aggregator who paid late',
 'A farmer chose a buyer offering 8 percent above the local market but paying after 60 days.

 He financed the gap with a short loan costing about 6 percent of the value, and spent two days chasing payment.

 Net of financing and time, the premium buyer was worse than the local market that paid on delivery.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 9, 'Indicative figures',
 'Farm-gate versus market spread: commonly 5 to 15 percent before costs.

 Quality premium for grade one over grade two: 5 to 10 percent.

 Storage gain from holding three months: variable and often smaller than expected after losses.

 Payment delay: value the delay at your borrowing cost per month.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 10, 'Going deeper: the hold-or-sell table',
 'Write four lines: expected price later, storage loss percentage, interest or opportunity cost, and risk of quality loss.

 If the price gain exceeds the sum of the other three, holding pays. If not, sell.

 Doing this on paper, before the harvest rush, converts an emotional decision into a calculation.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 11, 'Glossary',
 'Net price: price after all deductions.

 Grade: a quality classification used by buyers.

 Aggregation: pooling produce from several farmers to reach volume.

 Payment terms: when and how a buyer pays.

 Quality premium: extra price for higher grade.

 Channel: a route to market, such as trader, market or processor.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 12, 'Self-assessment',
 '1. Name the five things that determine your price. 2. Why compare net rather than gross prices? 3. What is a quality premium? 4. When does holding grain pay? 5. Which channel will you use and why?

 Key: 1. Grade, moisture, timing, buyer, location. 2. Costs differ by channel. 3. Extra price for better grade. 4. When price gain exceeds loss, interest and quality risk. 5. Any channel with a stated reason.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 13, 'Quiz A: recall (5 marks)',
 '1. Define net price. 2. Name two grading factors. 3. What is aggregation? 4. Why do payment terms matter? 5. True or false: the highest quoted price is always best.

 Key: 1. Price after deductions. 2. Moisture, cleanliness, broken grain. 3. Pooling produce to reach volume. 4. A late payment has a cost. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 14, 'Quiz B: application (10 marks)',
 '1. Market price 48, transport 3,000, fees 1,500 on 2,700 kg. Compute net. (4)

 2. Farm gate is 45. Which is better and by how much? (6)

 Key: 1. 129,600 less 4,500 is 125,100, which is 46.33 per kg. 2. Farm gate gives 121,500, so the market is better by 3,600.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 15, 'Case study: the load rejected on moisture',
 'A farmer delivered to a processor without checking moisture. The load was docked two grades and he accepted the price because the transport was already paid.

 The moisture was 16 percent. Drying two more days would have earned roughly 12,000 more on the same load.

 The cost of the delivery made him accept a worse outcome than staying home.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 16, 'Case study: the group contract',
 'Twelve farmers aggregated 30 tonnes and negotiated a supply contract with a miller at a fixed price, with quality specifications.

 Individual members had previously sold at farm gate at a lower price. The group covered the cost of a moisture meter and a cleaner from the premium.

 Volume created the negotiation; quality kept the contract.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 17, 'Worked six-month cash flow',
 'Opening 8,000. M1: out 7,000 inputs, closing 1,000. M2: out 9,000, closing -8,000. M3: out 4,000, closing -12,000. M4: in 25,000 early sales, closing 13,000. M5: in 35,000, closing 48,000. M6: in 10,000, closing 58,000.

 Check: 8 - 7 - 9 - 4 + 25 + 35 + 10 = 58.

 Selling 40 percent at harvest to fund the rest is often the best available strategy, not a failure of nerve.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 18, 'Regional variation notes',
 'Highlands: closer to urban buyers, so quality premiums are accessible.

 Semi-arid: distances are long; transport costs can erase market price advantages.

 Lake basin: strong trader presence, but payment terms vary widely.

 Coastal: export and hospitality buyers offer premiums for consistent quality.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 19, 'Worksheet',
 'For three buyers, write price, transport, fees and payment terms. Compute net price per kilogram for each. Grade your grain against the best buyer standard and decide.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 20, 'Mastery checklist',
 'I compare net prices, not headlines. I know the grade thresholds. I value payment delays. I have more than one channel. I use a hold-or-sell calculation, not a hunch.');

-- ------------------------------------------------------------
-- Maize lesson 11 — Cost of Production and Budgeting
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 1, 'What an acre of maize costs',
 'Two numbers matter: cost per acre, which decides whether to plant, and cost per kilogram, which decides whether the enterprise competes.

 Cost per acre without yield tells you nothing about profitability. Cost per kilogram without price tells you the margin on every kilo sold.

 Both come from the same cost sheet (Kay et al., 2019).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 2, 'Building the sheet',
 'List every cost: land preparation, seed, fertiliser, herbicide, weeding labour, harvest labour, transport, bags, and any hired drying or storage.

 Then add depreciation for equipment used, interest on any input credit, and family labour at a stated rate.

 Mark each line variable or fixed. The variable total is the base for gross margin.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 3, 'The three judgements',
 'First, price: use what you actually received, not the best price in the district.

 Second, yield: use your three-season average, and note the worst case separately.

 Third, family labour: state whether it is included, because it changes the answer materially.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 4, 'Worked example: the full maize budget',
 'Per acre: land preparation 4,500, seed 2,200, fertiliser 11,400, herbicide 1,800, weeding labour 4,800, harvest 3,000, transport 1,800, bags 900. Variable cost 30,400.

 At 2,700 kg and 45, revenue is 121,500 and gross margin 91,100. Cost per kg is 11.26.

 Add fixed costs 12,900, giving net margin 78,200 and full cost per kg of 16.04. At a price of 35, revenue is 94,500 and net margin 51,200.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 5, 'What commonly goes wrong',
 'Omitting transport and bags, which are small per unit and large in total. Ignoring family labour, which flatters the result.

 Using a yield from a good year as the planning number. And forgetting depreciation on a sprayer or store used by the enterprise.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 6, 'What the evidence says',
 'Enterprise budgeting is the standard way to compare crop options before committing resources, because it makes assumptions visible and testable.

 Farm business programmes find that budgeting farmers revise input decisions more often and detect loss-making enterprises earlier than non-budgeting farmers.

 The budget does not predict the season; it prices the risk (Kay et al., 2019; Barry and Ellinger, 2012).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 7, 'Exercises',
 '1. Build your maize cost sheet with last season actuals.

 2. Compute cost per acre and cost per kilogram.

 3. Recompute at a 20 percent lower yield.

 4. Recompute at a 20 percent lower price.

 5. State the point at which you would not plant.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 8, 'Case study: the budget that stopped a planting',
 'A farmer planned three acres of maize with borrowed money. The budget showed a net margin of 78,200 per acre at 45, but only 31,000 at the pessimistic price of 35 after loan interest.

 With repayment obligations of 60,000 per acre equivalent, the pessimistic case would not service the loan.

 He planted two acres instead and kept one acre for a crop with a shorter cycle.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 9, 'Indicative figures',
 'Variable cost per acre: 25,000 to 35,000 in the highlands.

 Net margin per acre: 50,000 to 110,000 depending on yield and price.

 Cost per kilogram at a 2,700 kg yield: about 11 for variable cost, about 16 fully costed.

 These bands move with input and output prices; use them to sense-check your sheet.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 10, 'Going deeper: cost per kilogram across yields',
 'The same 30,400 variable cost gives 20.27 per kg at a 1,500 kg yield, 11.26 at 2,700, and 8.69 at 3,500.

 Input cost per kilogram is therefore a yield story as much as a price story.

 This is why two farmers buying identical inputs can have very different unit costs, and why yield improvements usually beat price negotiation.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 11, 'Glossary',
 'Gross margin: revenue minus variable costs.

 Full cost: variable plus fixed costs including depreciation and interest.

 Unit cost: cost divided by kilograms produced.

 Budget: a structured set of assumptions about costs and returns.

 Fixed cost: cost that does not vary with output in the season.

 Sensitivity: the effect of changing one assumption.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 12, 'Self-assessment',
 '1. Compute cost per kg from 30,400 variable cost and 2,700 kg. 2. Why does yield change unit cost? 3. What fixed costs belong in a maize budget? 4. What is your no-plant price? 5. Is family labour in your budget?

 Key: 1. About 11.26. 2. The same cost spreads over more kilograms. 3. Depreciation, rent, interest, administration. 4. Any stated price below which you would not plant. 5. Any answer, as long as it is stated.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 13, 'Quiz A: recall (5 marks)',
 '1. What two numbers describe cost of production? 2. Why include transport? 3. What does gross margin exclude? 4. Name one non-cash cost. 5. True or false: a good yield guarantees profit.

 Key: 1. Cost per acre and cost per kilogram. 2. It is a real variable cost. 3. Fixed and overhead costs. 4. Depreciation. 5. False, price matters.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 14, 'Quiz B: application (10 marks)',
 '1. Revenue 121,500, variable 30,400, fixed 12,900. Compute gross and net margin. (4)

 2. Yield falls to 2,000 kg at the same cost. What happens to cost per kg? (3)

 3. Price falls to 35. Compute revenue and net margin. (3)

 Key: 1. Gross 91,100, net 78,200. 2. It rises to 15.20 variable. 3. Revenue 94,500, net margin 51,200.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 15, 'Case study: the farm that was not profitable',
 'A farmer grew two acres of maize for four seasons and believed it was profitable because money came in at harvest.

 A cost sheet using records showed an average margin of 34,000 per acre, before family labour. Valuing family labour cut it to 8,000.

 The crop was feeding the household, which has value, but it was not the business he thought it was.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 16, 'Case study: the budget that justified borrowing',
 'A farmer budgeted for a 60,000 input loan at 24 percent for six months, costing about 7,200 in interest.

 The budget showed a net margin of 78,200 per acre, or 71,000 after interest, and a pessimistic case of 23,800 after interest.

 With repayment cover of about 3.3 in the expected case and 1.1 in the pessimistic one, he borrowed for two acres rather than four.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 17, 'Worked six-month cash flow',
 'Opening 10,000. M1: out 9,000 land prep, closing 1,000. M2: out 10,000 seed and fertiliser, closing -9,000. M3: out 5,000 weeding, closing -14,000. M4: out 3,000 spray and labour, closing -17,000. M5: in 45,000, closing 28,000. M6: in 8,000, closing 36,000.

 Check: 10 - 9 - 10 - 5 - 3 + 45 + 8 = 36.

 The budget said the season was profitable. This table says it needed 17,000 of financing by month four.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 18, 'Regional variation notes',
 'Highlands: higher yields and higher input use; unit costs competitive.

 Semi-arid: lower yields mean unit costs rise quickly unless inputs are reduced.

 Lake basin: two crops per year improve annual unit cost.

 Coastal: pest and drying costs raise the variable cost base.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 19, 'Worksheet',
 'Build your own maize budget: every variable cost, fixed costs, yield, price. Compute cost per kilogram, gross margin, net margin. Add a pessimistic column. State your decision rule.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 20, 'Mastery checklist',
 'I know my cost per acre and cost per kilogram. I state whether family labour is included. I test a pessimistic price and yield. I know my no-plant threshold. I compare budget with actual at harvest.');

-- ------------------------------------------------------------
-- Maize lesson 12 — Record Keeping for Maize
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 1, 'The five numbers that matter',
 'For maize, five records do most of the work: planting date, plant population, input quantities and cost, harvest weight, and price received.

 Add the labour days and you can compute almost everything in lessons 1 to 11 without new data.

 Recording more than this is optional; recording less makes next season budget a guess (FAO, 2011).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 2, 'The seasonal log',
 'Keep one page per field per season, with entries written as things happen rather than reconstructed later.

 Dates matter as much as amounts: a planting date and a weeding date explain more yield variation than most inputs.

 Photographs of the field at key stages are cheap evidence and take seconds.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 3, 'From records to the budget',
 'At season end, total the inputs, divide by area for cost per acre, and divide by harvest for cost per kilogram.

 Compare with the budget you wrote before planting. Differences are the learning.

 This comparison, done annually, is what turns records into management.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 4, 'Worked example: three seasons compared',
 'Season one: 2,400 kg at 42, cost 29,000, margin 71,800.

 Season two: 2,700 kg at 45, cost 30,400, margin 91,100.

 Season three: 2,100 kg at 48, cost 31,000, margin 69,800.

 The best price was in the worst season, and the best yield in the middle one. Without records, the farmer would remember season two and plan on it every year.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 5, 'What commonly goes wrong',
 'Recording only sales. Recording amounts without dates. Mixing bags and kilograms.

 Keeping records in a phone that is lost, or in a book that stays in the house while the field work happens.

 And never reviewing, so the data exists but never changes a decision.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 6, 'What the evidence says',
 'Record keeping correlates strongly with access to credit and with the speed of learning from one season to the next.

 Digital tools improve consistency and enable comparison, but adoption depends on the burden of entry and on returning useful summaries to the farmer.

 The five-number minimum is designed precisely for that threshold (FAO, 2011; World Bank, 2021).'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 7, 'Exercises',
 '1. Write the five numbers for last season from memory.

 2. Fill the gaps from receipts, messages or memory prompts.

 3. Compute cost per kg and margin.

 4. Compare with the season before.

 5. Set a weekly recording time.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 8, 'Case study: the receipt that won the argument',
 'A farmer and a buyer disagreed about the weight delivered. The farmer had a photograph of the weighing scale and the receipt.

 The dispute was resolved in his favour within a day, and the buyer began sending written confirmations.

 Records serve in disputes as well as in planning.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 9, 'Indicative effort',
 'Five numbers per field per season: about ten minutes at planting and fifteen at harvest.

 Weekly input entries: two to three minutes.

 Annual comparison: thirty minutes.

 The total is under two hours a year for the data behind every decision in this course.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 10, 'Going deeper: from data to a decision rule',
 'After three seasons you can write rules such as: plant by the second week of the rains, target 44,000 plants, cap fertiliser at three bags, sell 40 percent at harvest.

 These rules encode your own evidence and can be written on one page.

 They are also the beginning of a farm business plan that is specific rather than generic.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 11, 'Glossary',
 'Seasonal log: one page per field per season.

 Cost per kilogram: total cost divided by harvest weight.

 Decision rule: a written rule derived from your own records.

 Comparison: budget against actual.

 Population count: plants measured per unit area.

 Price received: the net price you actually got.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 12, 'Self-assessment',
 '1. Name the five numbers. 2. Why do dates matter? 3. In the three-season example, which was the worst season by margin? 4. What does a decision rule do? 5. When will you record?

 Key: 1. Planting date, population, input cost, harvest weight, price. 2. They explain more variation than most inputs. 3. Season three, at 69,800. 4. It turns records into a standing choice. 5. Any fixed, realistic time.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 13, 'Quiz A: recall (5 marks)',
 '1. What is a seasonal log? 2. Why are receipts useful? 3. What is cost per kilogram? 4. Name one common recording failure. 5. True or false: more fields is better than fewer fields.

 Key: 1. A page per field per season. 2. They settle disputes and supply figures. 3. Total cost over harvest weight. 4. Missing dates or sales-only records. 5. False, the minimum that survives is best.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 14, 'Quiz B: application (10 marks)',
 '1. Compute margin for 2,100 kg at 48 with cost 31,000. (4)

 2. A farmer remembers only his best season. What two risks does this create? (6)

 Key: 1. 100,800 less 31,000 is 69,800. 2. Overestimating next season and under-providing for risk, so plans and budgets are built on an outlier.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 15, 'Case study: the forgotten weeding',
 'A farmer was convinced the poor season came from bad seed. His records showed the first weeding had moved from week three to week six.

 The seed was the same variety as the good year. The delay explained the yield difference.

 Memory had assigned the cause to the most expensive input rather than to the recorded date.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 16, 'Case study: the member who set the standard',
 'One member of a group kept the five numbers for every field for three seasons. Others asked why.

 Within two years most of the group had adopted the same one-page format, and the group used the pooled data to negotiate input prices in bulk.

 The data became a bargaining asset.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 17, 'Worked six-month cash flow',
 'Opening 7,000. M1: out 8,000 land prep, closing -1,000. M2: out 9,000 inputs, closing -10,000. M3: out 4,000 weeding, closing -14,000. M4: in 40,000, closing 26,000. M5: in 9,000, closing 35,000. M6: out 2,000, closing 33,000.

 Check: 7 - 8 - 9 - 4 + 40 + 9 - 2 = 33.

 With records, month 6 spending can be compared with the same month last season, which is how seasonal patterns become visible.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 18, 'Regional variation notes',
 'Highlands: long season, so two or three check points in the log are useful.

 Semi-arid: record rainfall dates alongside field operations.

 Lake basin: two logs per year, one per season.

 Coastal: record drying conditions, because they drive losses.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 19, 'Worksheet',
 'Start a seasonal log today. Write the five numbers, set a weekly recording time, and note one decision you will make from this data at the end of the season.'),
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 20, 'Mastery checklist',
 'I record the five numbers per field. I write dates, not just amounts. I compare budget with actual. I have decision rules from my own data. My records have changed at least one decision.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 'fao2019loss', 'The State of Food and Agriculture 2019: Moving forward on food loss and waste reduction', 'FAO', 2019, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/ca6030en/ca6030en.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 9), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 10), 'oecd_fao2023', 'OECD-FAO Agricultural Outlook 2023-2032', 'OECD and FAO', 2023, 'OECD Publishing', 'https://www.oecd.org/agriculture/outlook/');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 11), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 6 AND order_num = 12), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
