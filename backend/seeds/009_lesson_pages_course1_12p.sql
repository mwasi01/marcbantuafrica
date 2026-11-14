-- ============================================================
-- SEED 009 — Course 1: pages 8-12 for every lesson (12 pages/lesson)
-- ============================================================
-- Batch 3. Each lesson gains:
--   8   A case study with numbers
--   9   Regional reference figures (indicative, not precise statistics)
--   10  A deeper dive on one hard part of the topic
--   11  Glossary of the lesson key terms
--   12  Self-assessment with an answer key
--
-- Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
-- Figures marked "indicative" are teaching ranges for comparison, not
-- survey estimates. Always check current county extension data.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/009_lesson_pages_course1_12p.sql

-- ------------------------------------------------------------
-- Lesson 1 — Why Most Farms Struggle
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 8, 'Case study: two brothers in Kiambu',
 'Two brothers inherited one acre each from the same plot. Peter planted in the first week of the rains, used certified seed at the recommended spacing, applied two bags of fertiliser and weeded twice. John planted three weeks later with saved seed broadcast by hand, applied one bag and weeded once when labour was free.

 Peter harvested 2,850 kg. John harvested 1,400 kg. At KES 45 per kg the difference is 65,250 in one season, on identical land and rainfall.

 John worked no less hard. His constraint was timing and method, not effort. Both brothers now keep the same record sheet, which is how the family discovered that the gap had existed for three seasons without anyone naming it.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 9, 'Indicative reference figures',
 'Maize, rain-fed smallholder, Kenya highlands. Yields: poor management 1.0 to 1.5 t per ha, typical 2.0 to 3.0, well managed 4.0 to 6.0.

 Farm-gate price: KES 30 to 55 per kg depending on season and county. Labour: KES 350 to 500 per person-day. One bag of fertiliser: KES 3,500 to 4,200 per 50 kg.

 Conversion: 1 bag of maize is 90 kg. 1 acre is 0.4047 hectares. 1 hectare is about 2.47 acres.

 These are teaching ranges for comparison, not survey estimates. Your county extension office publishes the current figures, and your own records outrank both.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 10, 'Going deeper: the decision calendar',
 'The five costly failures are all timing failures, so the management tool is a calendar of decisions rather than a list of tasks.

 Six weeks before the rains: choose variety and book seed. Four weeks: arrange land preparation and confirm the contractor. Three weeks: buy fertiliser and store it dry. Two weeks: agree labour for planting and first weeding. Week zero: plant within the window. Week three to four: first weeding before the critical period. Week six: top dress. Week ten: plan harvest labour and bags. Week twelve: prepare and treat the store.

 Written with names and dates, this calendar prevents more loss than any single input.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 11, 'Glossary',
 'Yield gap: the difference between what a field could produce with good management and what it actually produces.

 Attainable yield: the yield reached on comparable land with available practices, not the theoretical maximum.

 Plant population: the number of plants per unit area after germination. Thin stands cannot be corrected later.

 Post-harvest loss: grain lost between harvest and consumption through spillage, pests, moisture and transport.

 Timeliness: doing an operation inside its window. The window is the management variable that costs the least to fix.

 Gross margin: revenue minus variable costs, used to compare enterprises.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 12, 'Self-assessment',
 '1. Name the five management failures that cost the most. 2. Why is late planting a management problem rather than a technology problem? 3. Convert 1,400 kg of maize into 90 kg bags. 4. In the Kiambu case, what fraction of Peter yield did John achieve? 5. Write one dated action from the decision calendar for your next season.

 Answer key: 1. Late planting, thin stands, missing or mistimed fertiliser, late weeding, post-harvest loss. 2. The inputs existed; the timing was chosen badly. 3. 1,400 divided by 90 is about 15.6 bags. 4. About 49 percent. 5. Any single action with a real date and a named person is correct.');

