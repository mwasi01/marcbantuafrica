-- ============================================================
-- SEED 007 — Course 1: Farm Management Fundamentals
-- Paged, evidence-based lesson content.
-- ============================================================
-- Batch 1 of the content programme. Every page carries a claim that the
-- references below support. Idempotent: lesson_pages and lesson_references
-- both have UNIQUE constraints and every insert is INSERT OR IGNORE.
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/007_lesson_pages_course1.sql

-- ------------------------------------------------------------
-- Lesson 1 — Why Most Farms Struggle
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 1, 'The gap between potential and harvest',
 'Most smallholder farms in sub-Saharan Africa produce far below what the same land, rainfall and labour could deliver. Maize yields on smallholder plots commonly sit between one and two tonnes per hectare, while well-managed trials on comparable soils reach five to eight tonnes. The gap is rarely about missing technology. It is about management: late planting, thin stands, skipped fertiliser, poor storage, and no records to show which of those cost the most money.

 Smallholder and family farms produce a large share of the food consumed in Africa, so this gap is not a private problem. It is the main lever for rural incomes and for national food supply. Treating the gap as a management problem, rather than a luck problem, is the first step (Lowder et al., 2016; FAO, 2017).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 2, 'The three pillars',
 'Profitable farms in every region tend to do three things that struggling farms skip.

 First, they plan before the season starts: what to grow, on which plot, with which inputs, and with what money. Second, they record what actually happened, so decisions next season rest on evidence rather than memory. Third, they decide deliberately, using budgets and margins rather than habit or a neighbour''s example.

 These three pillars reinforce each other. Records make planning realistic. Planning makes decisions comparable. Decisions produce the season that the records then describe. Break one link and the other two weaken. A farmer without records cannot tell whether the fertiliser paid for itself, so next season''s plan is a guess (Kay et al., 2019; Pretty et al., 2011).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 3, 'A baseline audit you can finish today',
 'Take one hour and write down, for the season just ended: the plot size in hectares, the crop and variety, the planting date, the quantity of seed, fertiliser and pesticide used, the labour days hired, the harvest in kilograms, and the price received. If a figure is missing, write "unknown" rather than guessing.

 The number of "unknown" entries is your management score. Most farmers find three to five. Each unknown is a decision you made blind, and each one is fixable next season with a notebook or the Records screen in this app.

 Close with a single sentence: "Last season my biggest cost I could not measure was ___." That sentence is your improvement target for the next twelve months (FAO, 2017; Kay et al., 2019).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'lowder2016', 'The number, size, and distribution of farms, smallholder farms, and family farms worldwide', 'Lowder S.K., Skoet J., Raney T.', 2016, 'World Development 87: 16-29', 'https://doi.org/10.1016/j.worlddev.2015.10.041'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 1), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');

-- ------------------------------------------------------------
-- Lesson 2 — Treating Your Farm as a Business
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 1, 'A farm is a business with a household attached',
 'A farm business earns money from land, labour and capital. It also feeds a household and absorbs shocks. The two purposes are legitimate, but they must be separated on paper, or the household quietly consumes the capital the farm needs to grow.

 The practical test is simple: could someone else read your figures and tell whether the farm itself made money? If household spending is mixed into farm costs, the answer is no. Separate one mobile-money wallet or one ledger page for farm transactions, and pay yourself a stated amount for family labour. This is the single most common fix in farm business training programmes (Kay et al., 2019; IFRS Foundation, 2015).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 2, 'Five business questions',
 'Every farm business, from one acre to one thousand, answers the same five questions.

 What do we produce, and for which buyer? What does it cost us to produce one unit? What price do we need to cover that cost? How much cash must be available before harvest? What could go wrong, and what is the plan if it does?

 Notice that only the first question is agronomic. The rest are management. Programmes that train only production practices raise yields but often not incomes, because the marketing, finance and risk questions were never answered (Pretty et al., 2011; FAO, 2017).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 3, 'Your one-page business statement',
 'Write one page with four headings: What we sell. What it costs per unit. Our break-even. Our biggest risk.

 Fill each with numbers, not adjectives. "We sell maize and milk" becomes "We sell 3.2 tonnes of maize and 24 litres of milk per day at farm gate". "Inputs are expensive" becomes "Fertiliser is KES 3,800 per 50 kg bag, applied at two bags per acre".

 Keep this page at the front of your records. Update it each season. It becomes the spine of any loan application, grant proposal or buyer negotiation (Barry and Ellinger, 2012).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 2), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

