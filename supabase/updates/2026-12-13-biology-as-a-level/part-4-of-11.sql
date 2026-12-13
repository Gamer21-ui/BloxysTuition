-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 4 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('878ea58b-a6a3-55e9-a4fd-b09b24f6e8ee', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'Nucleotides are joined in a strand by…', '["Phosphodiester bonds","Hydrogen bonds","Glycosidic bonds only","Peptide bonds"]'::jsonb, 'Between the phosphate of one nucleotide and the sugar of the next.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('878ea58b-a6a3-55e9-a4fd-b09b24f6e8ee', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1ba7893d-d645-5efb-a2c5-b7d697fbbdbb', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'DNA replication is semi-conservative, meaning…', '["Both strands of each new molecule are made from new nucleotides","The original molecule stays intact","Each new molecule has one original strand and one new strand","Only one strand is copied"]'::jsonb, 'Shown by Meselson and Stahl''s experiment with nitrogen isotopes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1ba7893d-d645-5efb-a2c5-b7d697fbbdbb', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('6c66e197-9030-5223-a26c-224b33eff2ce', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'DNA polymerase…', '["Unwinds the helix by breaking hydrogen bonds between the bases","Makes mRNA","Joins new nucleotides to the growing strand in the 5''→3'' direction","Joins Okazaki fragments"]'::jsonb, 'Ligase joins the fragments on the lagging strand.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('6c66e197-9030-5223-a26c-224b33eff2ce', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1bd7b479-bad5-59dc-a524-4b24c16ee059', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'Transcription produces…', '["mRNA, using the DNA template strand","Two DNA molecules","A polypeptide","tRNA, using the mRNA as a template in the ribosome"]'::jsonb, 'RNA polymerase makes it in the nucleus.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1bd7b479-bad5-59dc-a524-4b24c16ee059', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('941f072b-03b0-56c2-a730-40711d0669ae', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'The anticodon is found on…', '["DNA","mRNA","The ribosome''s large subunit","tRNA"]'::jsonb, 'It pairs with the complementary codon on mRNA.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('941f072b-03b0-56c2-a730-40711d0669ae', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d0dda51e-fb50-52c4-ad68-4b0e905dae9a', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8d95fcf4-94a7-5fb8-ae9e-cdfea593bddc', '3c41d7bc-d466-5312-a272-aa76bc5f7560', 'A deletion of one base usually has a large effect because it…', '["Never changes the protein","Only ever changes one amino acid in the polypeptide","Causes a frameshift, changing every codon after it","Stops transcription"]'::jsonb, 'Substitutions often change only one amino acid, or none (the code is degenerate).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d0dda51e-fb50-52c4-ad68-4b0e905dae9a', 2) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('04848ac8-c698-53fb-adde-8783debf3252', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '7', 'Transport in plants', 6) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('12e713f5-0ae0-5c39-ae70-5ca8b9541d0f', '04848ac8-c698-53fb-adde-8783debf3252', '7.1', 'Structure of transport tissues', 0, '## Plan diagrams
Draw **tissue layers only** (no individual cells) for transverse sections of a herbaceous dicot **stem**, **root** and **leaf**. In the stem, vascular bundles form a ring; in the root, xylem forms a central star with phloem between its arms.

## Xylem
- **Vessel elements**: dead, no end walls or cytoplasm → continuous tube; walls thickened with **lignin** (strength, waterproof); **pits** let water move sideways.
- Carries water and mineral ions **upwards**.

## Phloem
- **Sieve tube elements**: living, little cytoplasm, no nucleus; **sieve plates** between them.
- **Companion cells**: nucleus, many **mitochondria**, linked by **plasmodesmata** → provide ATP for loading.
- Carries assimilates (mainly **sucrose**, amino acids) **up or down**.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('539cf3a7-1c84-5f97-a359-f82df913a967', '04848ac8-c698-53fb-adde-8783debf3252', '7.2', 'Transport mechanisms', 1, '## Water from soil to leaf
1. Root hairs take in water by **osmosis** (high SA).
2. Across the root by the **apoplast** (cell walls) or **symplast** (cytoplasm via plasmodesmata) pathways.
3. At the **endodermis**, the **Casparian strip** (suberin) blocks the apoplast → water enters the symplast, so the plant controls mineral entry.
4. Into the xylem, then up by **cohesion–tension**: evaporation from leaves (**transpiration**) pulls a continuous water column, held by **hydrogen bonds** (cohesion) and adhesion to walls.

## Transpiration
Evaporation from mesophyll cell surfaces, diffusion of water vapour out through **stomata**.
Increased by: higher temperature, light (stomata open), wind; decreased by: high humidity. Measured with a **potometer** (measures water **uptake**).

## Xerophytes
Thick waxy cuticle, sunken stomata, rolled leaves, hairs, fewer/smaller leaves (spines), deep or wide roots: all reduce water loss.

## Translocation (mass flow)
1. At the **source**, H⁺ is actively pumped out of companion cells (ATP); H⁺ flows back with sucrose through **co-transporters**.
2. Sucrose moves into sieve tubes → **low water potential** → water enters by osmosis → **high hydrostatic pressure**.
3. At the **sink**, sucrose is removed (used or stored) → pressure falls.
4. Sap flows down the **pressure gradient** from source to sink.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('7e296f06-d907-5737-abb4-6a56640d50bc', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', 'Chapter 7 quiz', 'quiz', 60, 6) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('dd2cd890-2b79-56a6-ac09-21ce9a922bed', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Xylem vessel elements are adapted by having…', '["Thin cellulose walls only","Sieve plates and companion cells beside them","A nucleus and many mitochondria to provide ATP for pumping water","No end walls, no cytoplasm and lignified walls"]'::jsonb, 'A continuous hollow tube, strengthened by lignin so it doesn''t collapse under tension.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('dd2cd890-2b79-56a6-ac09-21ce9a922bed', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('b024f00e-80a4-58f8-ac61-bd442010ab35', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Companion cells…', '["Have no nucleus","Are dead at maturity","Transport water and mineral ions up the stem","Provide ATP for loading sucrose into sieve tubes"]'::jsonb, 'They have many mitochondria and are linked to sieve tube elements by plasmodesmata.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('b024f00e-80a4-58f8-ac61-bd442010ab35', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('094a6272-943b-5242-a4b1-e42655a5b37a', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'The Casparian strip forces water to…', '["Leave the apoplast and enter the symplast at the endodermis","Stay in the cell walls all the way into the xylem without crossing a membrane","Move into the phloem","Evaporate"]'::jsonb, 'It is a band of suberin in the endodermis cell walls, impermeable to water.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('094a6272-943b-5242-a4b1-e42655a5b37a', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7a45f732-287a-52ac-a534-6f30109899b1', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Cohesion–tension: water moves up the xylem because…', '["Active transport pumps it upwards through the xylem vessels","Transpiration pulls a continuous column held together by hydrogen bonds","Phloem pushes it upwards","Root pressure alone pushes it up"]'::jsonb, 'Water molecules stick together (cohesion) and to the xylem walls (adhesion).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7a45f732-287a-52ac-a534-6f30109899b1', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('0cf720eb-b238-5787-ad30-0e5bbda97d64', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Which factor increases the rate of transpiration?', '["Higher temperature","Higher humidity","Still air","Lower light intensity"]'::jsonb, 'Warmer air increases evaporation and diffusion of water vapour.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('0cf720eb-b238-5787-ad30-0e5bbda97d64', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('9e6fd10a-b006-5aae-ad02-1170494bba41', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'A xerophyte adaptation is…', '["Many stomata on the upper surface","Large, thin leaves","No cuticle","Sunken stomata in rolled leaves"]'::jsonb, 'Trapping humid air reduces the water potential gradient, so less water is lost.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('9e6fd10a-b006-5aae-ad02-1170494bba41', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5e05cfdf-1170-5b0b-afc1-30f80614bcc1', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Assimilates such as sucrose move in the phloem from…', '["Xylem to phloem","Sink to source","Source to sink","Roots to leaves only"]'::jsonb, 'Sources: photosynthesising leaves or storage organs releasing sugars. Sinks: growing regions, roots, fruits.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5e05cfdf-1170-5b0b-afc1-30f80614bcc1', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('37ac9289-f882-5831-aa2f-381668c61d0f', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '04848ac8-c698-53fb-adde-8783debf3252', '7e296f06-d907-5737-abb4-6a56640d50bc', 'Sucrose is loaded into companion cells using…', '["Proton pumps and co-transporter proteins","Osmosis","Simple diffusion down a concentration gradient from mesophyll cells","The Casparian strip"]'::jsonb, 'H⁺ is pumped out using ATP; it diffuses back in with sucrose through a co-transporter.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('37ac9289-f882-5831-aa2f-381668c61d0f', 0) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('53c1819d-1174-5c4a-a222-ea518d8619f5', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '8', 'Transport in mammals', 7) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('e49fd0ef-bc86-5f23-a968-59e7f491a066', '53c1819d-1174-5c4a-a222-ea518d8619f5', '8.1', 'The circulatory system', 0, '## Closed double circulation
- **Pulmonary**: heart → lungs → heart. **Systemic**: heart → body → heart.
- Keeps high pressure to the body while the lungs get gentler flow.

## Blood vessels
| | Artery | Vein | Capillary |
|---|---|---|---|
| Wall | Thick, elastic + smooth muscle | Thin, little elastic | One cell thick (endothelium) |
| Lumen | Narrow | Wide | Just fits a red blood cell |
| Valves | No (except aorta/pulmonary base) | Yes | No |
| Pressure | High, pulsing | Low | Falling |

## Blood
Red blood cells (no nucleus, biconcave, haemoglobin), neutrophils (lobed nucleus, phagocytes), lymphocytes (large round nucleus), monocytes (become macrophages), plasma.

## Tissue fluid
At the **arterial end**, hydrostatic pressure > osmotic effect → plasma (minus large proteins) is forced out. At the **venous end**, pressure is lower and water returns by osmosis. Extra fluid drains into **lymph**.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('29080f5b-f646-558b-ab60-2c774fdaa669', '53c1819d-1174-5c4a-a222-ea518d8619f5', '8.2', 'Transport of oxygen and carbon dioxide', 1, '## Oxygen transport
Haemoglobin + O₂ ⇌ oxyhaemoglobin (each Hb carries up to 4 O₂).
**Oxygen dissociation curve** is **S-shaped**: once one O₂ binds, the shape changes and the next bind more easily (cooperative binding). Loads in the lungs (high pO₂), unloads in tissues (low pO₂).

## Carbon dioxide transport
- ~85% as **HCO₃⁻** in plasma; some as **carbaminohaemoglobin**; a little dissolved.
- In red cells, **carbonic anhydrase**: CO₂ + H₂O → H₂CO₃ → H⁺ + HCO₃⁻.
- HCO₃⁻ diffuses out; **Cl⁻ moves in** (the **chloride shift**).
- H⁺ binds to haemoglobin → **haemoglobinic acid** → buffers the blood **and** makes Hb release O₂.

## The Bohr shift
More CO₂ (respiring tissue) → curve moves **right** → lower affinity → **more O₂ released** where it''s needed most.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('b37a7039-7096-5a50-a7a4-e4053a01360f', '53c1819d-1174-5c4a-a222-ea518d8619f5', '8.3', 'The heart', 2, '## Structure
Right side: deoxygenated blood (vena cava → right atrium → right ventricle → pulmonary artery). Left side: oxygenated (pulmonary vein → left atrium → left ventricle → **aorta**). **Atrioventricular valves** (tricuspid, bicuspid) and **semilunar valves** stop backflow. The septum separates the sides.
**Left ventricle** wall is thickest: it pumps blood around the whole body.

## Cardiac cycle (~0.8 s)
1. **Atrial systole**: atria contract → blood into ventricles.
2. **Ventricular systole**: ventricles contract → pressure closes AV valves, opens semilunar valves → blood into arteries.
3. **Diastole**: muscle relaxes, semilunar valves close, heart refills.
Valves open and close because of **pressure differences**. Learn to read the pressure graphs: where the lines cross = a valve opens or closes.

## Control (myogenic)
1. **SAN** (pacemaker) sends a wave of excitation across the atria → they contract.
2. Non-conducting tissue stops it reaching the ventricles directly; the **AVN** delays it (~0.1 s) so atria finish emptying.
3. Through the **Purkyne tissue** in the septum to the **apex**, then upwards → ventricles contract from the bottom up.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('7ea4e686-740d-5eca-a7ef-e00d74421afb', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '53c1819d-1174-5c4a-a222-ea518d8619f5', 'Chapter 8 quiz', 'quiz', 60, 7) on conflict (id) do nothing;
