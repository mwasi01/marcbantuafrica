-- ============================================================
-- SEED 027 — Course 5 (Dairy): lessons 5-8 (20 pages each)
-- ============================================================
--   5  Water, Housing and Comfort
--   6  Herd Health and Preventive Programs
--   7  Breeding, AI and Reproduction Management
--   8  Calf Rearing and Replacements
--
-- Same 20-page arc. Idempotent: INSERT OR IGNORE on UNIQUE(lesson_id, page_num).
--
-- Apply with:
--   npx wrangler d1 execute marcbantu-db --remote --file=backend/seeds/027_lesson_pages_dairy_5_8.sql

-- ------------------------------------------------------------
-- Dairy lesson 5 — Water, Housing and Comfort
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 1, 'Comfort is not sentiment, it is litres',
 'A cow that is hot, thirsty, dirty or standing in mud spends energy on coping instead of milk.

 The three comfort factors that matter most are water access, shade and ventilation, and a dry lying surface.

 Each has a measurable effect on yield and a usually modest cost (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 2, 'Water',
 'A milking cow drinks 60 to 100 litres a day, more in heat. Restricting access restricts intake and yield within hours.

 Trough space matters: cows queue, and low-ranking animals drink last and least.

 Clean water matters as much as quantity. Algae and manure contamination reduce intake.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 3, 'Housing and shade',
 'Zero-grazing units need about 4 to 6 square metres per cow plus a lying area, good drainage and airflow.

 Shade reduces heat stress substantially; a simple roof and open sides often outperform an enclosed building.

 Floors should be dry. Standing in wet slurry increases lameness and mastitis.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 4, 'Worked example: a second trough',
 'A second water trough costs about 12,000 installed.

 If it raises intake and yield by 2 litres per cow per day for 300 days, the gain for two cows is 1,200 litres, worth 60,000 at KES 50.

 Payback is about two and a half months. Few investments on a dairy farm repay that quickly.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 5, 'What commonly goes wrong',
 'One small trough for several cows. Water left in the sun, which cows drink less of. Roofing without ventilation, so the shed becomes an oven.

 Concrete floors without drainage, and bedding never replaced. All of these are cheap to fix and expensive to ignore.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 6, 'What the evidence says',
 'Livestock environment research consistently finds water availability and heat stress among the strongest environmental determinants of milk yield.

 Heat stress reduces feed intake and fertility, so its cost extends beyond the current lactation.

 Simple interventions such as shade and additional troughs produce large responses relative to their cost (ILRI, 2019; IPCC, 2022).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 7, 'Exercises',
 '1. Count trough space per cow.

 2. Check water cleanliness and temperature.

 3. Measure shade coverage at midday.

 4. Inspect the floor and bedding.

 5. Write the cheapest improvement.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 8, 'Case study: the shed with one window',
 'A farmer built a solid shed with one small window because it looked secure.

 Inside temperatures rose sharply by mid-morning, and yields fell in the hot months while feed intake dropped.

 Opening the upper walls and adding a ridge opening restored airflow, and yields recovered without any feed change.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 9, 'Indicative figures',
 'Water intake: 60 to 100 litres per cow per day; up to 150 in heat.

 Trough space: at least 10 cm per cow, ideally more.

 Space per cow in zero-grazing: 4 to 6 square metres plus lying area.

 Heat stress threshold: commonly above 25 to 27 degrees Celsius with humidity.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 10, 'Going deeper: the comfort check',
 'Walk the unit at midday and ask four questions: is every cow able to drink without waiting long, is there shade, is the floor dry, is the air moving.

 Any no is a yield leak. Fix the cheapest one first and measure the response over four weeks.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 11, 'Glossary',
 'Heat stress: the burden on an animal from high temperature and humidity.

 Trough space: the linear drinking space available per cow.

 Ventilation: airflow through a building.

 Lying area: the space where a cow rests.

 Zero-grazing: a system where cows are housed and feed is brought to them.

 Lameness: impaired movement, often from wet floors or poor footing.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 12, 'Self-assessment',
 '1. How much water does a cow drink? 2. Why does trough space matter? 3. What does heat stress reduce? 4. Compute the payback on a 12,000 trough. 5. What is your weakest comfort factor?

 Key: 1. 60 to 100 litres. 2. Cows queue and low-ranking cows drink least. 3. Intake, yield and fertility. 4. About two and a half months. 5. Any identified weakness.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 13, 'Quiz A: recall (5 marks)',
 '1. Define heat stress. 2. What is zero-grazing? 3. Name two housing requirements. 4. Why is wet flooring costly? 5. True or false: comfort has no effect on milk.

 Key: 1. Stress from heat and humidity. 2. Housed cows fed brought-in feed. 3. Shade, ventilation, dry lying area. 4. It raises lameness and mastitis. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 14, 'Quiz B: application (10 marks)',
 '1. A trough costs 12,000 and adds 2 litres per cow per day for two cows over 300 days. Compute the gain. (5)

 2. Is it worth it? (2)

 3. Name two other cheap comfort fixes. (3)

 Key: 1. 1,200 litres, 60,000. 2. Yes, payback in about two and a half months. 3. Shade, ventilation, dry bedding.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 15, 'Case study: the muddy gate',
 'A farmer noticed lameness increasing and treated each case as it appeared.

 The cause was a muddy gateway where cows stood twice a day. Footbaths and treatment addressed symptoms; the mud was the cause.

 Hardcore and drainage in the gateway reduced new lameness cases to near zero.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 16, 'Case study: the shade that paid in one month',
 'A farmer added a simple shade structure over the collecting yard.

 Milk rose about 1.5 litres per cow in the hot weeks, and the cows were noticeably calmer at milking.

 The structure cost about 8,000 and repaid in under a month.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 17, 'Worked six-month cash flow',
 'Opening 12,000. M1: in 30,000, closing 42,000. M2: out 27,000, closing 15,000. M3: in 31,000, closing 46,000. M4: out 12,000 trough, closing 34,000. M5: in 32,000, closing 66,000. M6: out 26,000, closing 40,000.

 Check: 12 + 30 - 27 + 31 - 12 + 32 - 26 = 40.

 Comfort investments are one-off outflows that lift a monthly inflow, which is why they belong in the investment plan.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 18, 'Regional variation notes',
 'Highlands: ventilation less critical than drainage and dry floors.

 Semi-arid: shade and water dominate; heat stress is the main comfort issue.

 Lake basin: heat and humidity together; airflow is critical.

 Peri-urban: space constraints; ensure minimum area and trough space.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 19, 'Worksheet',
 'Do the comfort check at midday and record the four answers. Choose the cheapest fix, price it, and plan when you will do it.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 20, 'Mastery checklist',
 'Every cow can drink without a long wait. There is shade and airflow. Floors are dry. I have measured a yield response to a comfort change.');