-- ------------------------------------------------------------
-- Lesson 2 — Treating Your Farm as a Business
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 8, 'Case study: the Kisumu dairy that could not see its costs',
 'A farmer with two Friesian crosses received about KES 38,000 monthly from milk and believed the farm was profitable because money was always arriving. Household spending came from the same wallet.

 After separating farm and household wallets and paying a stated owner salary of 12,000, three months of records showed feed at 44 percent of milk income and transport at 9 percent. Together they exceeded half of revenue.

 The corrective action was not more cows. It was reformulating feed with the local agrovet and consolidating milk collection to one buyer, which moved feed to 36 percent and transport to 5 percent. The farm became profitable without producing more.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 9, 'Indicative cost shares, small dairy',
 'Feed: 50 to 60 percent of milk revenue. Labour: 10 to 15. Veterinary and AI: 5 to 8. Transport and cooling: 5 to 10. Depreciation of shed and equipment: 3 to 5.

 Note that feed alone can exceed half of revenue, so a 10 percent error in feed formulation is worth more than a 10 percent price negotiation.

 These ranges vary widely with breed, feeding system and distance to market. Treat them as places to look, then measure your own.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 10, 'Going deeper: what an owner salary fixes',
 'When the owner takes nothing formally, three distortions appear. The enterprise looks more profitable than it is. Household shocks are funded by raiding working capital. And there is no disciplined limit on drawings.

 Setting a salary creates a tested claim on the business, exactly like rent or wages. If the farm cannot pay it in a normal month, the business is not yet supporting the household and you know it early rather than discovering it at a school-fees deadline.

 Start with the household minimum monthly need, divide by expected monthly farm surplus, and adjust once you have three months of records.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 11, 'Glossary',
 'Drawings: money the owner takes out of the business for personal use.

 Opportunity cost: the value of the next best use of a resource, such as family labour.

 Working capital: the money tied up in inputs, stock and receivables before sales arrive.

 Owner equity: what the business owns minus what it owes.

 Solvency: the ability to cover all debts if assets were sold.

 Enterprise: one production activity, such as maize, milk or eggs, costed separately.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 12, 'Self-assessment',
 '1. Why does mixing household and farm money hide the truth? 2. In the Kisumu case, what two costs exceeded half of milk revenue? 3. What happens to apparent profit when family labour is unpriced? 4. State one rule for setting an owner salary. 5. Write your own drawings figure for last month.

 Answer key: 1. Because farm capital and household consumption become indistinguishable. 2. Feed and transport. 3. It is overstated. 4. Base it on the household minimum need and only pay it if the farm surplus supports it. 5. Any honest figure, including zero, is a valid starting point.');

-- ------------------------------------------------------------
-- Lesson 3 — Understanding Your Costs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 8, 'Case study: cost per kilogram in Nakuru',
 'A farmer budgeted KES 29,400 of variable cost per acre of maize on two acres. In a good year the field yielded 2,700 kg per acre, so cost per kg was about 10.90.

 The following season the same inputs were applied but planting slipped and the yield fell to 1,600 kg per acre. Cost per kg rose to 18.38, a 69 percent increase, with no change in any input price.

 The lesson is that the farmer did not become a worse buyer; the farm became a worse producer. Comparing totals hides this. Cost per kilogram exposes it in one number.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 9, 'Indicative cost lines, one acre of maize',
 'Land preparation: 3,500 to 5,000. Seed: 1,800 to 2,600. Fertiliser: 9,000 to 13,000. Herbicide and sprays: 1,500 to 3,000. Weeding labour: 4,000 to 7,000. Harvest labour: 2,500 to 4,000. Transport: 1,200 to 2,500. Bags and twine: 600 to 1,200.

 Total variable cost therefore commonly falls between 25,000 and 35,000 per acre in the highlands.

 Ranges are wide because labour and transport vary by location. Use them to check that nothing major is missing from your own sheet.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 10, 'Going deeper: depreciation and interest, the two forgotten lines',
 'Depreciation spreads the cost of an asset over the seasons that benefit from it. A sprayer costing 18,000 and lasting six seasons costs 3,000 per season, or 1,500 per acre if it serves two acres. The cash left the farm in year one, but the cost belongs to all six.

 Interest on input credit is a cost of timing. Borrowing 20,000 for four months at 24 percent annual interest costs about 1,600. That is a real cost per acre, and it usually exceeds the discount gained by buying early.

 Both lines are invisible to a cash-only record. Both change the ranking between enterprises.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 11, 'Glossary',
 'Variable cost: changes with the level of production, such as seed and fertiliser.

 Fixed cost: does not change within the season, such as rent and depreciation.

 Direct cost: can be traced to one enterprise, such as feed for dairy cows.

 Indirect cost: shared across enterprises, such as a store or a vehicle.

 Depreciation: the annual share of an asset cost consumed by use.

 Shrinkage: loss of quantity or quality in storage and handling.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 12, 'Self-assessment',
 '1. Give two costs that are real but invisible in a cash-only record. 2. If variable cost is 29,400 and yield is 1,600 kg, what is cost per kg? 3. Why does raising yield cut cost per kilogram? 4. Compute depreciation on a 18,000 sprayer lasting six seasons. 5. Name the cost line most often missing from smallholder sheets.

 Answer key: 1. Family labour and depreciation, also interest and shrinkage. 2. About 18.38. 3. The same fixed and semi-fixed spend is spread over more kilograms. 4. 3,000 per season. 5. Transport is the most commonly omitted cash cost; depreciation the most commonly omitted non-cash cost.');

