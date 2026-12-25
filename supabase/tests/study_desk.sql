-- 0049 + 0050: game API v7 (questions by subject and chapter) and v8 (the study desk: homework list, notes by subject).
-- Runs after tutor_events.sql, with fresh students and a test-only subject ("study-desk") for the homework list.
\set ON_ERROR_STOP 1
reset role;
select set_config('request.jwt.claim.sub', '', false);
create or replace function pg_temp.as_user(u text) returns void language sql as $$ select set_config('request.jwt.claim.sub', u, false); $$;
create or replace function pg_temp.check(ok boolean, msg text) returns void language plpgsql as $f$
begin if not coalesce(ok, false) then raise exception 'FAILED: %', msg; end if; raise notice 'ok: %', msg; end $f$;
create or replace function pg_temp.fails(q text, expect text) returns boolean language plpgsql as $f$
begin
  execute q;
  return false;
exception when others then
  if sqlerrm ilike '%' || expect || '%' then return true; end if;
  raise notice 'unexpected error from %: %', q, sqlerrm;
  return false;
end $f$;
-- does every item of a jsonb array pass a test? (the test reads the item as x)
create or replace function pg_temp.all_of(arr jsonb, cond text) returns boolean language plpgsql as $f$
declare ok boolean;
begin
  execute format('select coalesce(bool_and(%s), false) from jsonb_array_elements($1) x', cond) into ok using arr;
  return ok;
end $f$;
-- the titles of a homework list, in order
create or replace function pg_temp.titles(hw jsonb) returns text[] language sql as $$
  select coalesce(array_agg(x ->> 'title' order by o), '{}') from jsonb_array_elements(hw -> 'homework') with ordinality t(x, o) $$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set fay '00000000-0000-0000-0000-0000000000f1'
\set gil '00000000-0000-0000-0000-0000000000f2'
\set hana '00000000-0000-0000-0000-0000000000f3'
insert into auth.users values (:'fay', '{"full_name":"Fay","provider_id":"f1"}'), (:'gil', '{"full_name":"Gil","provider_id":"f2"}'),
  (:'hana', '{"full_name":"Hana","provider_id":"f3"}');
update profiles set status = 'approved', tier = 'O', subjects = '{computer-science}', game_roblox_id = 9561 where id = :'fay';
update profiles set status = 'approved', tier = 'AS', subjects = '{economics,business,study-desk}', game_roblox_id = 9562 where id = :'gil';
update profiles set status = 'approved', tier = 'O', subjects = null, game_roblox_id = 9563 where id = :'hana';

-- ---------------------------------------------------------------- the updates, each run twice, v7 then v8
\i supabase/migrations/0049_game_question_scope.sql
\i supabase/migrations/0049_game_question_scope.sql
select pg_temp.check(game_api_version() = 7
  and (select array_agg(oid::regprocedure::text) from pg_proc where proname = 'game_questions') = '{"game_questions(bigint,integer,jsonb)"}',
  'v7 update runs twice: one game_questions (with a scope), api 7');
\i supabase/migrations/0050_game_study_desk.sql
\i supabase/migrations/0050_game_study_desk.sql
select pg_temp.check(game_api_version() = 8
  and (select array_agg(oid::regprocedure::text) from pg_proc where proname = 'game_notes') = '{"game_notes(bigint,integer,text)"}'
  and exists (select 1 from pg_proc where oid = 'game_homework(bigint)'::regprocedure),
  'v8 update runs twice: game_homework, one game_notes (with a subject), api 8');
\i supabase/migrations/0049_game_question_scope.sql
select pg_temp.check(game_api_version() = 8, 'running the v7 update again after v8 keeps api 8');

-- ---------------------------------------------------------------- v7: questions without a scope (as before)
select game_questions(9561, 20) as q0 \gset
select pg_temp.check(jsonb_array_length(:'q0'::jsonb) = 20 and pg_temp.all_of(:'q0', $$x ->> 'course' = 'O Level Computer Science'$$)
  and (select array_agg(k order by k) from jsonb_object_keys(:'q0'::jsonb -> 0) k) = '{chapter,correct,course,id,number,options,prompt}',
  'no scope: the student''s level and subjects, same fields as before');
select pg_temp.check(jsonb_array_length(game_questions(9561)) = 5 and jsonb_array_length(game_questions(9561, 3, null)) = 3
  and jsonb_array_length(game_questions(9569, 3)) = 3, 'old calls still work (5 by default); unlinked players still get questions');

