-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('31f9c6ba-0f0e-5b88-a176-fc212172c8b8', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '88273c39-2749-5c27-ace8-9bc9b3c0496f', '1d818218-6824-537c-aefd-033a17ce795a', 'Cellulose is made of…', '["α-glucose joined by 1,4 and 1,6 glycosidic bonds","Amino acids joined by peptide bonds","Fatty acids and glycerol","β-glucose joined by 1,4 glycosidic bonds"]'::jsonb, 'Alternate β-glucose molecules are flipped, forming straight chains held together by hydrogen bonds into microfibrils.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('31f9c6ba-0f0e-5b88-a176-fc212172c8b8', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('626e654a-6278-5cf0-ade6-30c3b9749c1b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '88273c39-2749-5c27-ace8-9bc9b3c0496f', '1d818218-6824-537c-aefd-033a17ce795a', 'A triglyceride consists of…', '["Glycerol, two fatty acids and a phosphate group","Three glucose molecules joined by glycosidic bonds","One glycerol and three fatty acids joined by ester bonds","Amino acids joined by peptide bonds"]'::jsonb, 'Phospholipids have one fatty acid replaced by a phosphate group.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('626e654a-6278-5cf0-ade6-30c3b9749c1b', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('287440c7-7296-5c43-a390-96296f090a7d', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '88273c39-2749-5c27-ace8-9bc9b3c0496f', '1d818218-6824-537c-aefd-033a17ce795a', 'The tertiary structure of a protein is held together by…', '["Ester bonds","Glycosidic bonds between the R groups of every amino acid","Hydrogen, ionic and disulfide bonds and hydrophobic interactions","Peptide bonds between amino acids only"]'::jsonb, 'Peptide bonds hold the primary structure; the other bonds fold it into a 3D shape.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('287440c7-7296-5c43-a390-96296f090a7d', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('eaa360b4-aadc-5272-a897-23ac45469ca2', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '88273c39-2749-5c27-ace8-9bc9b3c0496f', '1d818218-6824-537c-aefd-033a17ce795a', 'Haemoglobin is an example of…', '["A polysaccharide","A fibrous structural protein made of three polypeptide chains","A lipid","A globular protein with quaternary structure"]'::jsonb, 'Four polypeptides (2α, 2β), each with a haem group containing iron.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('eaa360b4-aadc-5272-a897-23ac45469ca2', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('9d5bab14-731d-5c41-a09b-84087a7f061f', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '88273c39-2749-5c27-ace8-9bc9b3c0496f', '1d818218-6824-537c-aefd-033a17ce795a', 'Water''s high specific heat capacity means it…', '["Is less dense as a liquid than as ice","Resists rapid changes in temperature","Evaporates very easily at body temperature","Is a poor solvent for ions"]'::jsonb, 'Hydrogen bonds absorb a lot of energy, so habitats and bodies stay thermally stable.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('9d5bab14-731d-5c41-a09b-84087a7f061f', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('1c84d053-1d63-5f80-ad64-f7903217e10c', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '3', 'Enzymes', 2) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('a19c7826-dc06-5403-ae04-b41e6b16d175', '1c84d053-1d63-5f80-ad64-f7903217e10c', '3.1', 'Mode of action of enzymes', 0, '## How enzymes work
- Globular proteins with an **active site** complementary to a specific substrate → **specificity**.
- Form an **enzyme–substrate complex** → **lower activation energy** → products released, enzyme unchanged.
- **Lock and key**: rigid active site, exact fit. **Induced fit**: the active site changes shape slightly as the substrate binds (better model).
- Intracellular (e.g. catalase) and extracellular (e.g. amylase in saliva).

## Measuring rate
- **Product appearing**: catalase → volume of O₂ collected per minute.
- **Substrate disappearing**: amylase → starch–iodine colour fading, timed or with a **colorimeter**.
- Rate = 1 ÷ time, or the **initial rate** = gradient of the tangent at time 0.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('80fb893b-c1bd-5997-ab22-b915dc2adca2', '1c84d053-1d63-5f80-ad64-f7903217e10c', '3.2', 'Factors that affect enzyme action', 1, '## Factors
| Factor | Effect |
|---|---|
| Temperature | Rises to an **optimum** (more kinetic energy, more collisions), then falls sharply as the enzyme **denatures** |
| pH | Optimum pH; away from it, ionic and hydrogen bonds break → active site changes. Use **buffers** to control pH |
| Enzyme concentration | Rate rises in proportion (if substrate is in excess) |
| Substrate concentration | Rate rises then levels off at **Vmax** (all active sites occupied) |

## Vmax and Km
- **Vmax** = maximum rate. **Km** (Michaelis–Menten constant) = substrate concentration at **½ Vmax**.
- **Low Km = high affinity** for the substrate.

## Inhibitors
| | Competitive | Non-competitive |
|---|---|---|
| Binds | Active site (similar shape to substrate) | Elsewhere, changing the active site |
| More substrate | Overcomes it | Doesn''t help |
| Vmax | Unchanged | Lower |
| Km | Higher | Unchanged |

## Immobilised enzymes
Trapped in **alginate** beads: reusable, product not contaminated, often more stable. Used e.g. in lactose-free milk (lactase).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', 'Chapter 3 quiz', 'quiz', 60, 2) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7932ed1c-24ec-585b-a86d-cae0b3f2c979', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'Enzymes speed up reactions by…', '["Being used up in the reaction","Lowering the activation energy","Increasing the energy of the products","Raising the temperature"]'::jsonb, 'Enzymes are biological catalysts: unchanged at the end.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7932ed1c-24ec-585b-a86d-cae0b3f2c979', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5e932a75-48be-5c01-a124-b21a55c8464a', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'The induced-fit hypothesis states that…', '["Enzymes change the shape of the products after they are released","The active site is rigid and fits the substrate exactly","Substrates can bind anywhere on the enzyme","The active site changes shape slightly as the substrate binds"]'::jsonb, 'Binding moulds the active site around the substrate, putting strain on bonds.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5e932a75-48be-5c01-a124-b21a55c8464a', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1c4cb9c4-a1b4-5123-ae59-9dd3452dd47b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'Above the optimum temperature, rate falls because…', '["There is less substrate","Enzymes stop being produced by the cell when it gets too hot","Molecules move more slowly and collide less often","Bonds holding the tertiary structure break and the active site changes shape"]'::jsonb, 'The enzyme denatures, so fewer enzyme–substrate complexes form.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1c4cb9c4-a1b4-5123-ae59-9dd3452dd47b', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('bb7a77cb-a0ab-5be6-a614-cd0a40377c3b', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'Km is…', '["The enzyme concentration","The maximum rate of reaction when all active sites are occupied","The optimum temperature","The substrate concentration at half Vmax"]'::jsonb, 'A low Km means high affinity for the substrate.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('bb7a77cb-a0ab-5be6-a614-cd0a40377c3b', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('32f8a7d1-afc5-5739-a1d6-1cc37b94a50c', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'A competitive inhibitor…', '["Binds elsewhere on the enzyme and changes the active site''s shape","Has a similar shape to the substrate and binds to the active site","Permanently destroys the enzyme","Increases Vmax"]'::jsonb, 'Adding more substrate outcompetes it, so Vmax can still be reached; Km rises.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('32f8a7d1-afc5-5739-a1d6-1cc37b94a50c', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('ac111414-f612-5daf-abcd-0b89ec5aa53f', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'A non-competitive inhibitor…', '["Binds to the active site","Lowers Vmax, and extra substrate does not overcome it","Speeds up the reaction","Raises Km only, leaving Vmax unchanged at high substrate concentrations"]'::jsonb, 'It binds at another site and distorts the active site.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('ac111414-f612-5daf-abcd-0b89ec5aa53f', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e2d3e819-2e32-58cc-a59b-f553c51280f2', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'Immobilised enzymes in alginate beads are useful because…', '["They can be reused and don''t contaminate the product","They need no substrate","They never denature, at any temperature or pH","They always work faster than enzymes free in solution"]'::jsonb, 'They are also often more stable at extreme temperatures or pH.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e2d3e819-2e32-58cc-a59b-f553c51280f2', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('28a88b1d-d819-5d8b-aeb3-861c9b6c0f68', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '1c84d053-1d63-5f80-ad64-f7903217e10c', '8080ad17-42e8-5bfa-aeb3-9d5e7a5d86b3', 'Rate of catalase activity can be measured by…', '["Collecting the oxygen produced over time","Measuring how quickly starch disappears with iodine solution","Counting the enzyme molecules","Adding Benedict''s reagent"]'::jsonb, 'Catalase breaks down hydrogen peroxide into water and oxygen.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('28a88b1d-d819-5d8b-aeb3-861c9b6c0f68', 0) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('6545e77a-f0cd-5eb2-ae3b-9e223194f893', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '4', 'Cell membranes and transport', 3) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('9c20e3d6-df5e-5dc7-ae38-d5235371d79b', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', '4.1', 'Fluid mosaic membranes', 0, '## The fluid mosaic model
- **Phospholipid bilayer**: hydrophilic heads outward, hydrophobic tails inside → a barrier to polar molecules and ions.
- **Proteins**: **channel** proteins (pores for ions), **carrier** proteins (change shape), **receptors**, enzymes.
- **Cholesterol**: regulates **fluidity** and stability.
- **Glycolipids and glycoproteins**: carbohydrate chains on the outside for **cell recognition**, receptors and cell adhesion.

## Cell signalling
1. A **ligand** (e.g. a hormone) binds to a specific **receptor**.
2. This triggers a change inside the cell, often via a **second messenger** (e.g. cAMP), causing an amplified response.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('fd892f27-0e5c-54bf-a2bd-dc997cd01de1', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', '4.2', 'Movement into and out of cells', 1, '## Movement across membranes
| Process | Gradient | Energy | Proteins |
|---|---|---|---|
| Diffusion | Down | Passive | None (small, non-polar, e.g. O₂, CO₂) |
| Facilitated diffusion | Down | Passive | Channel or carrier |
| Osmosis | Water, high → low water potential | Passive | (aquaporins) |
| Active transport | **Against** | **ATP** | Carrier proteins (pumps) |
| Endocytosis / exocytosis | Bulk | **ATP** | Vesicles |

## Osmosis and water potential (ψ)
- Pure water ψ = 0; solutions are **negative**. Water moves from **higher** (less negative) to **lower** (more negative) ψ.
- Animal cells in a low ψ solution shrink (crenate); in high ψ they burst (**lysis**).
- Plant cells: in high ψ become **turgid** (wall stops bursting); in low ψ → **plasmolysis**.
- **Estimate ψ of a tissue**: potato pieces in a range of sucrose solutions, % change in mass vs concentration; where the line crosses 0 = no net movement.

## Surface area : volume
Bigger cells have a **smaller SA:V**, so diffusion is too slow for their needs. Practical: agar cubes with indicator in acid; calculate SA:V for each cube.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('ec3fa89f-4a23-5ec6-a404-406b7175f64c', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'Chapter 4 quiz', 'quiz', 60, 3) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('39af3a37-d8bc-5fdb-abaf-6df270bcae20', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'The fluid mosaic model describes membranes as…', '["A double layer of proteins with a single layer of lipids on the outside","A phospholipid bilayer with proteins scattered through it that can move","A rigid protein layer","A single layer of cholesterol"]'::jsonb, '''Fluid'' = molecules move; ''mosaic'' = proteins scattered like tiles.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('39af3a37-d8bc-5fdb-abaf-6df270bcae20', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('879fd3da-9a3d-5067-acbe-2ba3bb32f361', '4bd862f7-8058-5cbd-a8c2-be088967f2eb', '6545e77a-f0cd-5eb2-ae3b-9e223194f893', 'ec3fa89f-4a23-5ec6-a404-406b7175f64c', 'Cholesterol in membranes…', '["Forms channels","Acts as a receptor for hormones","Regulates fluidity and stability","Carries glucose across the membrane by facilitated diffusion"]'::jsonb, 'It reduces fluidity at high temperatures and stops the membrane becoming too rigid when cold.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('879fd3da-9a3d-5067-acbe-2ba3bb32f361', 2) on conflict (question_id) do nothing;