-- ------------------------------------------------------------
-- Dairy lesson 6 — Herd Health and Preventive Programs
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 1, 'Disease costs more than treatment',
 'The visible cost of disease is the vet bill. The larger costs are lost milk, discarded milk during treatment withdrawal, reduced fertility and early culling.

 Prevention is therefore not a cost centre but the cheapest form of production.

 A herd health calendar is one page and prevents most of it (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 2, 'The conditions that matter most',
 'Mastitis, which reduces yield and can end a lactation. Lameness, which cuts intake. Milk fever and transition problems around calving. Internal and external parasites. Tick-borne and viral diseases where endemic.

 For each, there is a prevention measure and a cost of failure.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 3, 'The prevention calendar',
 'Vaccination as recommended locally, deworming at set intervals, tick control where needed, teat dipping after every milking, dry cow therapy, and a clean calving area.

 Written with dates, on one page, with who does it and what it costs.

 Treatment then becomes the exception rather than the routine.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 4, 'Worked example: mastitis prevention',
 'One clinical mastitis case costs roughly 8,000 when treatment, lost milk and reduced yield are counted.

 At a 25 percent monthly incidence in a two-cow herd, that is about one case every two months, or 4,000 a month.

 A prevention routine of teat dipping, dry cow therapy and clean bedding costs about 1,200 a month and typically cuts incidence to under 10 percent, saving about 2,400 a month net.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 5, 'What commonly goes wrong',
 'Treating cases and never investigating causes. Using antibiotics without completing the course, which breeds resistance.

 Selling or drinking milk during withdrawal periods. And no record of treatments, so patterns are invisible.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 6, 'What the evidence says',
 'Mastitis control programmes based on teat hygiene, dry cow therapy and bedding management reduce incidence substantially and are among the best-documented interventions in dairy.

 Parasite control and vaccination have clear production responses where disease pressure is high.

 The economic case rests on avoided loss rather than on treatment cost, which is why it is often underestimated (ILRI, 2019; FAO, 2017).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 7, 'Exercises',
 '1. Write your vaccination and deworming dates.

 2. Record every case of disease for a month with its cost.

 3. Check teat dipping practice.

 4. Review withdrawal periods before selling milk.

 5. Write one prevention change.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 8, 'Case study: the mastitis that repeated',
 'A farmer treated three cases of mastitis in one quarter, each time with the same antibiotic.

 A milk culture showed the infection was environmental, from wet bedding, not contagious between cows.

 Changing bedding and improving drainage ended the outbreak; more treatment would not have.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 9, 'Indicative figures',
 'Clinical mastitis case: 6,000 to 12,000 in total cost.

 Teat dipping and dry cow therapy: 1,000 to 2,000 per cow per year.

 Deworming: 300 to 800 per cow per treatment.

 Vaccine costs: modest relative to the disease risk where endemic.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 10, 'Going deeper: the transition cow',
 'The weeks before and after calving determine the whole lactation. Cows that lose condition or develop milk fever produce less and conceive later.

 Dry cow nutrition, body condition and a clean calving area are the three levers.

 Most herd health problems trace back to this period more often than to any single later event.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 11, 'Glossary',
 'Mastitis: infection of the udder.

 Dry cow therapy: antibiotic treatment at drying off.

 Withdrawal period: the time after treatment before milk can be sold.

 Transition period: the weeks around calving.

 Incidence: the rate of new cases.

 Biosecurity: measures preventing disease entry.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 12, 'Self-assessment',
 '1. What costs more than treatment? 2. Name three preventable conditions. 3. Compute the monthly mastitis cost in the example. 4. What is a withdrawal period? 5. What is your prevention gap?

 Key: 1. Lost milk, fertility and culling. 2. Mastitis, lameness, parasites. 3. About 4,000. 4. Time before milk can be sold after treatment. 5. Any identified gap.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 13, 'Quiz A: recall (5 marks)',
 '1. Define mastitis. 2. What is dry cow therapy? 3. Why complete a course of treatment? 4. What is the transition period? 5. True or false: prevention is more expensive than treatment.

 Key: 1. Udder infection. 2. Treatment at drying off. 3. To avoid resistance and relapse. 4. Weeks around calving. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 14, 'Quiz B: application (10 marks)',
 '1. A case costs 8,000 and incidence is one every two months. Annual cost? (4)

 2. Prevention costs 1,200 a month and cuts incidence by 60 percent. Worth it? (6)

 Key: 1. About 48,000. 2. Yes: avoided cost about 28,800 against 14,400 of prevention.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 15, 'Case study: the milk sold during withdrawal',
 'A farmer treated a cow and sold the milk three days later, before the withdrawal period ended.

 The milk was rejected at the collection centre and the whole consignment tested, which cost more than the milk.

 The withdrawal period exists because the drug passes into milk; it is a market and health issue, not paperwork.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 16, 'Case study: the calendar on the wall',
 'A farmer wrote a one-page health calendar with vaccination, deworming and dry cow dates and pinned it in the shed.

 Treatments fell by about a third in the first year, and two emergencies were avoided because they were anticipated.

 The calendar cost nothing but an hour.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 17, 'Worked six-month cash flow',
 'Opening 11,000. M1: in 29,000, closing 40,000. M2: out 25,000, closing 15,000. M3: in 30,000, closing 45,000. M4: out 3,000 vet, closing 42,000. M5: in 31,000, closing 73,000. M6: out 26,000, closing 47,000.

 Check: 11 + 29 - 25 + 30 - 3 + 31 - 26 = 47.

 Health costs are small and irregular in the cash book, which is exactly why the losses they cause are easy to miss.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 18, 'Regional variation notes',
 'Highlands: mastitis and lameness dominate; wet conditions worsen both.

 Semi-arid: parasites and tick-borne disease; water quality affects health.

 Lake basin: high humidity raises mastitis risk.

 Coastal: heat stress and tick pressure; strict tick control needed.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 19, 'Worksheet',
 'Write your one-page health calendar with dates and costs. Record one month of any disease events and their cost.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 20, 'Mastery checklist',
 'I have a written health calendar. I teat dip and manage dry cows. I complete treatments and respect withdrawal. I record disease and investigate causes.');