-- ------------------------------------------------------------
-- Lesson 4 — Introduction to Farm Records
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 8, 'Case study: Machakos, four registers in one exercise book',
 'A farmer in Machakos kept receipts in a shoe box, sales in her head and labour payments on her phone. A lender asked for three months of figures and she could not produce them.

 She moved to one exercise book divided into four sections: crop, livestock, cash, labour. Each entry had a date, an item, a quantity and an amount. It took about six minutes a day.

 Three months later the same lender accepted the book as evidence of repayment capacity, because the cash section showed consistent monthly surplus. Nothing about her farming changed. What changed was that the business became legible.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 9, 'Indicative minimum fields',
 'Crop register: date, plot, activity, input and quantity, cost. Livestock register: date, animal, event, cost or yield. Cash register: date, direction, category, amount, method. Labour register: date, person, days, rate, total.

 That is 4 to 5 fields per line, not 15. The smaller the form, the more likely it survives the season.

 Units must be fixed in advance: kilograms, litres, bags of 90 kg, and hectares or acres. Record the unit implicitly by always using the same one.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 10, 'Going deeper: conversions that protect your numbers',
 'Most record errors are unit errors. One bag of maize is 90 kg. One acre is 0.4047 ha, so 1 ha is about 2.47 acres. A 50 kg bag of fertiliser is 0.05 tonnes.

 Write the conversion table on the first page of the book and use only those units. When someone quotes a debe or a gorogoro, convert it once and record the kilogram figure.

 Consistent units are what make later comparison possible, including comparison with a lender, a buyer or your own previous season.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 11, 'Glossary',
 'Register: one book or section for one type of record.

 Ledger: a list of transactions in date order with running totals.

 Cash basis: recording money when it moves.

 Accrual basis: recording revenue and costs when they are earned or incurred.

 Reconciliation: checking two records against each other, such as milk delivered against milk paid for.

 Audit trail: the ability to trace any figure back to its source document.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 12, 'Self-assessment',
 '1. State the four minimum fields per entry. 2. Convert 3,600 kg of maize to 90 kg bags. 3. Why is a smaller form more likely to succeed? 4. What is the difference between cash and accrual records? 5. Write the date of your next monthly review.

 Answer key: 1. Date, item, quantity, amount. 2. 40 bags. 3. Because the daily burden determines whether it survives week three. 4. Cash records money movement; accrual records obligations as they arise. 5. Any real date in the next 31 days.');

