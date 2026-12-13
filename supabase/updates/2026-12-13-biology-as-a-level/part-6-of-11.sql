-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 6 of 11: run the parts in order.

insert into question_keys (question_id, correct) values ('48f9dc68-ad08-58b5-a57a-2a3358824b5b', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('02d41e56-632c-56a1-a2bb-bc331bef779e', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'TB is spread mainly by…', '["Blood transfusion only","Airborne droplets from coughs and sneezes","Mosquito bites","Contaminated water"]'::jsonb, 'Also by drinking unpasteurised milk from infected cattle (M. bovis).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('02d41e56-632c-56a1-a2bb-bc331bef779e', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d8b5a943-4382-5a39-a387-231d76544373', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'HIV mainly infects…', '["Liver cells","Neutrophils","T-helper lymphocytes","Red blood cells"]'::jsonb, 'Destroying them weakens the immune system, leading to AIDS.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d8b5a943-4382-5a39-a387-231d76544373', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('af8e6366-e157-5b37-a967-641aa60c18ef', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'Which is a way to control the spread of malaria?', '["BCG vaccine","Boiling drinking water","Insecticide-treated mosquito nets","Contact tracing for droplets"]'::jsonb, 'Also draining standing water and antimalarial drugs.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('af8e6366-e157-5b37-a967-641aa60c18ef', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('b3567615-b287-565a-a0c0-e58b9cb234cd', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'Penicillin kills bacteria by…', '["Dissolving their membranes","Destroying their circular DNA and plasmids","Blocking their 70S ribosomes so no proteins can be made at all","Stopping cross-links forming in the peptidoglycan cell wall, so cells burst"]'::jsonb, 'Growing bacteria take in water by osmosis and lyse.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('b3567615-b287-565a-a0c0-e58b9cb234cd', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('6ac9df56-64aa-5b6e-ae3e-c2969f9f1da5', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'Antibiotics don''t work on viruses because viruses…', '["Live outside cells","Have no cell wall or metabolism of their own to target","Contain RNA","Are too small for antibiotics to reach them in the blood"]'::jsonb, 'Antibiotics target bacterial structures and enzymes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('6ac9df56-64aa-5b6e-ae3e-c2969f9f1da5', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d9d638e5-53ea-54ae-a043-d994a5fe8126', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'Antibiotic resistance spreads when…', '["Patients finish their full course","A mutation gives resistance and those bacteria survive antibiotics and reproduce","Viruses become resistant","Antibiotics cause bacteria to become resistant on purpose"]'::jsonb, 'Natural selection; plasmids can also pass the gene between bacteria.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d9d638e5-53ea-54ae-a043-d994a5fe8126', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '11', 'Immunity', 10) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('8dd67466-5841-59b7-a3d3-3d8dc8becd21', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '11.1', 'The immune system', 0, '## Self and non-self
Every cell has **antigens** (glycoproteins) on its surface. The immune system recognises **non-self** antigens (pathogens, transplants, toxins).

## Phagocytes (non-specific)
- **Neutrophils**: arrive first, engulf (phagocytosis), digest with lysosome enzymes, die.
- **Macrophages**: longer-lived; engulf and **present antigens** to lymphocytes.

## Lymphocytes (specific)
| Cell | Role |
|---|---|
| **B lymphocytes** | Clonal selection and expansion → **plasma cells** (secrete antibodies) and **memory B cells** |
| **T-helper** | Release **cytokines** that stimulate B cells, T-killers and macrophages |
| **T-killer** | Destroy infected or cancerous body cells |
| **Memory cells** | Stay in the blood for years |

## Primary vs secondary response
First exposure: slow, few antibodies (days). Second exposure: memory cells → **faster, larger, longer** response, often before symptoms = **immunity**.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('8868d966-fbfd-5906-a3e1-552c49af8454', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '11.2', 'Antibodies and vaccination', 1, '## Antibody structure
Y-shaped protein: 2 heavy + 2 light chains held by **disulfide bonds**. **Variable regions** (tips) form two identical **antigen-binding sites**; **constant region** binds to phagocytes; **hinge** gives flexibility. Antibodies agglutinate pathogens, neutralise toxins and mark cells for phagocytes.

## Monoclonal antibodies
1. Inject a mouse with the antigen → B cells make the antibody.
2. Fuse B cells with **myeloma** cells → **hybridoma** (divides forever).
3. Select the hybridoma making the right antibody; clone it.
Uses: **diagnosis** (pregnancy tests, locating tumours with a label) and **treatment** (carry drugs to cancer cells; block receptors).

## Types of immunity
| | Natural | Artificial |
|---|---|---|
| **Active** (memory cells, long-lasting) | Catching the disease | **Vaccination** |
| **Passive** (antibodies given, short-lived) | Across placenta, breast milk | Injected antibodies (e.g. antitoxin) |

## Vaccination programmes
A vaccine contains antigens (dead/weakened pathogen, toxoid, or parts) → memory cells. **Herd immunity**: vaccinating enough people stops the pathogen spreading. Problems: antigenic variation, pathogens hiding inside cells, poor storage, many strains. Smallpox was **eradicated** by a worldwide programme.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('8e84bf26-ebeb-599e-a68b-58abde9633cb', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', 'Chapter 11 quiz', 'quiz', 60, 10) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('38ca5807-5c7c-5f21-a7ef-05c8d09dd48f', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'Phagocytes destroy pathogens by…', '["Releasing histamine only","Killing infected body cells by releasing perforin onto them","Making antibodies","Engulfing them and digesting them with lysosome enzymes"]'::jsonb, 'Neutrophils act fast; macrophages also present antigens to lymphocytes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('38ca5807-5c7c-5f21-a7ef-05c8d09dd48f', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('4ec9a294-83bf-59db-a61d-e0ba87251771', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'An antigen is…', '["A protein made by plasma cells to destroy pathogens","A molecule that triggers an immune response","A type of white blood cell","An antibiotic"]'::jsonb, 'Non-self antigens are recognised as foreign.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('4ec9a294-83bf-59db-a61d-e0ba87251771', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('c215dfb5-4a48-5ae1-a17d-0c43284ff159', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'Plasma cells…', '["Release interleukins only","Secrete antibodies","Engulf bacteria","Kill infected cells directly"]'::jsonb, 'They are made from B lymphocytes after clonal expansion.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('c215dfb5-4a48-5ae1-a17d-0c43284ff159', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('31e4d3f7-e274-5bab-a0d1-57ebd5fc8caf', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'T-helper cells…', '["Carry oxygen","Make antibodies","Release cytokines that stimulate B cells and T-killer cells","Engulf pathogens and digest them using enzymes from lysosomes"]'::jsonb, 'That''s why HIV, which destroys them, cripples the immune system.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('31e4d3f7-e274-5bab-a0d1-57ebd5fc8caf', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d46934a4-a3a2-5fae-a33c-141e18304b8d', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'The secondary immune response is faster because…', '["Memory cells are already present","Phagocytes learn","Antibodies from the first response are still there","Pathogens are weaker"]'::jsonb, 'Memory B and T cells divide quickly when they meet the antigen again.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d46934a4-a3a2-5fae-a33c-141e18304b8d', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('78b56d47-bdb2-5ebe-a01c-2320a551e932', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'The variable region of an antibody…', '["Binds to a specific antigen","Is the same in all antibodies","Attaches to phagocytes","Holds the chains together"]'::jsonb, 'Each antibody has two identical antigen-binding sites.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('78b56d47-bdb2-5ebe-a01c-2320a551e932', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1239e1c2-9658-520e-a8ac-810b54b9c8b7', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'Monoclonal antibodies are made by fusing B cells with…', '["T-helper cells taken from the same mouse","Red blood cells","Myeloma (cancer) cells to form hybridomas","Bacteria"]'::jsonb, 'Hybridomas divide indefinitely and make one specific antibody.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1239e1c2-9658-520e-a8ac-810b54b9c8b7', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('25e18e4c-3af4-51cb-a750-be8b637a3269', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '5a6fcd9f-1d96-5c0a-ac72-d6e9b6c967d8', '8e84bf26-ebeb-599e-a68b-58abde9633cb', 'Receiving antibodies through breast milk is…', '["Natural active immunity","Artificial passive immunity","Natural passive immunity","Artificial active immunity"]'::jsonb, 'Passive = antibodies given, no memory cells, short-lived.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('25e18e4c-3af4-51cb-a750-be8b637a3269', 2) on conflict (question_id) do nothing;

-- Generated by scripts/build-seed.mjs: course a-biology only.
insert into courses (id, slug, code, title, tier, exam_label, description, color, icon, sort) values ('18fd0962-b7f2-5484-a142-aa62b7cd4221', 'a-biology', '9700', 'A Level Biology', 'A', 'Cambridge International A Level Biology 9700 · Nov 2028', 'Topics 12–19 (AS content assumed). Paper 4: structured questions (2h). Paper 5: planning, analysis and evaluation (1h15).', '#10b981', 'dna', 11) on conflict (id) do nothing;

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, time_limit_sec, sort) values ('95dc2e59-b6df-5cce-aa4d-fff78d69ffa1', '18fd0962-b7f2-5484-a142-aa62b7cd4221', null, 'A Level Biology Speedrun', 'speedrun', 60, 150, 999) on conflict (id) do nothing;

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('68a752a2-5cac-591b-adf3-0c69ed26a5fd', '18fd0962-b7f2-5484-a142-aa62b7cd4221', null, 'Fix my mistakes', 'review', 0, 1001) on conflict (id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('b490bada-6e0d-5d88-a19e-6f01da3e78f8', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '12', 'Energy and respiration', 0) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('267dc93e-7d0e-51e0-ae54-b22fa034eb6c', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '12.1', 'Energy', 0, '## Why organisms need energy
Active transport, anabolic reactions (making proteins, DNA), movement, nerve impulses, keeping body temperature.

## ATP
Adenine + ribose + 3 phosphates. **ATP → ADP + Pi** releases energy in small manageable amounts; it''s soluble, moves easily in the cell, and is quickly regenerated.
Made by:
- **Substrate-linked phosphorylation** (in glycolysis and Krebs cycle, directly).
- **Chemiosmosis** (ATP synthase, using a proton gradient): in mitochondria and chloroplasts.

## Respiratory substrates
| Substrate | Energy (kJ g⁻¹) | RQ |
|---|---|---|
| Carbohydrate | ~16 | 1.0 |
| Lipid | ~39 | ~0.7 |
| Protein | ~17 | ~0.9 |
Lipids release most energy because they contain more **hydrogen** → more reduced NAD → more ATP.

**RQ = CO₂ produced ÷ O₂ used**. Measure with a **respirometer** (KOH/soda lime absorbs CO₂; the bead moves as O₂ is used).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('6427e0da-ef10-565d-a030-4075b7e4c899', 'b490bada-6e0d-5d88-a19e-6f01da3e78f8', '12.2', 'Respiration', 1, '## Stages of aerobic respiration
| Stage | Where | Main products per glucose |
|---|---|---|
| **Glycolysis** | Cytoplasm | Glucose phosphorylated (2 ATP used) → split into 2 triose phosphate → 2 **pyruvate**; net **2 ATP**, **2 reduced NAD** |
| **Link reaction** | Matrix | Pyruvate → **acetyl CoA** + CO₂ + reduced NAD (×2) |
| **Krebs cycle** | Matrix | Acetyl (2C) + oxaloacetate (4C) → citrate (6C) → back to 4C; per turn: 2 CO₂, 3 reduced NAD, 1 reduced FAD, 1 ATP |
| **Oxidative phosphorylation** | Inner membrane (cristae) | Most ATP |

## Oxidative phosphorylation
1. Reduced NAD and FAD give **electrons** to the **electron transport chain**.
2. Energy released pumps **H⁺** into the intermembrane space → proton gradient.
3. H⁺ diffuse back through **ATP synthase** → ADP + Pi → ATP (**chemiosmosis**).
4. **Oxygen** is the final electron acceptor → water.
Mitochondria: folded **cristae** (large surface for ETC and ATP synthase).

## Anaerobic respiration
No O₂ → ETC stops → reduced NAD builds up. NAD is regenerated so glycolysis can continue (2 ATP only):
- **Mammals**: pyruvate → **lactate** (oxygen debt later).
- **Yeast/plants**: pyruvate → **ethanol** + CO₂.
**Rice** in flooded fields: **aerenchyma** (air spaces) carry O₂ to roots; roots tolerate ethanol (more alcohol dehydrogenase).

## Practicals
Redox indicators **DCPIP** or **methylene blue** (decolourise when reduced) show the rate of respiration in yeast at different temperatures or substrates.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);
