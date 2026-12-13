-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 5 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e689a6b9-b26e-534b-a2e1-19832f41ae06', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'Mammals have a double circulation, meaning blood…', '["Has two types of cells","Flows in two directions in each vessel","Is pumped by two separate hearts, one for the lungs and one for the body","Passes through the heart twice in one complete circuit"]'::jsonb, 'Pulmonary circuit (lungs) and systemic circuit (body).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e689a6b9-b26e-534b-a2e1-19832f41ae06', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e49b5723-83d4-5cea-ab9b-a5dba80056b2', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'Arteries have thick walls with elastic tissue because…', '["They allow exchange of substances with the tissues through their walls","Blood flows slowly in them","They contain valves","They carry blood at high pressure and must stretch and recoil"]'::jsonb, 'Elastic recoil also smooths the blood flow.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e49b5723-83d4-5cea-ab9b-a5dba80056b2', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('72023c51-f436-5166-a653-b639ae53572e', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'Tissue fluid forms because…', '["Red blood cells burst","Large plasma proteins leave the blood and pull water out after them","Veins push fluid out","Hydrostatic pressure at the arterial end forces fluid out of capillaries"]'::jsonb, 'Large plasma proteins stay in the blood, keeping its water potential lower so some fluid returns at the venous end.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('72023c51-f436-5166-a653-b639ae53572e', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('77f3093d-1206-57a8-a86f-641a2ae9eb69', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'Most carbon dioxide is carried in the blood as…', '["Dissolved CO₂ in the plasma, without being changed into other ions","Hydrogencarbonate ions in the plasma","Carbonic acid in red cells","Carbaminohaemoglobin"]'::jsonb, 'Carbonic anhydrase in red blood cells speeds up CO₂ + H₂O → H₂CO₃ → H⁺ + HCO₃⁻.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('77f3093d-1206-57a8-a86f-641a2ae9eb69', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('ba055873-99e1-510c-a3ca-b55111c993c4', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'The chloride shift is…', '["Cl⁻ leaving the plasma and diffusing into the tissues","Cl⁻ moving into red blood cells as HCO₃⁻ moves out","Cl⁻ binding to haemoglobin","Cl⁻ replacing O₂ in haemoglobin"]'::jsonb, 'It keeps the charge balanced inside red blood cells.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('ba055873-99e1-510c-a3ca-b55111c993c4', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1ab965d6-d67a-5b6f-adee-04ce3db50094', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'The Bohr shift moves the oxygen dissociation curve to the right because…', '["Haemoglobin is destroyed","Temperature falls","More CO₂ lowers haemoglobin''s affinity for oxygen, releasing more O₂ to respiring tissues","Less CO₂ makes haemoglobin hold on to its oxygen more tightly in respiring tissues"]'::jsonb, 'H⁺ from carbonic acid binds to haemoglobin, forming haemoglobinic acid.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1ab965d6-d67a-5b6f-adee-04ce3db50094', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('c8fe2f3b-74f5-5935-a233-7fe2116e314b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'The cardiac impulse starts at the…', '["Bundle of His","Purkyne tissue","Sinoatrial node (SAN)","Atrioventricular node (AVN)"]'::jsonb, 'The SAN is the pacemaker in the right atrium wall.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('c8fe2f3b-74f5-5935-a233-7fe2116e314b', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('6f783d07-09ce-56a4-a122-69b2387c3026', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', '7ea4e686-740d-5eca-a7ef-e00d74421afb', 'The left ventricle wall is thicker than the right because…', '["It receives blood from the lungs","It pumps blood around the whole body at higher pressure","It contains the pacemaker","It holds a much larger volume of blood than the right ventricle"]'::jsonb, 'The right ventricle only pumps to the nearby lungs (lower pressure protects the alveoli).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('6f783d07-09ce-56a4-a122-69b2387c3026', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('d39cc8bd-2222-5a99-a428-f230b9ea1643', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '9', 'Gas exchange', 8) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('dfb0fc4b-5d82-5238-a9c5-0ad3391dda37', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', '9.1', 'The gas exchange system', 0, '## The airways
Trachea → bronchi → bronchioles → **alveoli**.

| Tissue | Trachea | Bronchi | Bronchioles | Alveoli |
|---|---|---|---|---|
| Cartilage | C-shaped rings | Plates | None | None |
| Ciliated epithelium | Yes | Yes | Yes (larger ones) | No |
| Goblet cells | Yes | Yes | Few/none | No |
| Smooth muscle | Yes | Yes | Yes | No |
| Elastic fibres | Yes | Yes | Yes | Yes |

**Functions**: cartilage holds airways open · goblet cells make mucus to trap particles · cilia sweep mucus up · smooth muscle controls diameter · elastic fibres stretch and recoil.
You need to recognise these in photomicrographs.

## Alveoli and gas exchange
- **Large surface area** (millions of alveoli), **thin** squamous epithelium + capillary wall (short diffusion distance), dense **capillary network**, **ventilation** keeps fresh air coming → steep concentration gradients.
- O₂ diffuses into the blood; CO₂ diffuses out into the alveolus.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('cb910436-26de-5ec6-a40d-94c3993d9dec', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'Chapter 9 quiz', 'quiz', 60, 8) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('fa664095-af66-5a96-aa28-415efe725eee', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Cartilage in the trachea…', '["Exchanges gases","Produces mucus","Keeps the airway open during breathing","Moves mucus upwards towards the throat"]'::jsonb, 'C-shaped rings let the oesophagus expand when swallowing.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('fa664095-af66-5a96-aa28-415efe725eee', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('c9e06394-235b-5dea-a31a-36b8f1822207', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Goblet cells…', '["Secrete mucus that traps dust and pathogens","Exchange oxygen","Contract to narrow the airway when irritants are breathed in","Beat to move mucus"]'::jsonb, 'Ciliated epithelium then sweeps the mucus up to the throat.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('c9e06394-235b-5dea-a31a-36b8f1822207', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('ba20e14f-b550-5777-a81f-188efe61b416', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Smooth muscle in the bronchioles can…', '["Contract to narrow the airway","Exchange gases","Trap bacteria","Make surfactant"]'::jsonb, 'It controls airflow; there is no cartilage in small bronchioles.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('ba20e14f-b550-5777-a81f-188efe61b416', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('3d9ae8ca-dedb-5ccd-a9bb-32a69148c558', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Elastic fibres in the alveoli…', '["Absorb oxygen and pass it directly to red blood cells","Kill bacteria","Stretch when breathing in and recoil to help push air out","Secrete mucus"]'::jsonb, 'Recoil helps expiration and stops alveoli bursting.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('3d9ae8ca-dedb-5ccd-a9bb-32a69148c558', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('95be4e4c-d2e1-5952-a579-d8a43ed58728', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Which feature does NOT help gas exchange in alveoli?', '["Good blood supply","Thick walls","Short diffusion distance","Large surface area"]'::jsonb, 'Walls are one squamous cell thick for a short diffusion path.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('95be4e4c-d2e1-5952-a579-d8a43ed58728', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('9ae89742-08a8-5c6b-a1c7-21ebdd5e8049', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'A steep concentration gradient for oxygen in the alveoli is maintained by…', '["Cartilage","Ventilation and constant blood flow","Goblet cells","Mucus production in the bronchi"]'::jsonb, 'Fresh air comes in and oxygenated blood is carried away.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('9ae89742-08a8-5c6b-a1c7-21ebdd5e8049', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('c612c42b-b6c7-5fe0-ade6-69c3685ff5df', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Ciliated epithelium is found in the…', '["Trachea and bronchi","Alveoli","Capillaries","Smallest bronchioles only"]'::jsonb, 'Cilia sweep mucus away from the lungs.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('c612c42b-b6c7-5fe0-ade6-69c3685ff5df', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5740a691-38de-5f06-a596-512b2d5e9de1', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', 'd39cc8bd-2222-5a99-a428-f230b9ea1643', 'cb910436-26de-5ec6-a40d-94c3993d9dec', 'Alveolar walls are made of…', '["Ciliated epithelium","Squamous epithelium","Cartilage","Smooth muscle"]'::jsonb, 'Flat, thin cells give a short diffusion distance.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5740a691-38de-5f06-a596-512b2d5e9de1', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '10', 'Infectious diseases', 9) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('df65a669-7b8a-5084-a08e-ec1b976b8b82', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '10.1', 'Infectious diseases', 0, '## Four diseases
| Disease | Pathogen | Transmission | Prevention and control |
|---|---|---|---|
| **Cholera** | *Vibrio cholerae* (bacterium) | Water/food contaminated with faeces | Clean water, sewage treatment, hygiene, oral rehydration, vaccine |
| **Malaria** | *Plasmodium* (protoctist) | **Female Anopheles mosquito** (vector) | Nets, insecticides, draining standing water, antimalarial drugs |
| **TB** | *Mycobacterium tuberculosis* / *M. bovis* | Airborne droplets; unpasteurised milk | **BCG** vaccine, contact tracing, isolation, long antibiotic courses (DOTS), pasteurisation |
| **HIV/AIDS** | Human immunodeficiency virus | Sexual fluids, blood (needles, transfusion), mother to baby | Condoms, screening blood, clean needles, antiretroviral drugs |

**Infectious** disease = caused by a pathogen and passed between people.
You don''t need the malaria life cycle in detail. Know why these diseases are hard to control (e.g. malaria parasite inside red blood cells and liver; TB in poor housing with HIV).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('7dcb2365-9035-5b92-a2c3-924edf1fad8b', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '10.2', 'Antibiotics', 1, '## How penicillin works
Bacteria build their **peptidoglycan** cell walls with cross-links. Penicillin **inhibits the enzymes** that make the cross-links, so as bacteria grow, the walls are weak and the cells **burst by osmosis**. Works only on growing bacteria.

## Why not viruses?
Viruses have no cell wall, no ribosomes and no metabolism of their own, so there is nothing for antibiotics to target.

## Antibiotic resistance
1. A random **mutation** gives one bacterium resistance (e.g. an enzyme that breaks down penicillin).
2. Antibiotics kill the others → **selection pressure**.
3. Resistant bacteria survive and reproduce → the allele becomes common.
4. Genes on **plasmids** can pass to other bacteria (horizontal transmission).

**Reduce it**: only prescribe when needed, finish the full course, don''t use in animal feed routinely, hygiene in hospitals.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('35422a25-f4a4-5a20-a0ae-87e2414cffb9', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', 'Chapter 10 quiz', 'quiz', 60, 9) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1f5f4cb8-3fdb-5e4b-afb8-bc54fb72a8c7', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'The pathogen that causes cholera is…', '["Mycobacterium tuberculosis","Plasmodium, a protoctist","Vibrio cholerae, a bacterium","A virus"]'::jsonb, 'Spread through water or food contaminated with faeces.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1f5f4cb8-3fdb-5e4b-afb8-bc54fb72a8c7', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('48f9dc68-ad08-58b5-a57a-2a3358824b5b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '264e1aa1-7c10-5f48-ab3f-56c47f2eb1de', '35422a25-f4a4-5a20-a0ae-87e2414cffb9', 'Malaria is transmitted by…', '["Contaminated water","Sexual contact","Droplets in the air","Female Anopheles mosquitoes"]'::jsonb, 'The vector carries Plasmodium between people.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;