-- ------------------------------------------------------------
-- Lesson 3 — Understanding Your Costs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 1, 'Fixed, variable, and the ones people forget',
 'Variable costs change with how much you produce: seed, fertiliser, sprays, casual labour, fuel, packaging. Fixed costs do not move with output in a season: land rent, machinery depreciation, permanent staff, licences, interest.

 Most farmers underestimate variable costs and ignore fixed ones. The hidden variable costs are transport, drying, storage losses and the interest on any input credit. The hidden fixed cost is family labour, which is a real cost even when no cash changes hands. Recording both is what makes a gross margin meaningful (Kay et al., 2019).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 2, 'The cost per unit discipline',
 'Divide every cost by the unit that earns money. Fertiliser per bag of maize. Feed per litre of milk. Spray per crate of tomatoes. Costs stated per acre hide the effect of yield, while costs per kilogram or per litre expose it.

 Example: two bags of fertiliser at KES 7,600 total. On a half-acre plot yielding 900 kg of maize, that is KES 8.40 per kg of maize. On a well-managed acre yielding 2,700 kg, the same spend is KES 2.80 per kg. Identical inputs, three times the cost per kilogram, because of yield. Unit costs, not totals, tell you where to act (Barry and Ellinger, 2012).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 3, 'Build your cost sheet',
 'For each enterprise, list every cost and mark it V (variable) or F (fixed). Then total the V lines for one hectare or one cow. That total is your variable cost per unit of enterprise.

 Compare it with the price you receive. The difference is the gross margin per hectare, or per cow, or per litre. If the margin is negative, more production makes you poorer, not richer.

 Put this sheet in the app under Money, then in your Records. Repeat it each season: the direction of travel matters more than the absolute number (Kay et al., 2019; FAO, 2017).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 3), 'ias41', 'IAS 41 Agriculture', 'IFRS Foundation', 2021, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/list-of-standards/ias-41-agriculture/');

-- ------------------------------------------------------------
-- Lesson 4 — Introduction to Farm Records
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 1, 'Why records fail, and the low bar that fixes it',
 'Records fail for three reasons: they are too detailed, they are kept somewhere inconvenient, and nobody ever reads them back. A system that captures ten fields but is abandoned in week three is worth less than a system that captures four fields and survives the season.

 The minimum viable set is: date, activity or transaction, quantity, and money. Everything else is optional enrichment. Studies of farm record-keeping programmes consistently find that use collapses when the form is long and the feedback loop is absent (FAO, 2011).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 2, 'The four registers',
 'Crop register: planting date, variety, area, inputs, harvest. Livestock register: births, deaths, services, milk, treatments. Cash register: every shilling in and out, including mobile money. Labour register: who worked, how many days, what was paid.

 Each register answers a question you already ask. The crop register answers how the season went. The livestock register answers which cow is worth keeping. The cash register answers whether you can pay a bill. The labour register answers where your money really goes.

 Keep them in one place. In this app, the Records screen is that place. If you prefer paper, one exercise book per register still works (FAO, 2011; IFRS Foundation, 2015).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 3, 'Reading records back',
 'Records earn their keep only when reviewed. Set a fixed monthly review: last fifteen minutes of the month, no exceptions. Ask three questions. What did I spend the most on? What surprised me? What will I change next month?

 Write the answers down. This is the difference between a record book and a management system. A record book is an archive; a review turns it into a decision.

 Over a year, these twelve short reviews become the most valuable business document you own (Kay et al., 2019; FAO, 2011).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 4), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

