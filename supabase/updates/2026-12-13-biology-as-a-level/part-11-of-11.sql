-- biology-as-a-level (2026-12-13). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 11 of 11: run the parts in order.

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('b3fd932c-1968-5c94-a892-85332c718b39', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'In gel electrophoresis, DNA moves towards the…', '["Positive electrode, larger fragments moving further","Middle of the gel","Negative electrode, larger fragments moving further","Positive electrode, smaller fragments moving further"]'::jsonb, 'DNA is negatively charged because of its phosphate groups.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('b3fd932c-1968-5c94-a892-85332c718b39', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('c64e6037-1561-521c-a6a2-da25a243616d', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Fluorescent marker genes (e.g. GFP) are used to…', '["Kill bacteria","Identify cells that have taken up the recombinant plasmid","Make insulin in the bacteria that take up the plasmid","Cut DNA"]'::jsonb, 'They replace antibiotic resistance markers in many cases.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('c64e6037-1561-521c-a6a2-da25a243616d', 1) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('f20d42b6-d26a-5f83-a50f-f567a5f4d6d4', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Insulin made by GM bacteria is advantageous because it…', '["Is identical to human insulin and can be made in large amounts","Is a different hormone that works faster than human insulin","Comes from pigs","Needs no purification"]'::jsonb, 'Fewer allergic reactions and ethical objections than animal insulin.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('f20d42b6-d26a-5f83-a50f-f567a5f4d6d4', 0) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('e86b9452-b90f-5b6d-a5d5-e1c5b36ab776', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Gene therapy for SCID involves…', '["Removing the immune system","Giving antibiotics","A bone marrow transplant from any donor, even if not matched","Inserting a working ADA gene into the patient''s cells using a vector"]'::jsonb, 'Vectors include viruses and liposomes; effects can be temporary.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('e86b9452-b90f-5b6d-a5d5-e1c5b36ab776', 3) on conflict (question_id) do nothing;

insert into questions (id, course_id, chapter_id, quiz_id, prompt, options, explanation) values ('5fce0f49-080e-5e5d-a475-b82dbb78727a', '18fd0962-b7f2-5484-a142-aa62b7cd4221', '6f692df2-25d7-5bb1-a6a2-a0426c580949', '143143ce-9444-53a3-a909-f55d304180af', 'Insect-resistant (Bt) cotton reduces…', '["Crop yield","Genetic diversity of pests to zero","The need for insecticide sprays","The cost of seeds"]'::jsonb, 'Concerns: resistant pests evolving, effects on non-target insects, seed costs for farmers.') on conflict (id) do update set prompt = excluded.prompt, explanation = excluded.explanation;

insert into question_keys (question_id, correct) values ('5fce0f49-080e-5e5d-a475-b82dbb78727a', 2) on conflict (question_id) do nothing;