-- chapters the student has finished a quiz on come first
select z.id as cs3_quiz from quizzes z join chapters ch on ch.id = z.chapter_id join courses c on c.id = ch.course_id
  where c.slug = 'o-computer-science' and ch.number = '3' limit 1 \gset
select z.id as ec1_quiz from quizzes z join chapters ch on ch.id = z.chapter_id join courses c on c.id = ch.course_id
  where c.slug = 'as-economics' and ch.number = '1' limit 1 \gset
insert into quiz_attempts(user_id, quiz_id, question_ids, finished_at, score, total) values (:'fay', :'cs3_quiz', '{}', now(), 4, 5);
insert into quiz_attempts(user_id, quiz_id, question_ids) values (:'gil', :'ec1_quiz', '{}');
select pg_temp.check(pg_temp.all_of(game_questions(9561, 5), $$x ->> 'course' = 'O Level Computer Science' and x ->> 'number' = '3'$$),
  'a finished quiz on chapter 3: its questions come first');
select pg_temp.check(not pg_temp.all_of(game_questions(9562, 8), $$x ->> 'course' = 'AS Level Economics' and x ->> 'number' = '1'$$),
  'a quiz started but not finished doesn''t count');
update quiz_attempts set finished_at = now(), score = 3, total = 5 where user_id = :'gil' and quiz_id = :'ec1_quiz';
select pg_temp.check(pg_temp.all_of(game_questions(9562, 8), $$x ->> 'course' = 'AS Level Economics' and x ->> 'number' = '1'$$),
  '...and counts once finished');

-- ---------------------------------------------------------------- v7: with a scope
select pg_temp.check(jsonb_array_length(game_questions(9561, 20, '{"subjects": ["business"]}')) = 20
  and pg_temp.all_of(game_questions(9561, 20, '{"subjects": ["business"]}'), $$x ->> 'course' = 'O Level Business'$$),
  'one subject: only its questions, at the student''s level (even one they don''t take)');
select game_questions(9561, 20, '{"chapters": [{"subject": "computer-science", "number": "7"}, {"subject": "computer-science", "number": "9"}]}') as q1 \gset
select pg_temp.check(jsonb_array_length(:'q1'::jsonb) = 20
  and pg_temp.all_of(:'q1', $$x ->> 'course' = 'O Level Computer Science' and x ->> 'number' in ('7', '9')$$),
  'chosen chapters: only questions from those chapters');
select game_questions(9561, 20, '{"subjects": ["business"], "chapters": [{"subject": "computer-science", "number": "3"}]}') as q2 \gset
select pg_temp.check(pg_temp.all_of(:'q2', $$x ->> 'course' = 'O Level Business' or (x ->> 'course' = 'O Level Computer Science' and x ->> 'number' = '3')$$)
  and (select count(*) from jsonb_array_elements(:'q2'::jsonb) x where x ->> 'number' = '3' and x ->> 'course' = 'O Level Computer Science') = 15
  and (select count(*) from jsonb_array_elements(:'q2'::jsonb) x where x ->> 'course' = 'O Level Business') = 5,
  'a subject and a chapter together: either one, the chapter done in a quiz first');
select pg_temp.check(game_questions(9562, 20, '{"subjects": ["computer-science"]}') <> '[]'
  and pg_temp.all_of(game_questions(9562, 20, '{"subjects": ["computer-science"]}'), $$x ->> 'course' = 'AS Level Computer Science'$$),
  'an AS student''s scope stays at AS');
select pg_temp.check(game_questions(9561, 5, '{"subjects": ["biology"]}') = '[]'
  and game_questions(9561, 5, '{"chapters": [{"subject": "computer-science", "number": "99"}]}') = '[]',
  'nothing fits (no O Level Biology, no chapter 99): an empty list');
select pg_temp.check(pg_temp.all_of(game_questions(9561, 20, '{"subjects": [], "chapters": []}'), $$x ->> 'course' = 'O Level Computer Science'$$)
  and jsonb_array_length(game_questions(9561, 20, '{}')) = 20, 'an empty scope = all the student''s subjects');
select pg_temp.check(jsonb_array_length(game_questions(9569, 20, '{"subjects": ["economics"]}')) = 20
  and pg_temp.all_of(game_questions(9569, 20, '{"subjects": ["economics"]}'), $$x ->> 'course' like '%Level Economics'$$),
  'unlinked players: that subject at any level');