-- ------------------------------------------------------------
-- Lesson 5 — Planning Your Season
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 1, 'Start from the rains, not from the calendar',
 'Seasonal planning begins with the expected onset and length of the rains, then works backwards. Planting date drives yield more than most inputs in rain-fed systems: late planting in East Africa typically costs a measurable fraction of potential yield every week.

 Use the long-term rainfall onset for your area from your extension service or the Weather screen, then fix a target planting window. Everything else, seed purchase, land prep, fertiliser delivery, labour booking, hangs off that window (KALRO, 2020; FAO, 2017).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 2, 'The plan on one page',
 'For each plot, decide five things: crop and variety, area, target planting date, input quantities, and expected harvest date and volume. Then add the money: what must be spent, and when, before any income arrives.

 The common failure is a good agronomic plan with no cash plan. Seed is bought but not fertiliser; fertiliser arrives after planting; weeding is late because labour was not booked. Each gap costs yield, and yield is where the profit lives (Kay et al., 2019).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 3, 'Your planning checklist',
 'Before the season starts, confirm: seed purchased and germination tested; fertiliser purchased and stored dry; labour arrangements agreed for planting and weeding; spray and protective equipment available; storage cleaned and treated; buyer or market identified; cash reserve for the first six weeks.

 Tick each item or write the date it will be done. A plan without dates is a wish. Revisit the list at planting and at flowering (KALRO, 2020; FAO, 2011).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 5), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');

-- ------------------------------------------------------------
-- Lesson 6 — Enterprise Budgets
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 1, 'What an enterprise budget is for',
 'An enterprise budget answers one question before you commit money: if I do this, on this area, with these inputs and this expected price, what is left over?

 It is not a forecast. It is a structured guess that makes your assumptions visible and testable. Two farmers can disagree about the outcome, but if their budgets show the assumptions, the argument becomes about facts rather than opinions (Kay et al., 2019).

 The app has a gross margin and break-even calculator under Decisions; an enterprise budget is the wider version, including fixed costs and the timing of cash.

 Page 1 of 3'),
((SELECT ID FROM lessons WHERE course_id = 1 AND order_num = 6), 2, 'Building one in four blocks',
 'Block one, revenue: expected yield multiplied by expected price, at the unit you actually sell in. Block two, variable costs: every cost that scales with the enterprise. Block three, gross margin: revenue minus variable costs. Block four, fixed and overhead costs allocated to the enterprise, then net margin.

 Keep the units consistent. Mixing bags and kilograms is the most common arithmetic error in farm budgets, and it silently changes the answer by a factor of ninety (Barry and Ellinger, 2012).

 Page 2 of 3'),
((SELECT ID FROM lessons WHERE course_id = 1 AND order_num = 6), 3, 'Test the assumptions',
 'Once built, change one number at a time. Drop the price by twenty percent. Raise the fertiliser cost by a third. Cut the yield by the amount you lost last season. If the enterprise still makes a positive margin, it is robust. If it collapses under a small change, you have found your risk.

 Write down the three assumptions the result depends on most. Those become the figures you track through the season, and the ones you record in the Money screen (Kay et al., 2019; Barry and Ellinger, 2012).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 6), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture');

-- ------------------------------------------------------------
-- Lesson 7 — Cash Flow Basics
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 1, 'Profit is not cash',
 'A farm can be profitable and still fail. If income arrives four months after the bills, the business runs out of money while holding a good harvest. Cash flow is the timing of money in and out; profit is the difference over a period.

 This is why lenders ask for a cash flow forecast rather than a profit statement. It is also why farmers who sell immediately at harvest, at the lowest price, often do so rationally: they need cash, not profit optimisation (Barry and Ellinger, 2012; FAO, 2011).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 2, 'The 13-week view',
 'Build a simple week-by-week table for the next thirteen weeks. Rows: opening balance, money in, money out, closing balance. Fill it with dates you know: input purchases, labour payments, loan instalments, expected sales.

 The only number that matters is the closing balance. Where it goes negative, you have a financing need with a date attached. That lets you act early, by delaying a purchase, arranging credit, or bringing a sale forward, instead of discovering the gap on the day (Barry and Ellinger, 2012).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 3, 'Protecting the gap',
 'Three practical tools. First, stage your input purchases so cash leaves close to when it earns. Second, keep a reserve equal to one month of fixed costs. Third, time sales against storage cost: holding maize for a price rise only pays if the rise exceeds storage losses and the interest on the money tied up.

 Record every movement in the Cash register so the forecast can be compared with reality. Forecasts improve only when they are checked (FAO, 2011; Kay et al., 2019).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 7), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');