-- ------------------------------------------------------------
-- Lesson 5 — Planning Your Season
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 8, 'Case study: three weeks in Meru',
 'A Meru farmer planned to plant on the first reliable rain but had not booked land preparation. The tractor arrived three weeks late. Everything else proceeded as planned.

 The field yielded 2,050 kg against 2,700 kg in the previous season with the same seed and fertiliser. The cost of the delay was about 650 kg, worth roughly 29,000 at KES 45.

 The land preparation saving from not booking early was under 2,000. The planning decision cost more than ten times what it saved.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 9, 'Indicative timing effect',
 'Planting within the first week of the window: yield index 100. Second week: 92 to 96. Third week: 80 to 88. Fourth week and later: 65 to 78.

 These indices summarise the general pattern for rain-fed maize in East Africa and vary with variety maturity and rainfall distribution. Short-maturing varieties lose less from delay than long-maturing ones.

 Use the index as a planning argument, not as a precise forecast. Your own two or three seasons of records will beat it.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 10, 'Going deeper: planning for a dry spell, not an average year',
 'An average rainfall figure describes no actual season. What matters within the season is the length of dry spells at flowering, when yield is most sensitive.

 Two cheap responses exist. First, stagger planting across two or three dates so no single dry spell hits the whole farm. Second, keep a short-maturing variety for the later planting.

 Both reduce the worst case at a small cost in average yield. That trade is deliberate, and it belongs in the plan (IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 11, 'Glossary',
 'Onset: the start of reliable rains for planting.

 Dry spell: a period without effective rainfall inside the season.

 Short-maturing variety: a variety that reaches harvest in fewer days.

 Staggered planting: splitting planting across several dates to spread risk.

 Land preparation: tillage and seedbed work before planting.

 Contingency: a pre-decided response if the plan fails.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 12, 'Self-assessment',
 '1. In the Meru case, how much did the delay cost compared with the saving? 2. Why does an average rainfall figure mislead? 3. Name two responses to dry-spell risk. 4. Which variety type loses less from late planting? 5. Write your planting window and the land preparation deadline.

 Answer key: 1. About 29,000 cost against under 2,000 saved. 2. It describes no real season and hides within-season dry spells. 3. Staggered planting and short-maturing varieties. 4. Short-maturing. 5. Any specific date range with a deadline.');

-- ------------------------------------------------------------
-- Lesson 6 — Enterprise Budgets
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 8, 'Case study: a Bungoma budget that stopped a bad planting',
 'A farmer in Bungoma planned two acres of maize and one acre of tomatoes. The maize budget showed a net margin of about 79,000 per acre at KES 45.

 The tomato budget, using his own three-season records, showed revenue of 180,000 against variable costs of 95,000 and transport of 25,000, leaving 60,000 before fixed costs, with a worst season of 5,000.

 He planted two acres of maize and half an acre of tomatoes, not one. The budget did not predict the season; it sized the risk he was willing to carry.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 9, 'Indicative budget blocks',
 'Revenue: quantity times price, in the unit you sell. Variable costs: everything that scales. Gross margin: revenue minus variable. Fixed and overhead: rent, depreciation, interest, administration. Net margin: gross margin minus fixed.

 For a one-acre maize budget in the highlands, revenue commonly falls between 90,000 and 160,000, variable cost between 25,000 and 35,000, and net margin between 50,000 and 110,000 depending on yield and price.

 Check that each block uses one unit throughout.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 10, 'Going deeper: sensitivity in three moves',
 'Move one: lower price by 20 percent and recompute. Move two: lower yield by 20 percent. Move three: raise the largest variable cost by a third.

 A budget that stays positive under all three is robust. One that fails under any of them has told you exactly which risk to manage, and that is more useful than a single optimistic number.

 Record the three dependency figures and check them during the season.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 11, 'Glossary',
 'Enterprise budget: costs and returns for one activity on one unit of land.

 Gross margin: revenue minus variable costs.

 Net margin: gross margin minus fixed and overhead costs.

 Overhead: costs shared across the whole farm.

 Unit cost: cost divided by the unit that earns money.

 Sensitivity: how much the result changes when one assumption changes.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 12, 'Self-assessment',
 '1. Which block uses fixed and overhead costs? 2. What is the result of the Bungoma budget decision? 3. Name the three sensitivity moves. 4. Why must units be consistent? 5. Compute gross margin for revenue 121,500 and variable cost 29,400.

 Answer key: 1. The fourth block, leading to net margin. 2. He reduced tomato area from one acre to half an acre. 3. Price down 20, yield down 20, largest cost up a third. 4. Mixed units change the arithmetic by whole orders of magnitude. 5. 92,100.');

-- ------------------------------------------------------------
-- Lesson 7 — Cash Flow Basics
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 8, 'Case study: Kakamega, the week six gap',
 'A two-acre farm with maize and two cows started the season with 15,000. Inputs and land preparation took 18,000 in the first three weeks, and the balance went negative.

 Weeding at week five cost 6,000 and the household drawing was 12,000 monthly. By week six the gap reached about 21,000. Milk income resumed strongly in week seven and the balance recovered by week eleven.

 The farm was profitable for the season and nearly failed in week six. Knowing the date and the amount let the farmer arrange a 25,000 input loan in advance instead of selling maize early.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 9, 'Indicative 13-week shape',
 'Weeks 1 to 3: cash out for land preparation, seed and fertiliser; balance falls sharply. Weeks 4 to 6: weeding labour and household drawings; balance lowest. Weeks 7 to 10: milk or early harvest income begins; balance recovers. Weeks 11 to 13: harvest sales; balance peaks.

 The shape matters more than the exact numbers. Almost every small farm has one lowest week, and it is usually around weeks 4 to 6 for a cereal season.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 10, 'Going deeper: the storage decision as arithmetic',
 'Holding maize for a price rise is a financing decision. Suppose the price is 38 at harvest and 48 in four months. Holding one tonne gains 10,000.

 Against that: storage loss of 3 to 5 percent is 3,000 to 5,000 at the later price; the money tied up could have repaid input credit at 24 percent annual interest, about 3,000 over four months; and the household needs cash now.

 If the household must borrow at a high rate to bridge, selling at harvest is rational. The arithmetic, not the price comparison alone, decides.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 11, 'Glossary',
 'Liquidity: the ability to meet payments as they fall due.

 Working capital: funds tied up in inputs, stock and receivables.

 Bridging finance: short-term credit used to cross a cash gap.

 Reserve: cash set aside for one month of fixed costs.

 Seasonality: the pattern of income and costs across the year.

 Distress sale: selling early at a low price because cash is needed.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 12, 'Self-assessment',
 '1. How can a profitable farm fail? 2. In the Kakamega case, what was the size and timing of the gap? 3. Name two costs of holding maize. 4. When is selling at harvest rational? 5. Write your own likely lowest week.

 Answer key: 1. Income arrives after obligations fall due. 2. About 21,000 in week six. 3. Storage loss and the interest or opportunity cost of the money. 4. When bridging cash would cost more than the expected price gain. 5. Any week based on your own expected flows.');

-- ------------------------------------------------------------
-- Lesson 8 — Break-Even Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 8, 'Case study: Trans Nzoia, three prices one season',
 'A farmer with fixed costs of 12,900 and variable costs of 10.90 per kg computed break-even at three prices before planting: 378 kg at 45, 476 kg at 38, and 675 kg at 30.

 Expected yield was 2,700 kg, so the enterprise cleared break-even even in the pessimistic case by a factor of four. That knowledge changed behaviour: he planted the full acre instead of half, and used the remaining cash for a second enterprise.

 The same arithmetic on a perishable horticultural crop with high variable costs would have shown a much thinner margin of safety, and a different decision.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 9, 'Indicative break-even, one acre maize',
 'Fixed costs 12,900. Variable cost per kg about 10.90 at a 2,700 kg yield.

 Price 30: contribution 19.10, break-even about 675 kg. Price 38: contribution 27.10, break-even about 476 kg. Price 45: contribution 34.10, break-even about 378 kg. Price 55: contribution 44.10, break-even about 293 kg.

 Margin of safety is expected yield minus break-even, expressed as a percentage of expected yield. At price 30 that is about 75 percent; at 45, about 86 percent.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 10, 'Going deeper: break-even with two products',
 'A farm selling milk and maize has two contribution margins. Break-even for the whole farm is fixed costs divided by the blended contribution margin per unit of the sales mix.

 If half of revenue comes from milk at 30 per litre contribution and half from maize at 34 per kg, the blended margin is about 32. With fixed costs of 120,000, the farm must generate about 3,750 units of blended output.

 Change the mix and break-even moves. That is why enterprise mix decisions change risk as well as profit.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 11, 'Glossary',
 'Contribution margin: price minus variable cost per unit.

 Break-even: output where contribution equals fixed costs.

 Margin of safety: expected output minus break-even, as a share of expected output.

 Sensitivity: how break-even moves when price or cost changes.

 Sales mix: the proportion of revenue from each enterprise.

 Blended margin: the weighted average contribution margin across the mix.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 12, 'Self-assessment',
 '1. Compute break-even at price 30 with fixed costs 12,900 and variable cost 10.90 per kg. 2. What does a margin of safety of 75 percent mean? 3. Why does break-even rise when price falls? 4. How does enterprise mix change break-even? 5. State the break-even for your main enterprise at last season price.

 Answer key: 1. About 675 kg. 2. Yield could fall 75 percent before the enterprise loses money. 3. Contribution per unit falls, so more units are needed to cover fixed costs. 4. It changes the blended contribution margin. 5. Any figure derived from your own costs.');

-- ------------------------------------------------------------
-- Lesson 9 — Marginal Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 8, 'Case study: Uasin Gishu, four strips',
 'A farmer tested four fertiliser rates on strips of one acre each: zero, one, two and three bags. Yields were 1,500, 2,000, 2,400 and 2,650 kg. At KES 45 per kg the added revenue per bag was 22,500, then 18,000, then 11,250, against a cost of 3,800 each.

 All three bags paid. A fourth bag, tested the next season, added only 100 kg, worth 4,500, barely above its cost.

 The following season he applied three bags and moved the money for the fourth to a second acre, where the response was higher.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 9, 'Indicative response curve',
 'Bags per acre: 0, 1, 2, 3, 4. Indicative yield in kg: 1,500, 2,000, 2,400, 2,650, 2,750.

 Added revenue per bag at KES 45: 22,500, 18,000, 11,250, 4,500. Cost per bag: about 3,800.

 The response flattens with each bag. Where it flattens depends on soil, rainfall and the rest of the management package, which is exactly why the curve must be measured locally rather than assumed.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 10, 'Going deeper: why response varies so much',
 'Fertiliser response depends on soil organic matter, previous cropping, pH, moisture and timing. A plot that has been continuously cropped without organic matter responds differently from one with manure or a legume rotation.

 Long-term trials across the region show wide variation between sites and seasons, with some sites barely responding to mineral fertiliser alone.

 The practical conclusion is that the bundle matters: organic matter, timely weeding and improved seed change the shape of the response curve, not just its level.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 11, 'Glossary',
 'Marginal: the change in output from one more unit of input.

 Diminishing returns: each additional unit adds less than the one before.

 Response curve: the relationship between input rate and yield.

 Sunk cost: money already spent that cannot be recovered.

 Site-specific: fitted to one soil and climate rather than general.

 Blanket recommendation: one rate applied to a whole region regardless of variation.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 12, 'Self-assessment',
 '1. Define marginal return in one sentence. 2. In the Uasin Gishu case, which bag paid least? 3. Why can a fourth bag lose money in a dry year? 4. Name two factors that change the response curve. 5. Write the input whose marginal return you most doubt.

 Answer key: 1. The added output or revenue from one more unit of input. 2. The fourth, at about 700 before extra costs. 3. Because added yield depends on moisture and may not cover the bag cost. 4. Soil organic matter and rainfall, also pH and timing. 5. Any input you have not tested is a valid answer.');

-- ------------------------------------------------------------
-- Lesson 10 — Risk Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 8, 'Case study: Kilifi, one crop and one drought',
 'A farmer in Kilifi grew two acres of maize and depended on it entirely. A failed long rains season cut the harvest by 70 percent, and with no reserve the family sold two goats to cover school fees.

 The next season she kept one acre of maize, added one acre of drought-tolerant sorghum and two goats, and set aside 10,000 as a reserve.

 When the following season was again poor, the sorghum and goats covered the household, and the reserve funded replanting. Income was lower in a good year than before. It was also never again catastrophic.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 9, 'Indicative risk responses',
 'Production risk: diversify varieties and planting dates. Price risk: stagger sales and secure a buyer. Financial risk: keep a reserve and avoid short-term credit for long-term assets. Institutional risk: know your land tenure and keep documents safe. Personal risk: train a second person to run the farm.

 Rank each by likelihood times impact, then choose the two cheapest responses. A response you cannot execute in a bad week is not a plan.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 10, 'Going deeper: insurance and basis risk',
 'Index insurance pays when a measured trigger is crossed, such as rainfall below a threshold at a named weather station. This removes the cost of assessing individual losses, which is why it became feasible for smallholders.

 The weakness is basis risk: the index may not move the way your plot did. A farmer 20 km from the station can suffer a loss the index does not register.

 Before buying, ask what the trigger is, where it is measured, how payouts have behaved, and what reserve you could hold instead for the same premium.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 11, 'Glossary',
 'Risk: the chance of an outcome different from the plan.

 Variance: how widely outcomes spread around the average.

 Diversification: spreading income across enterprises that fail differently.

 Basis risk: the mismatch between an insurance index and actual loss.

 Index insurance: cover triggered by a measured variable rather than assessed loss.

 Resilience: the ability to absorb a shock without permanent loss.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 12, 'Self-assessment',
 '1. Name the five risk families. 2. In the Kilifi case, what two changes reduced risk? 3. What is basis risk? 4. Why is a reserve a management tool rather than idle cash? 5. Write your top risk and one response with a date.

 Answer key: 1. Production, price, finance, institutional, personal. 2. Diversification into sorghum and goats, plus a cash reserve. 3. The index paying differently from the actual loss. 4. It converts a shock into a manageable event and prevents distress sales. 5. Any risk with a concrete response and date.');

-- ------------------------------------------------------------
-- Lesson 11 — Using Data to Decide
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 8, 'Case study: Embu, three seasons of beans and maize',
 'A farmer compared maize and beans over three seasons using records rather than memory. Maize gross margins were 92,100, 61,000 and 78,000, averaging 77,033 with a range of 31,000. Beans were 58,000, 54,000 and 60,000, averaging 57,333 with a range of 6,000.

 Maize won on average by about 20,000, but its worst season was barely better than the best beans season, and it needed more cash up front.

 Because the figures were written down, the decision became explicit: plant maize where cash allows, beans where it does not.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 9, 'Indicative three-season table',
 'Maize margins: 92,100; 61,000; 78,000. Mean 77,033. Range 31,100.

 Beans margins: 58,000; 54,000; 60,000. Mean 57,333. Range 6,000.

 Notice the mean favours maize and the range favours beans. Which matters more depends on the cash you can risk, not on the mean alone.

 This is why a single number is a poor summary of three seasons, and why range belongs beside average in every comparison.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 10, 'Going deeper: how many seasons are enough',
 'One season is an anecdote. Two show a direction. Three begin to show a range, which is the minimum for a risk-aware decision.

 With three seasons you can state a worst case that actually happened rather than an imagined one. With five, patterns by rainfall or price become visible.

 The practical rule: never make a structural decision, such as buying equipment or dropping an enterprise, on fewer than three seasons of your own records.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 11, 'Glossary',
 'Mean: the arithmetic average.

 Range: the highest minus the lowest observation.

 Decision log: a written record of a decision, the options, the figures used and the outcome.

 Sunk cost: money already spent that should not affect the next choice.

 Sample: the observations you have, from which you generalise.

 Structural decision: one that changes the farm for more than one season.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 12, 'Self-assessment',
 '1. Compute the range for the maize margins given. 2. Why is the mean an incomplete summary? 3. How many seasons before a structural decision? 4. What goes in a decision log? 5. State one decision you will log this month.

 Answer key: 1. 31,100. 2. It hides how far outcomes spread. 3. At least three. 4. Date, decision, options, figures used, choice and later outcome. 5. Any real pending decision.');

-- ------------------------------------------------------------
-- Lesson 12 — Your Farm Business Plan
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 8, 'Case study: Nyeri, two pages that got a loan',
 'A Nyeri farmer applied for 150,000 for a dairy shed and two heifers. Her first application was rejected: it described her plans but contained no figures.

 She rebuilt it as two pages. Position: two acres, two cows, no debt, last season net margin 79,000. Goals: net margin 120,000, milk from 12 to 16 litres per cow. Enterprise plan with yields and prices. A monthly cash flow showing a 21,000 gap in month three. Risks and responses. Review dates.

 The second application was approved, not because the plan was longer but because repayment capacity was visible.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 9, 'Indicative plan contents',
 'Section 1 current position: land, enterprises, assets, debts, last season results. Section 2 goals: numbers and dates. Section 3 enterprise plans: area, inputs, yield, price. Section 4 monthly cash flow. Section 5 risks and responses. Section 6 measurement: which records, reviewed how often.

 Two pages is enough. If it runs to ten, the plan is being written for someone else.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 10, 'Going deeper: review, do not rewrite',
 'Four review points per year: planting, mid-season, harvest and season end. At each, write one line on what changed and why, then adjust the remaining months.

 Rewriting from scratch each season discards the evidence of what you assumed. Reviewing keeps a record of your forecasting accuracy, which is the skill the plan is really training.

 After three years the plan file becomes the most useful document on the farm, because it contains both intentions and outcomes.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 11, 'Glossary',
 'Business plan: a written statement of direction, numbers, risks and review.

 Cash flow forecast: expected money in and out by period.

 Goal: a measurable target with a date.

 Key performance indicator: the few numbers you track to judge progress.

 Review cadence: the fixed dates on which the plan is examined.

 Scenario: one version of the future used to test the plan.'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 12, 'Self-assessment',
 '1. Why was the first Nyeri application rejected? 2. Name the six sections. 3. How long should a smallholder plan be? 4. What are the four review points? 5. Write your own goal in numbers with a date.

 Answer key: 1. It contained no figures on repayment capacity. 2. Position, goals, enterprise plans, cash flow, risks, measurement. 3. About two pages. 4. Planting, mid-season, harvest, season end. 5. Any measurable target with a date.');