select pg_temp.check(pg_temp.fails(format('select game_questions(9561, 5, %L)', jsonb_build_object('chapters',
  (select jsonb_agg(jsonb_build_object('subject', 'computer-science', 'number', g::text)) from generate_series(1, 321) g))), 'too many chapters'),
  'at most 320 chapters');

-- ---------------------------------------------------------------- v8: homework
insert into courses (id, slug, code, title, tier, sort) values
  ('00000000-0000-0000-0000-0000000005d1', 'o-study-desk', 'SD1', 'O Level Study Desk', 'O', 90),
  ('00000000-0000-0000-0000-0000000005d2', 'as-study-desk', 'SD2', 'AS Level Study Desk', 'AS', 91),
  ('00000000-0000-0000-0000-0000000005d3', 'a-study-desk', 'SD3', 'A Level Study Desk', 'A', 92);
\set od '00000000-0000-0000-0000-0000000005d1'
update profiles set subjects = '{study-desk}' where id = :'fay';
insert into assignments (id, course_id, title, kind, due_at, xp_reward, status, release_at) values
  ('00000000-0000-0000-0000-00000000a5d1', :'od', 'Late one', 'homework', now() - interval '1 day', 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d2', :'od', 'Soon', 'worksheet', now() + interval '2 days', 120, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d3', :'od', 'Extended', 'paper', now() + interval '1 day', 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d4', :'od', 'No deadline', 'homework', null, 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d5', :'od', 'Handed in', 'homework', now() + interval '5 days', 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d6', :'od', 'Skipped', 'homework', now() + interval '5 days', 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5d7', :'od', 'Draft', 'homework', now() + interval '1 day', 80, 'draft', null),
  ('00000000-0000-0000-0000-00000000a5d8', :'od', 'Not out yet', 'homework', now() + interval '3 days', 80, 'scheduled', now() + interval '1 day'),
  ('00000000-0000-0000-0000-00000000a5d9', :'od', 'Out now', 'mock', now() + interval '4 days', 80, 'scheduled', now() - interval '1 hour'),
  ('00000000-0000-0000-0000-00000000a5da', '00000000-0000-0000-0000-0000000005d2', 'AS work', 'homework', now() + interval '1 day', 80, 'published', null),
  ('00000000-0000-0000-0000-00000000a5db', '00000000-0000-0000-0000-0000000005d3', 'A work', 'homework', now() + interval '6 days', 80, 'published', null);
insert into submissions (assignment_id, user_id, text_answer) values ('00000000-0000-0000-0000-00000000a5d5', :'fay', 'done');
insert into assignment_overrides (assignment_id, user_id, extra_hours, exempt) values
  ('00000000-0000-0000-0000-00000000a5d3', :'fay', 48, false), ('00000000-0000-0000-0000-00000000a5d6', :'fay', 0, true);

select game_homework(9561) as hw \gset
select pg_temp.check((:'hw'::jsonb ->> 'linked')::boolean
  and pg_temp.titles(:'hw') = '{Late one,Soon,Extended,Out now,No deadline}',
  'homework still to hand in, soonest first (an extension counts), no deadline last; not handed in, skipped, draft or not out yet');
select pg_temp.check((select x from jsonb_array_elements(:'hw'::jsonb -> 'homework') x where x ->> 'title' = 'Soon')
    - 'id' - 'due_at' = '{"title": "Soon", "kind": "worksheet", "subject": "study-desk", "course": "O Level Study Desk", "xp": 120}'
  and (select array_agg(k order by k) from jsonb_object_keys(:'hw'::jsonb -> 'homework' -> 0) k) = '{course,due_at,id,kind,subject,title,xp}'
  and (select (x ->> 'due_at')::timestamptz from jsonb_array_elements(:'hw'::jsonb -> 'homework') x where x ->> 'title' = 'Extended')
      = (select due_at + interval '48 hours' from assignments where id = '00000000-0000-0000-0000-00000000a5d3')
  and (select x -> 'due_at' from jsonb_array_elements(:'hw'::jsonb -> 'homework') x where x ->> 'title' = 'No deadline') = 'null',
  'each item: id, title, kind, subject, course, due_at (with the extension), xp; nothing else');