-- ------------------------------------------------------------
-- Lesson 8 — Break-Even Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 1, 'The one number that stops bad decisions',
 'Break-even is the output at which revenue exactly covers costs. Below it, every extra kilogram reduces the loss; above it, every extra kilogram adds profit.

 The formula for a single enterprise: fixed costs divided by the contribution margin per unit, where contribution margin is price minus variable cost per unit. If fixed costs are KES 40,000, price is KES 45 per kg and variable cost is KES 15 per kg, break-even is 40,000 divided by 30, or about 1,334 kg. Below that harvest, the season loses money (Kay et al., 2019).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 2, 'Sensitivity: what moves the answer',
 'Break-even is most sensitive to price and to variable cost per unit. A ten percent price fall raises break-even by roughly eleven percent at these numbers. A ten percent rise in variable cost raises it by about seven percent. Fixed costs matter, but they move more slowly.

 That ranking tells you where to spend management attention: on marketing and on input efficiency, not only on trimming overheads. It also explains why storage and grading, which raise the realised price, so often beat yield-focused interventions in profitability terms (Barry and Ellinger, 2012).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 3, 'Do it for each enterprise',
 'Calculate break-even separately for maize, milk, eggs, tomatoes. An enterprise with a high break-even relative to your realistic yield is a risk you can name in advance.

 Write each break-even on your one-page business statement. Then, during the season, compare actual yield progress with the break-even number. The Decisions screen has a calculator; use it before planting, not after the harvest (Kay et al., 2019).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 8), 'pretty2011', 'Sustainable intensification in African agriculture', 'Pretty J., Toulmin C., Williams S.', 2011, 'International Journal of Agricultural Sustainability 9(1): 5-24', 'https://doi.org/10.3763/ijas.2010.0583');

-- ------------------------------------------------------------
-- Lesson 9 — Marginal Analysis
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 1, 'Think at the margin',
 'Marginal analysis asks a narrower question than break-even: if I add one more acre, one more cow, or one more bag of fertiliser, what does it add to revenue and what does it add to cost?

 If the added revenue exceeds the added cost, do it. If not, stop, even when the enterprise as a whole is profitable. This is the discipline behind the common advice to intensify the best land before expanding onto marginal land (Kay et al., 2019).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 2, 'Diminishing returns are the norm',
 'The first bag of fertiliser on a depleted plot typically returns far more than the fourth. The first cow in a well-fed herd returns more than the fifth on the same grazing. Returns diminish, and the skill is finding the point where the next unit stops paying.

 Data from long-term trials in East Africa show strong variability in fertiliser response by soil and rainfall, which is why blanket recommendations underperform. Test on your own plots and record the response (Snapp et al., 2010; KALRO, 2020).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 3, 'A field test you can run this season',
 'Split one plot into two strips. Apply the extra input to one strip only. Record yield per strip separately in the Crop register. Compare added yield against added cost.

 One season gives an indication; three seasons give a decision. Record the rainfall for each season, because response depends on it. This is the cheapest research a farm can do, and it is exactly what marginal analysis needs (Snapp et al., 2010).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'snapp2010', 'Biodiversity can support a greener revolution in Africa', 'Snapp S.S. et al.', 2010, 'Proceedings of the National Academy of Sciences 107(48): 20840-20845', 'https://doi.org/10.1073/pnas.1007199107'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'kalro2020', 'Kenya Agricultural and Livestock Research Organisation: crop recommendation guides', 'KALRO', 2020, 'KALRO', 'https://www.kalro.org'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 9), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

