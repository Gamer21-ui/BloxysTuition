-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 7 of 11: run the parts in order.

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('9a855d90-11d8-5702-a956-80b89b9c1959', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', 'Chapter 12 quiz', 'quiz', 60, 0) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('f9e76ca3-7fc5-57b0-a021-eebe254c6d7c', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'ATP is a good energy currency because it…', '["Releases energy in small, usable amounts and is quickly regenerated","Can leave the cell easily","Stores large amounts of energy for a long time","Is insoluble"]'::jsonb, 'Hydrolysis to ADP + Pi releases about 30.5 kJ mol⁻¹.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('f9e76ca3-7fc5-57b0-a021-eebe254c6d7c', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('a040f931-4455-55be-af40-8b34439a9f7e', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'Which respiratory substrate releases the most energy per gram?', '["Protein","They are all equal","Carbohydrate","Lipid"]'::jsonb, 'Lipids have more hydrogen atoms, so more reduced NAD/FAD and more ATP.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('a040f931-4455-55be-af40-8b34439a9f7e', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('80c61195-1a9a-5e97-a2cf-eb9ef2f0f382', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'The respiratory quotient (RQ) is…', '["O₂ used ÷ CO₂ produced","CO₂ produced ÷ O₂ used","Energy released ÷ mass","ATP made ÷ glucose used"]'::jsonb, 'RQ ≈ 1.0 carbohydrate, 0.7 lipid, 0.9 protein.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('80c61195-1a9a-5e97-a2cf-eb9ef2f0f382', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('940a0255-8cd1-50f3-a183-c28e3576c027', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'Glycolysis takes place in the…', '["Nucleus","Cytoplasm","Inner mitochondrial membrane","Mitochondrial matrix"]'::jsonb, 'Glucose → 2 pyruvate, net 2 ATP and 2 reduced NAD.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('940a0255-8cd1-50f3-a183-c28e3576c027', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('bcdf0995-705b-59a5-a9b2-5278ecc2ded6', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'The link reaction produces…', '["Acetyl coenzyme A, CO₂ and reduced NAD","Oxygen","Glucose from pyruvate and carbon dioxide","ATP and lactate"]'::jsonb, 'Pyruvate is decarboxylated and dehydrogenated in the matrix.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('bcdf0995-705b-59a5-a9b2-5278ecc2ded6', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('589c4fd0-9442-5621-a33e-aadcf8c0cd8e', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'The final electron acceptor in oxidative phosphorylation is…', '["NAD","Carbon dioxide","Oxygen","Pyruvate"]'::jsonb, 'It combines with electrons and H⁺ to form water.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('589c4fd0-9442-5621-a33e-aadcf8c0cd8e', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('3be63bc0-87c0-5f75-a408-c50a0609e5f9', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'ATP synthase makes ATP as…', '["Oxygen is reduced","Glucose binds to it and is broken down into pyruvate","Protons diffuse back into the matrix through it (chemiosmosis)","Electrons pass through it"]'::jsonb, 'The proton gradient comes from energy released along the electron transport chain.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('3be63bc0-87c0-5f75-a408-c50a0609e5f9', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('9de4622c-0da9-5a65-a626-a187576d8f40', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '9a855d90-11d8-5702-a956-80b89b9c1959', 'In anaerobic respiration in mammals, pyruvate is converted to…', '["Glucose","Lactate, regenerating NAD","Acetyl CoA, which enters the Krebs cycle","Ethanol and CO₂"]'::jsonb, 'Yeast and plants make ethanol + CO₂ instead. Both allow glycolysis to continue.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('9de4622c-0da9-5a65-a626-a187576d8f40', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('2e07f409-818a-5cde-aa62-66affeb26ad3', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '13', 'Photosynthesis', 1) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('65c5b480-72e1-533d-a0e5-d39be6d4ad19', '2e07f409-818a-5cde-aa62-66affeb26ad3', '13.1', 'Photosynthesis as an energy transfer process', 0, '## Chloroplast
Double membrane; **thylakoids** stacked in **grana** (light-dependent reactions: pigments, ETC, ATP synthase); **stroma** (Calvin cycle enzymes, starch grains, lipid droplets, circular DNA, 70S ribosomes).

## Pigments
Chlorophyll a and b, carotene and xanthophyll arranged in **photosystems** (light-harvesting clusters, with chlorophyll a at the **reaction centre**). Separate them by **chromatography**: **Rf = distance by pigment ÷ distance by solvent**.
**Absorption spectrum** = light absorbed per wavelength; **action spectrum** = rate of photosynthesis per wavelength (peaks in blue and red).

## Light-dependent reactions (thylakoids)
**Non-cyclic photophosphorylation** (PSII and PSI):
1. Light excites electrons in **PSII** → electron transport chain → energy pumps H⁺ → **ATP** by chemiosmosis.
2. **Photolysis**: H₂O → 2H⁺ + 2e⁻ + ½O₂ replaces PSII''s electrons. O₂ is the by-product.
3. Light excites electrons in **PSI** → used with H⁺ to reduce **NADP** → **reduced NADP**.
**Cyclic** (PSI only): electrons return to PSI → **ATP only**, no NADP reduced, no O₂.

## Light-independent reactions: Calvin cycle (stroma)
1. **Rubisco** fixes CO₂ to **RuBP** (5C) → 2 **GP** (3C).
2. GP is reduced to **triose phosphate (TP)** using ATP and reduced NADP.
3. Most TP regenerates RuBP (using ATP); some makes glucose, sucrose, starch, cellulose, amino acids and lipids.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('a06135a0-8685-5aa1-ab16-bff6ae5e10e6', '2e07f409-818a-5cde-aa62-66affeb26ad3', '13.2', 'Investigation of limiting factors', 1, '## Limiting factors
Rate depends on **light intensity**, **CO₂ concentration** and **temperature**. The factor in shortest supply limits the rate; on a graph, where the line levels off another factor has become limiting.
Growers use this: greenhouses with extra lighting, paraffin heaters (CO₂ + heat), keeping temperature near the optimum.

## Investigations
- **Aquatic plants** (e.g. *Elodea*/*Cabomba*): count bubbles or measure O₂ volume (photosynthometer) at different light intensities (lamp distance; light intensity ∝ 1/d²), CO₂ (NaHCO₃) or temperatures. Control the other factors.
- **DCPIP + chloroplast suspension**: DCPIP is blue and turns colourless when reduced by electrons from the light-dependent reactions (the **Hill reaction**). Faster decolourisation = faster light-dependent reactions. Use a colorimeter for numbers.
- Leaf discs that float as they photosynthesise.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('4333e6ac-508f-5bee-ad94-61d116a2f5c7', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', 'Chapter 13 quiz', 'quiz', 60, 1) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5ab99f88-927b-5bbd-a5fb-916ff2ebb5ac', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'The light-dependent reactions take place on the…', '["Stroma","Thylakoid membranes","Outer chloroplast membrane","Cytoplasm"]'::jsonb, 'Photosystems, the electron transport chain and ATP synthase are in the thylakoids.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5ab99f88-927b-5bbd-a5fb-916ff2ebb5ac', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('496248a9-590d-515b-ab4e-f5fccc01cfa4', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'Photolysis of water produces…', '["ATP directly","Carbon dioxide and reduced NADP","Glucose","Electrons, H⁺ and oxygen"]'::jsonb, 'Electrons replace those lost from photosystem II.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('496248a9-590d-515b-ab4e-f5fccc01cfa4', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('37b0df00-25e0-5e6e-a257-13ea6ba00337', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'Cyclic photophosphorylation produces…', '["Oxygen and ATP","ATP and reduced NADP","Reduced NADP only","ATP only"]'::jsonb, 'Only PSI is involved, and electrons return to it.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('37b0df00-25e0-5e6e-a257-13ea6ba00337', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('ca6b95df-579e-59ac-a61e-6fdfdf0fb8c8', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'The enzyme that fixes CO₂ in the Calvin cycle is…', '["ATP synthase","DNA polymerase","Rubisco","Carbonic anhydrase"]'::jsonb, 'CO₂ + RuBP → 2 GP.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('ca6b95df-579e-59ac-a61e-6fdfdf0fb8c8', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('ddb3c40c-6497-5472-afad-3bb3d17e8021', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'ATP and reduced NADP are used in the Calvin cycle to…', '["Reduce GP to triose phosphate","Make chlorophyll","Split water","Fix carbon dioxide to RuBP using rubisco"]'::jsonb, 'Some TP makes glucose and other molecules; the rest regenerates RuBP.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('ddb3c40c-6497-5472-afad-3bb3d17e8021', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7551cfcf-22a4-5812-a522-a4a77862a179', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'An absorption spectrum shows…', '["The rate of photosynthesis at each wavelength of light","How fast oxygen is made","How much light of each wavelength a pigment absorbs","Pigment colours on a chromatogram"]'::jsonb, 'An action spectrum shows the rate of photosynthesis at each wavelength.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7551cfcf-22a4-5812-a522-a4a77862a179', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('781c569a-eb93-54ee-acd5-92f1b5d98b52', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'Rf in paper chromatography is…', '["Distance moved by the pigment ÷ distance moved by the solvent","Distance moved by the solvent ÷ distance moved by the pigment","Time taken to separate","Number of pigments"]'::jsonb, 'Each pigment has a characteristic Rf in a given solvent.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('781c569a-eb93-54ee-acd5-92f1b5d98b52', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('8bbd30a9-0951-5528-a0b9-63a037600742', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '2e07f409-818a-5cde-aa62-66affeb26ad3', '4333e6ac-508f-5bee-ad94-61d116a2f5c7', 'A limiting factor is…', '["Something that only affects the rate of respiration in leaves","The fastest step of a process","Always light intensity","The factor in shortest supply that limits the rate"]'::jsonb, 'Increasing it increases the rate; increasing others doesn''t.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('8bbd30a9-0951-5528-a0b9-63a037600742', 3) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('6860691a-b59c-57e5-a2bf-74123deab10c', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '14', 'Homeostasis', 2) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('383f5531-6ff0-5490-a814-80c345e24816', '6860691a-b59c-57e5-a2bf-74123deab10c', '14.1', 'Homeostasis in mammals', 0, '## Homeostasis
Keeping the internal environment (temperature, blood glucose, water potential, pH) within narrow limits. **Negative feedback**: receptor detects a change → coordinator → effector reverses it.

## Excretion and the kidney
- Excess amino acids are **deaminated** in the liver → ammonia → **urea**. Urea and CO₂ are the main excretory products.
- Kidney: cortex, medulla, pelvis, ureter. **Nephron**: Bowman''s capsule, glomerulus, proximal convoluted tubule (PCT), loop of Henle, distal convoluted tubule (DCT), collecting duct.

## Making urine
1. **Ultrafiltration** (glomerulus): afferent arteriole wider than efferent → high pressure; filtrate passes capillary endothelium pores, **basement membrane** (the filter) and **podocytes**. Proteins and cells stay in the blood.
2. **Selective reabsorption** (PCT): **all glucose and amino acids** (co-transport with Na⁺), most water and ions. Cells have **microvilli** and many **mitochondria**.
3. Loop of Henle makes the medulla''s water potential very low so water can be reabsorbed from the collecting duct.

## Osmoregulation (ADH)
Low blood water potential detected by **osmoreceptors** in the hypothalamus → posterior pituitary releases **ADH** → collecting duct cells insert **aquaporins** → more water reabsorbed → small volume of concentrated urine.

## Blood glucose
| High glucose | Low glucose |
|---|---|
| β cells release **insulin** | α cells release **glucagon** |
| More GLUT4 transporters → uptake into muscle/liver; **glycogenesis**; respiration | **Glycogenolysis**, **gluconeogenesis** |
**Glucagon** binds a receptor → G protein → adenylyl cyclase → **cAMP** (second messenger) → protein kinase **cascade** → amplified response.
**Test strips** and **biosensors** use glucose oxidase to measure glucose in urine/blood.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);