select pg_temp.check((select array_agg(t) from unnest(pg_temp.titles(game_homework(9562))) t where t in ('AS work', 'A work', 'Soon')) = '{AS work,A work}'
  and pg_temp.all_of(game_homework(9562) -> 'homework', $$x ->> 'course' not like 'O Level%'$$),
  'an AS student gets AS and A Level work (as on the Homework page), no O Level work');
select pg_temp.check('Late one' = any(pg_temp.titles(game_homework(9563)))
  and exists (select 1 from jsonb_array_elements(game_homework(9563) -> 'homework') x where x ->> 'subject' <> 'study-desk')
  and not exists (select 1 from jsonb_array_elements(game_homework(9563) -> 'homework') x where x ->> 'course' not like 'O Level%'),
  'no subjects chosen yet: O Level work in every subject');
insert into assignments (course_id, title, due_at) select :'od'::uuid, 'Batch ' || lpad(g::text, 2, '0'), now() + interval '10 days' + g * interval '1 hour'
  from generate_series(1, 25) g;
select pg_temp.check(jsonb_array_length(game_homework(9561) -> 'homework') = 20
  and (pg_temp.titles(game_homework(9561)))[1:5] = '{Late one,Soon,Extended,Out now,Batch 01}',
  'at most 20, the soonest');
select pg_temp.check(game_homework(9569) = '{"linked": false}', 'unlinked account: linked false');

-- ---------------------------------------------------------------- v8: notes say their subject
insert into study_notes (student_id, course_id, topic, body, from_tutor, created_by) values
  (:'fay', :'od', null, 'Desk note', false, :'fay'),
  (:'fay', null, 'Mine', 'Loose note', false, :'fay'),
  (null, :'od', 'Desk tips', 'Shared desk note', true, :'tutor'),
  (:'fay', (select id from courses where slug = 'o-computer-science'), null, 'CS note for Fay', true, :'tutor');
select game_notes(9561, 20) as gn \gset
select pg_temp.check((:'gn'::jsonb ->> 'linked')::boolean and jsonb_array_length(:'gn'::jsonb -> 'notes') = 4
  and (select jsonb_object_agg(x ->> 'text', x -> 'subject') from jsonb_array_elements(:'gn'::jsonb -> 'notes') x)
      = '{"Desk note": "study-desk", "Loose note": null, "Shared desk note": "study-desk", "CS note for Fay": "computer-science"}'
  and (select x ->> 'topic' from jsonb_array_elements(:'gn'::jsonb -> 'notes') x where x ->> 'text' = 'Desk note') = 'Study Desk',
  'each note says its subject (null without a course); topics as before');
select pg_temp.check(jsonb_array_length(game_notes(9561, 20, 'study-desk') -> 'notes') = 2
  and pg_temp.all_of(game_notes(9561, 20, 'study-desk') -> 'notes', $$x ->> 'subject' = 'study-desk'$$)
  and jsonb_array_length(game_notes(9561, 20, 'computer-science') -> 'notes') = 1
  and game_notes(9561, 20, 'biology') = '{"linked": true, "notes": []}'
  and jsonb_array_length(game_notes(9561, 2) -> 'notes') = 2 and game_notes(9569, 5, 'biology') = '{"linked": false}',
  'a subject keeps only its notes; old calls still work');
select pg_temp.check(pg_temp.fails('select game_notes(9561, 5, ''Study Desk'')', 'bad subject')
  and pg_temp.fails('select game_notes(9561, 5, ''x'')', 'bad subject'), 'a subject key is checked');

-- ---------------------------------------------------------------- who can call what
set role authenticated; select pg_temp.as_user(:'fay');
select pg_temp.check(pg_temp.fails('select game_questions(9561, 5, null)', 'permission denied')
  and pg_temp.fails('select game_homework(9561)', 'permission denied')
  and pg_temp.fails('select game_notes(9561, 5, null)', 'permission denied'), 'students cannot call the new game functions');
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select game_questions(9561)', 'permission denied')
  and pg_temp.fails('select game_homework(9561)', 'permission denied')
  and pg_temp.fails('select game_notes(9561)', 'permission denied'), 'anon cannot call them');
reset role; set role service_role;
select pg_temp.check(jsonb_array_length(game_questions(9561, 2, '{"subjects": ["business"]}')) = 2
  and (game_homework(9561) ->> 'linked')::boolean and (game_notes(9561, 2, 'study-desk') ->> 'linked')::boolean,
  'the website''s server (service role) can');
reset role;