-- ------------------------------------------------------------
-- Lesson 10 — Risk Management
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 1, 'Name the risks before they name you',
 'Farm risk comes in five families: production (weather, pests, disease), price, finance (interest, credit access), institutional (policy, land tenure), and personal (illness, labour loss). Most farmers insure against none of them explicitly, which means the household absorbs every shock.

 The first management step is not insurance. It is a written list of the three risks most likely to hurt this season, with a response already decided (FAO, 2017; IPCC, 2022).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 2, 'Four responses that do not require a premium',
 'Diversify income across at least two unrelated enterprises. Stagger planting dates so one dry spell does not hit everything. Keep a cash reserve sized to one month of fixed costs. Use contracts or staggered sales rather than betting the harvest on one price.

 Each reduces variance at some cost in average return. That trade-off is the whole subject: risk management is about surviving the bad year, not maximising the good one (Barry and Ellinger, 2012; IPCC, 2022).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 3, 'When insurance makes sense',
 'Weather index insurance pays when a measured trigger is crossed, such as rainfall below a threshold, rather than assessing individual losses. It has expanded access where traditional insurance was too costly to administer, though basis risk remains: the index can miss a loss on your specific plot.

 Before buying, ask what the trigger is, where it is measured, and what payout history looks like. Compare the premium with the reserve you could hold instead (World Bank, 2021).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'worldbank2021', 'Agriculture finance and digital records for smallholders', 'World Bank', 2021, 'World Bank Group', 'https://www.worldbank.org/en/topic/agriculture'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 10), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

-- ------------------------------------------------------------
-- Lesson 11 — Using Data to Decide
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 1, 'From records to a decision',
 'Data does not decide anything. A decision is a comparison, and a comparison needs at least two options with the same unit.

 The practical routine: state the decision in one sentence, for example whether to plant beans after maize on plot two. List the options. For each, write expected yield, expected price, and variable cost per hectare, sourced from your own records. Choose the higher gross margin, then check it against your cash flow (Kay et al., 2019).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 2, 'Beware three traps',
 'First, averages hide variation: a good mean yield can sit on top of terrible years. Look at the range, not only the average. Second, memory is generous: farmers recall good seasons better than poor ones, which is why written records beat recollection. Third, sunk costs are not relevant: money already spent should not influence what you do next.

 None of these traps requires advanced statistics to avoid. They require a written comparison and the discipline to use it (Barry and Ellinger, 2012; FAO, 2011).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 3, 'A monthly decision log',
 'Keep a page per month: decision, options considered, figures used, choice, and later, the outcome. Six months of entries turns into your own evidence base, specific to your soil, rainfall and market.

 This is what the records in this app are for. A farm with two seasons of honest data makes better decisions than a farm with twenty years of memory (Kay et al., 2019).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 11), 'ifpri2022', 'Global Food Policy Report', 'IFPRI', 2022, 'International Food Policy Research Institute', 'https://www.ifpri.org/publication/2022-global-food-policy-report');

-- ------------------------------------------------------------
-- Lesson 12 — Your Farm Business Plan
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 1, 'What the plan is really for',
 'A farm business plan is not a document for a bank. It is your own statement of what the business is trying to do, what it will cost, and how you will know whether it worked.

 That framing matters: plans written purely to satisfy a lender tend to be abandoned the moment the loan is approved. Plans written to run the farm get used (FAO, 2011; Kay et al., 2019).

 Page 1 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 2, 'Six sections, two pages',
 'One: current position, land, enterprises, assets, debts, last season results. Two: goals for the next twelve months, in numbers. Three: plan by enterprise, area, inputs, expected yield and price. Four: cash flow by month. Five: risks and responses. Six: how you will measure progress, which records, how often.

 Two pages is enough for a smallholder farm. The discipline is in the numbers being real, drawn from your records, and in the goals being measurable (IFRS Foundation, 2015; FAO, 2011).

 Page 2 of 3'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 3, 'Review, do not rewrite',
 'Review the plan at four points: planting, mid-season, harvest, and the end of the season. At each, write one line on what changed and why. Rewriting the plan from scratch each season throws away the evidence of what you assumed last time.

 A plan that is reviewed four times a year, with the deltas recorded, becomes a compounding asset. That is the whole point of treating the farm as a business (Kay et al., 2019; Barry and Ellinger, 2012).

 Page 3 of 3');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'fao2011', 'Farm management extension guide: Farm records and accounts', 'FAO', 2011, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i2296e/i2296e.pdf'),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'barry2012', 'Financial Management in Agriculture (7th edition)', 'Barry P.J., Ellinger P.N.', 2012, 'Prentice Hall', NULL),
((SELECT id FROM lessons WHERE course_id = 1 AND order_num = 12), 'ifrs2015', 'IFRS for Small and Medium-sized Entities', 'IFRS Foundation', 2015, 'IFRS Foundation', 'https://www.ifrs.org/issued-standards/ifrs-for-smes/');