-- ------------------------------------------------------------
-- Dairy lesson 7 — Breeding, AI and Reproduction
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 1, 'Reproduction sets the ceiling on profit',
 'A dairy cow earns only while she is lactating. The calving interval determines what share of her life is productive.

 Improving yield by 10 percent is good. Shortening a calving interval from 18 to 13 months raises annual output by more than 30 percent.

 Reproduction is therefore the highest-leverage management area in the herd (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 2, 'Detecting heat',
 'Most missed conceptions are missed heats, not failed inseminations.

 Signs include standing to be mounted, restlessness, clear mucus and a drop in milk. The reliable window is short, roughly 12 hours.

 Observing twice a day for 20 minutes, and recording what you see, is the core skill.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 3, 'AI or bull',
 'Artificial insemination gives access to proven genetics and avoids keeping a bull. It requires heat detection and timely service.

 A bull is simpler and cheaper per service but carries risk: injury, disease, and unplanned genetics.

 Most smallholder herds benefit from AI, provided detection is reliable.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 4, 'Worked example: the value of 13 months',
 'A cow producing 15 litres a day for 300 days gives 4,500 litres per lactation.

 With a 13-month interval she calves every 395 days, so she lactates about 11.1 months a year, producing about 4,158 litres a year.

 With an 18-month interval she calved every 548 days and lactates about 6.6 months a year, producing about 2,997 litres.

 The difference is about 1,161 litres, worth 58,000 at KES 50, every year.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 5, 'What commonly goes wrong',
 'Detecting heat once a day, or not at all. Serving at the wrong time. Using a bull without knowing its background, and breeding daughters back to the same bull.

 Ignoring the post-calving period, so the cow is not served until months after calving.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 6, 'What the evidence says',
 'Reproduction research in smallholder dairy consistently identifies heat detection as the main constraint, followed by nutrition and post-partum care.

 Cows that conceive within 90 days of calving deliver substantially more lifetime milk than those conceiving after 150 days.

 Recorded heat dates and service dates are the practical interventions with the largest effect (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 7, 'Exercises',
 '1. Record every heat observed for a month.

 2. Note the time of service and the result.

 3. Calculate each cow calving interval.

 4. Check whether the bull or semen source is recorded.

 5. Write your service plan.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 8, 'Case study: the heat that was missed twice',
 'A farmer served a cow twice and assumed she was infertile. A third service month failed again.

 Keeping a heat record showed the observations happened at 6 a.m. only, and the cow showed heat in the afternoon.

 Observing twice daily produced conception at the next service.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 9, 'Indicative figures',
 'Calving interval target: 12 to 13 months.

 Days to first service after calving: 60 to 90.

 Heat observation: twice daily, 20 minutes each.

 AI cost per service: 1,000 to 2,500.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 10, 'Going deeper: the voluntary waiting period',
 'A cow needs 50 to 60 days after calving before breeding to allow the uterus to recover.

 Waiting much longer, because she is not observed or is underfed, extends the interval with no benefit.

 The discipline is to start observing heats from about day 40 and serve at the first well-observed heat after day 50.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 11, 'Glossary',
 'Calving interval: time between successive calvings.

 Heat (oestrus): the period when a cow will accept service.

 Service: insemination, by AI or bull.

 Voluntary waiting period: days after calving before breeding.

 Conception rate: share of services that result in pregnancy.

 Inbreeding: mating related animals.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 12, 'Self-assessment',
 '1. Why does calving interval matter so much? 2. What is the main cause of missed conception? 3. Compute annual litres at a 13-month interval. 4. When should breeding start after calving? 5. What is your average interval?

 Key: 1. It sets productive days per year. 2. Missed heats. 3. About 4,158 litres. 4. About 60 days. 5. Any figure from your records.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 13, 'Quiz A: recall (5 marks)',
 '1. Define oestrus. 2. What is the voluntary waiting period? 3. Name two signs of heat. 4. Why avoid inbreeding? 5. True or false: a bull is always cheaper than AI.

 Key: 1. The period of sexual receptivity. 2. Days after calving before breeding. 3. Standing to be mounted, restlessness. 4. It concentrates genetic defects and lowers vigour. 5. False.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 14, 'Quiz B: application (10 marks)',
 '1. Compare annual litres at 13-month and 18-month intervals for a cow giving 4,500 litres per lactation. (6)

 2. What is that worth at 50 a litre? (4)

 Key: 1. About 4,158 against 2,997 litres. 2. About 58,000 per year.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 15, 'Case study: the bull with no records',
 'A farmer used a neighbour bull for three seasons with no record of the animal lineage.

 Two of the resulting heifers failed to conceive and a third had a difficult calving. The bull was later found to be related to the cows.

 Recorded breeding prevents a problem that cannot be fixed later.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 16, 'Case study: the herd that calved every 13 months',
 'A herd with recorded heats and a fixed observation routine moved from an average interval of 17 to 13 months over two years.

 Milk per cow per year rose about 20 percent with the same cows and the same feed.

 The improvement came from observations written on a calendar.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 17, 'Worked six-month cash flow',
 'Opening 13,000. M1: in 31,000, closing 44,000. M2: out 28,000, closing 16,000. M3: in 32,000, closing 48,000. M4: out 32,000 AI and heifer, closing 16,000. M5: in 33,000, closing 49,000. M6: out 27,000, closing 22,000.

 Check: 13 + 31 - 28 + 32 - 32 + 33 - 27 = 22.

 Breeding costs are irregular and modest; their return arrives a year later as more litres, which is why the records matter.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 18, 'Regional variation notes',
 'Highlands: heat detection reliable; AI services available.

 Semi-arid: heat stress reduces conception; serve in cooler periods.

 Lake basin: heat and humidity lower fertility; nutrition matters more.

 Peri-urban: AI services close by, which makes AI strongly preferable to a bull.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 19, 'Worksheet',
 'Record heats twice daily for one month. Compute your current average calving interval and write the target and observation routine.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 20, 'Mastery checklist',
 'I observe heat twice daily and record it. I know my calving intervals. I serve at the right time. I keep breeding records and avoid inbreeding.');

-- ------------------------------------------------------------
-- Dairy lesson 8 — Calf Rearing and Replacements
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 1, 'The replacement heifer is the future herd',
 'Every cow is eventually replaced. Whether that replacement is a well-grown heifer calving at 24 months or an expensive purchase decides the herd cost structure for years.

 The goal is simple: calve at 24 months at a good body weight.

 Most smallholder systems achieve 30 to 40 months, which is the largest hidden cost in the herd (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 2, 'Colostrum and the first days',
 'A calf needs colostrum within the first two hours, at about 10 percent of body weight, and again within 12 hours.

 Colostrum carries antibodies the calf cannot make yet. Without it, the first month is a sequence of infections.

 Feeding colostrum is the cheapest and most consequential act in calf rearing.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 3, 'Growth and weaning',
 'Target weight gain is roughly 400 to 500 grams a day, so a heifer reaches about 270 to 300 kg by 24 months.

 Weaning at 8 to 12 weeks, when the calf consumes about 1 kg of concentrate a day and has rumen development.

 Weight, not age alone, tells you when to wean and whether rearing is on track.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 4, 'Worked example: 24 months versus 36',
 'A heifer costs about 400 a month to rear. Six extra months of rearing costs 2,400.

 But the larger cost is the delay: a first lactation is worth perhaps 80,000 in margin, so a 12-month delay loses that much and more in the following years.

 Reaching 24 months instead of 36 is worth roughly 80,000 to 100,000 per heifer, on top of the rearing saving.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 5, 'What commonly goes wrong',
 'Delayed colostrum, or feeding milk from a cow with mastitis. Weaning late because the calf is a favourite.

 No weight checks, so slow growth is invisible until the heifer fails to conceive.

 And keeping the heifer from the worst cow, which repeats low genetics.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 6, 'What the evidence says',
 'Age at first calving is one of the strongest determinants of lifetime productivity and of herd-level profitability, because the rearing period is pure cost with no income.

 Studies consistently find early calving (24 to 26 months) with adequate body weight at first calving improves first-lactation yield and subsequent fertility.

 Colostrum management is repeatedly identified as the highest-return intervention in calf health (ILRI, 2019).'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 7, 'Exercises',
 '1. Record a calf birth date and weight.

 2. Check colostrum timing and quantity.

 3. Weigh the calf monthly.

 4. Note weaning date and weight.

 5. Set an age-at-first-calving target.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 8, 'Case study: the heifer that calved at three',
 'A farmer kept a heifer on milk for a year because she seemed small, then fed her only forage.

 She calved at 39 months, weighing less than 300 kg, and produced 8 litres in her first lactation.

 A second heifer with colostrum, measured milk feeding and weaning at 60 kg calved at 25 months and produced 14 litres.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 9, 'Indicative figures',
 'Colostrum: within two hours, 10 percent of body weight.

 Weaning: 8 to 12 weeks, at about 60 to 70 kg.

 Growth target: 400 to 500 g a day.

 Age at first calving: target 24 to 26 months.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 10, 'Going deeper: rearing cost per heifer',
 'Total rearing cost equals monthly cost multiplied by age at first calving.

 At 400 a month, 24 months costs 9,600 and 36 months costs 14,400, before counting the delayed first lactation.

 Once you compute this, the incentive to reach 24 months becomes obvious.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 11, 'Glossary',
 'Colostrum: first milk, rich in antibodies.

 Weaning: moving from milk to solid feed.

 Age at first calving: the age when a heifer produces her first calf.

 Growth rate: daily weight gain.

 Replacement: a heifer raised to enter the milking herd.

 Rumen development: the maturing of the stomach for solid feed.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 12, 'Self-assessment',
 '1. When must colostrum be fed? 2. What is the target age at first calving? 3. Compute rearing cost at 36 months. 4. Why is late calving expensive? 5. What is your target?

 Key: 1. Within two hours. 2. 24 to 26 months. 3. About 14,400. 4. Rearing costs continue while no milk is produced. 5. Any specific target.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 13, 'Quiz A: recall (5 marks)',
 '1. Define colostrum. 2. What is weaning? 3. Why do weight checks matter? 4. Name a common rearing failure. 5. True or false: late calving only costs feed.

 Key: 1. First antibody-rich milk. 2. Moving from milk to solid feed. 3. They reveal slow growth. 4. Delayed colostrum. 5. False, it also delays income.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 14, 'Quiz B: application (10 marks)',
 '1. Rearing costs 400 a month. Compute cost at 24 and 36 months. (4)

 2. A first lactation margin is 80,000. What does a 12-month delay cost? (3)

 3. What two practices shorten the interval? (3)

 Key: 1. 9,600 and 14,400. 2. About 80,000 in delayed income, plus rearing cost. 3. Colostrum and measured growth with early weaning.');

INSERT OR IGNORE INTO lesson_pages (lesson_id, page_num, title, body) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 15, 'Case study: the calves raised on leftover milk',
 'A farmer fed calves whatever milk was left after the household and the sale.

 Quantity varied daily and quality was inconsistent. Three of five calves died before weaning and the survivors grew slowly.

 A fixed daily allocation of 4 litres per calf, with colostrum at birth, changed the outcome entirely.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 16, 'Case study: the weighing tape',
 'A farmer used a cheap weight tape monthly on his two heifers.

 One heifer grew 250 g a day instead of the target 450, which was traced to insufficient concentrate.

 Correcting the ration at 8 months meant she still calved at 26 months rather than 32.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 17, 'Worked six-month cash flow',
 'Opening 9,000. M1: in 28,000, closing 37,000. M2: out 24,000, closing 13,000. M3: in 29,000, closing 42,000. M4: out 9,000 calf rearing, closing 33,000. M5: in 30,000, closing 63,000. M6: out 25,000, closing 38,000.

 Check: 9 + 28 - 24 + 29 - 9 + 30 - 25 = 38.

 Calf rearing is a cost carried for two years before any income, which is why it must be planned as an investment.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 18, 'Regional variation notes',
 'Highlands: good growth possible; target 24 months.

 Semi-arid: heat and feed gaps slow growth; consider 26 to 28 months.

 Lake basin: disease pressure on calves is higher; colostrum and hygiene critical.

 Peri-urban: purchased feed makes measured rearing easier.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 19, 'Worksheet',
 'Record a calf weight target and current weight. Compute rearing cost to your planned age at first calving and compare with the 24-month target.'),
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 20, 'Mastery checklist',
 'Colostrum is given within two hours. I weigh calves and track growth. I wean on weight and age. I aim for 24 to 26 months at first calving.');

-- ------------------------------------------------------------
-- References
-- ------------------------------------------------------------
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 'ipcc2022', 'Climate Change 2022: Impacts, Adaptation and Vulnerability', 'IPCC', 2022, 'Cambridge University Press', 'https://www.ipcc.ch/report/ar6/wg2/');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 5), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 6), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 7), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');

INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 'ilri2019', 'Smallholder dairy production and marketing in East Africa', 'International Livestock Research Institute (ILRI)', 2019, 'ILRI', 'https://www.ilri.org');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 'fao2017', 'The future of food and agriculture: trends and challenges', 'FAO', 2017, 'Food and Agriculture Organization of the United Nations', 'https://www.fao.org/3/i6583e/i6583e.pdf');
INSERT OR IGNORE INTO lesson_references (lesson_id, cite_key, title, authors, year, publisher, url) VALUES
((SELECT id FROM lessons WHERE course_id = 5 AND order_num = 8), 'kay2019', 'Farm Management (8th edition)', 'Kay R.D., Edwards W.M., Duffy P.A.', 2019, 'McGraw-Hill Education', NULL);
