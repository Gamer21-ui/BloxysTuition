-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 8 of 11: run the parts in order.

insert into parts (id, chapter_id, number, title, sort, body) values ('e7332056-e706-5fe8-a6d7-7b39ee8baab2', '6860691a-b59c-57e5-a2bf-74123deab10c', '14.2', 'Homeostasis in plants', 1, '## Stomata
Open when **guard cells** take in water and become turgid; close when they lose it. Usually open by day (light) and close at night: a balance between taking in CO₂ and losing water.

## Opening
K⁺ ions pumped into guard cells (driven by a proton pump using ATP) → lower water potential → water enters → turgid → pore opens (thicker inner wall makes them bend).

## Abscisic acid (ABA): closing in drought
1. Water stress → ABA made.
2. ABA binds guard cell receptors → **Ca²⁺** enters (second messenger).
3. Ion channels open → K⁺ and other ions leave → water potential rises → water leaves → guard cells flaccid → **stomata close** → less water lost.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('12e8320b-850f-597c-a59f-5e6e0c419571', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', 'Chapter 14 quiz', 'quiz', 60, 2) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5f55f4db-0869-5e66-ac23-cbfdc76c0308', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Negative feedback…', '["Reverses a change, returning a value to its set point","Has no receptors","Increases a change further, moving it away from the set point","Only occurs in plants"]'::jsonb, 'Example: blood glucose control by insulin and glucagon.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5f55f4db-0869-5e66-ac23-cbfdc76c0308', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('d44057a3-c9f1-5378-a918-70d57c025e28', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Urea is made in the liver by…', '["Respiration of glucose in liver cells","Hydrolysis of glycogen","Filtering blood","Deamination of excess amino acids"]'::jsonb, 'The amine group becomes ammonia, then is converted to less toxic urea in the ornithine cycle.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('d44057a3-c9f1-5378-a918-70d57c025e28', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('101e4479-c3ee-5d1b-a185-c225a45bdfe4', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Ultrafiltration in the glomerulus happens because…', '["ADH opens pores","Active transport pumps water out","The loop of Henle concentrates the blood before it reaches the glomerulus","The afferent arteriole is wider than the efferent, creating high pressure"]'::jsonb, 'Small molecules pass through endothelium pores, the basement membrane and podocytes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('101e4479-c3ee-5d1b-a185-c225a45bdfe4', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('71b6a56b-ab24-5eea-aa4e-f82c6d9ae349', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Most selective reabsorption occurs in the…', '["Glomerulus","Bladder","Collecting duct","Proximal convoluted tubule"]'::jsonb, 'All glucose and amino acids, plus most water and ions. Cells have microvilli and many mitochondria.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('71b6a56b-ab24-5eea-aa4e-f82c6d9ae349', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7b840eea-6445-5988-a121-7348037cbbd8', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'ADH increases water reabsorption by…', '["Closing the loop of Henle so less water reaches the collecting duct","Causing aquaporins to be inserted into collecting duct membranes","Increasing glomerular filtration","Breaking down urea"]'::jsonb, 'Released from the posterior pituitary when blood water potential is low.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7b840eea-6445-5988-a121-7348037cbbd8', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7829ca39-4451-525f-a065-a826fa818a44', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'When blood glucose rises, the pancreas releases…', '["Insulin from β cells","Adrenaline","Glucagon from α cells","ADH"]'::jsonb, 'Insulin increases glucose uptake and glycogenesis.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7829ca39-4451-525f-a065-a826fa818a44', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('91d99696-e349-561b-a836-029a7860b730', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Glucagon works through a second messenger, which is…', '["Insulin","Calcium carbonate","cAMP, activating an enzyme cascade","Glycogen, which binds to receptors on liver cell membranes"]'::jsonb, 'The cascade amplifies the signal, activating glycogen phosphorylase.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('91d99696-e349-561b-a836-029a7860b730', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5eacac70-1fc7-5635-a09e-876c4c4672ba', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6860691a-b59c-57e5-a2bf-74123deab10c', '12e8320b-850f-597c-a59f-5e6e0c419571', 'Abscisic acid causes stomata to close by…', '["Increasing guard cell turgor so the cells bend and the pore closes","Triggering Ca²⁺ entry, so ions leave guard cells and they lose water","Pumping K⁺ into guard cells","Breaking down chlorophyll"]'::jsonb, 'Ca²⁺ acts as a second messenger in the guard cells.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5eacac70-1fc7-5635-a09e-876c4c4672ba', 1) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('f9e7b036-3ee8-594d-a5c4-67818b0f9b41', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '15', 'Control and coordination', 3) on conflict (id) do nothing;

insert into parts (id, chapter_id, number, title, sort, body) values ('cd562a40-9fd1-509b-a195-3cbc8e1ed638', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', '15.1', 'Control and coordination in mammals', 0, '## Nervous vs endocrine
| Nervous | Endocrine |
|---|---|
| Electrical impulses along neurones | Hormones in the blood |
| Fast, short-lived, localised | Slower, longer-lasting, widespread |

## Neurones
**Sensory**, **relay** (intermediate) and **motor** neurones. A **reflex arc**: receptor → sensory → relay → motor → effector. **Myelin sheath** (Schwann cells) with **nodes of Ranvier**.

## Resting and action potentials
- **Resting potential** (−70 mV): Na⁺/K⁺ pump (3 Na⁺ out, 2 K⁺ in); more K⁺ channels open, so K⁺ leaks out.
- **Depolarisation**: stimulus reaches **threshold** → voltage-gated **Na⁺** channels open → Na⁺ rushes in → +30 mV.
- **Repolarisation**: Na⁺ channels close, **K⁺** channels open → K⁺ out.
- **Hyperpolarisation** then back to resting. **Refractory period**: no new action potential → impulses travel one way and are separate.
- **All-or-nothing**: stronger stimuli = **more frequent** impulses, not bigger ones.
- **Saltatory conduction**: impulses jump node to node → much faster. Larger diameter is also faster.

## Cholinergic synapse
1. Action potential arrives → voltage-gated **Ca²⁺** channels open → Ca²⁺ in.
2. Vesicles release **acetylcholine (ACh)** by exocytosis.
3. ACh diffuses across the cleft, binds receptors → Na⁺ channels open → postsynaptic depolarisation.
4. **Acetylcholinesterase** breaks ACh down; products recycled.
Synapses make transmission one-way and allow integration (summation).

## Muscle
**Neuromuscular junction** works like a synapse → action potential spreads along the sarcolemma and T-tubules → **Ca²⁺ released** from the sarcoplasmic reticulum → binds troponin → tropomyosin moves → **myosin heads bind actin**, pivot, pull (power stroke), ATP detaches them → **sarcomere shortens** (sliding filament model).') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into parts (id, chapter_id, number, title, sort, body) values ('4593e5c9-c24e-57ea-ac2b-aae6acc84ab8', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', '15.2', 'Control and coordination in plants', 1, '## Fast plant responses: Venus fly trap
Prey touches **sensitive hairs** twice → action potentials (electrical signals) → H⁺ pumped and water moves → the lobes change shape rapidly and snap shut. Digestive enzymes then break down the prey.

## Auxin and elongation
**Auxin (IAA)** is made in shoot tips → stimulates **proton pumps** → H⁺ into the cell wall → low pH activates **expansins** → loosen the wall → the cell takes in water and **elongates** (the **acid growth** hypothesis).

## Gibberellin and germination (barley)
1. Seed absorbs water → embryo releases **gibberellin**.
2. Gibberellin causes **DELLA proteins** to be broken down, so transcription factors are free.
3. The **aleurone layer** makes **amylase** → starch in the endosperm → maltose → glucose → energy for the growing embryo.') on conflict (id) do update set body = coalesce(parts.body, excluded.body);

insert into quizzes (id, course_id, chapter_id, title, kind, xp_reward, sort) values ('fd80571e-1b21-55c5-a75b-20e6cbb725a8', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'Chapter 15 quiz', 'quiz', 60, 3) on conflict (id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('4bf0f938-b977-5a73-aa92-09d06b59d355', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'Compared with the endocrine system, the nervous system…', '["Has longer-lasting effects","Is faster and more localised","Uses hormones in the blood","Is slower and widespread across many organs"]'::jsonb, 'Nerve impulses travel along neurones to specific effectors.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('4bf0f938-b977-5a73-aa92-09d06b59d355', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('f2aa0227-6acb-51fa-adc8-678cd779d86b', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'The resting potential of about −70 mV is maintained by…', '["The sodium–potassium pump and more K⁺ leaking out","Calcium channels","Sodium ions leaking in faster than they are pumped out","Acetylcholine"]'::jsonb, '3 Na⁺ pumped out for every 2 K⁺ in; membranes are more permeable to K⁺.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('f2aa0227-6acb-51fa-adc8-678cd779d86b', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('4d64975f-5314-5e4e-a88a-f2172f34d32c', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'Depolarisation is caused by…', '["Cl⁻ entering","Voltage-gated Na⁺ channels opening and Na⁺ diffusing in","The Na⁺/K⁺ pump moving three sodium ions into the axon","K⁺ diffusing out"]'::jsonb, 'Once the threshold is reached, an action potential always fires (all-or-nothing).') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('4d64975f-5314-5e4e-a88a-f2172f34d32c', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('7eab3ecd-a955-5fad-a062-d573b1ae6e21', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'Saltatory conduction is faster because…', '["The axon has no membrane","More neurotransmitter is released at every node along the axon","Action potentials jump between nodes of Ranvier","Impulses travel in both directions"]'::jsonb, 'The myelin sheath insulates the axon between nodes.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('7eab3ecd-a955-5fad-a062-d573b1ae6e21', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('aec9567c-071d-55d6-aa63-f91e46e0ed24', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'At a cholinergic synapse, Ca²⁺ entering the presynaptic knob causes…', '["Acetylcholine to be broken down","Vesicles of acetylcholine to fuse with the membrane","The postsynaptic membrane to repolarise immediately","Na⁺ to leave"]'::jsonb, 'ACh diffuses across the cleft and binds receptors on the postsynaptic membrane.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('aec9567c-071d-55d6-aa63-f91e46e0ed24', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('108c3cf5-282b-5718-a381-f5122c960032', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'Acetylcholinesterase…', '["Opens calcium channels","Forms myelin","Breaks down acetylcholine in the synaptic cleft","Makes acetylcholine in the presynaptic knob from choline and acetate"]'::jsonb, 'This stops continuous stimulation; products are recycled.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('108c3cf5-282b-5718-a381-f5122c960032', 2) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('587ef282-b51b-5f3a-a6cc-0e9f4ceb9537', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'During muscle contraction…', '["The A band gets shorter","Myosin heads bind to actin and pull it, so sarcomeres shorten","Actin and myosin filaments themselves get shorter","Calcium is pumped out of the cytoplasm"]'::jsonb, 'The sliding filament model: the I band and H zone shorten, the A band stays the same.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('587ef282-b51b-5f3a-a6cc-0e9f4ceb9537', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('1ddf5536-6ffe-545e-ab3b-11eb39e09f64', '18fd0962-b7f2-5484-a142-aa62b7cd4221', 'f9e7b036-3ee8-594d-a5c4-67818b0f9b41', 'fd80571e-1b21-55c5-a75b-20e6cbb725a8', 'Auxin causes cell elongation by…', '["Breaking down DELLA proteins","Stopping mitosis in the cells just behind the shoot tip","Stimulating proton pumps, acidifying the cell wall so it loosens","Closing stomata"]'::jsonb, 'The acid growth hypothesis: expansins work best at low pH.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('1ddf5536-6ffe-545e-ab3b-11eb39e09f64', 2) on conflict (question_id) do nothing;

insert into chapters (id, course_id, number, title, sort) values ('a69ef518-fa08-5908-a514-cdcb20a75128', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '16', 'Inheritance', 4) on conflict (id) do nothing;
