-- Phase 8 (0043): revision questions cut tycoon build timers, at most by half; O/AS/A Level subjects only; the tutor's
-- own questions for one student come first. Runs after game_economy.sql, with fresh students.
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
-- earlier files re-ran older updates (game_economy.sql ends on 0042), so apply 0043 again, as Fun would: last
\i supabase/migrations/0043_revision_speedups.sql

\set bea '00000000-0000-0000-0000-000000000095'
\set cy '00000000-0000-0000-0000-000000000096'
insert into auth.users values (:'bea', '{"full_name":"Bea","provider_id":"95"}'), (:'cy', '{"full_name":"Cy","provider_id":"96"}');
-- Bea also takes Microsoft Office: its questions must still never come up
update profiles set status = 'approved', tier = 'O', subjects = '{computer-science,microsoft-office}', game_roblox_id = 9595 where id = :'bea';
update profiles set status = 'approved', tier = 'O', subjects = '{accounting}', game_roblox_id = 9596 where id = :'cy';
-- a live Microsoft Office question, to prove it's never used
update chapters set (status, release_at) = (select ch.status, ch.release_at from questions q join chapters ch on ch.id = q.chapter_id
  join courses c on c.id = q.course_id where c.slug = 'o-computer-science' and q.source = 'quiz' and is_live(ch.status, ch.release_at) limit 1)
where id = (select ch.id from chapters ch join courses c on c.id = ch.course_id where c.slug = 'o-microsoft-office' order by ch.sort limit 1);
insert into questions(id, course_id, chapter_id, prompt, options, source, battle_ok)
select '00000000-0000-0000-0000-00000000ff01', c.id, (select ch.id from chapters ch where ch.course_id = c.id order by ch.sort limit 1),
  'Which key saves a file in Excel?', '["Ctrl+S", "Ctrl+P"]', 'quiz', true from courses c where c.slug = 'o-microsoft-office';
insert into question_keys(question_id, correct) values ('00000000-0000-0000-0000-00000000ff01', 0);
-- six O Level Computer Science questions with their keys
create temp table cs as select q.id, k.correct, jsonb_array_length(q.options) as n, row_number() over (order by q.id) as i
  from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id join chapters ch on ch.id = q.chapter_id
  where c.slug = 'o-computer-science' and q.source = 'quiz' and q.battle_ok and is_live(ch.status, ch.release_at) order by q.id limit 6;
select xp as bea_xp, coins as bea_coins from profiles where id = :'bea' \gset

select pg_temp.check(game_api_version() = 4 and econ_int('speedup_percent_per_right') = 10 and econ_int('speedup_max_percent') = 50,
  'API version 4; each right answer cuts 10%, at most 50%');
select pg_temp.check(revision_course('2210', 'O') and revision_course('9618', 'AS') and revision_course('9700', 'A')
  and not revision_course('MS-OFFICE', 'O') and not revision_course(null, 'O'), 'only Cambridge O/AS/A subjects count, never Microsoft Office');

-- ---------------------------------------------------------------- 8b: the tutor's questions come first
insert into revision_questions(id, student_id, course_id, session_id, prompt, options, correct)
select '00000000-0000-0000-0000-00000000aa01', :'bea', c.id, '11111111-1111-1111-1111-111111111111',
  'What does RAM lose when the power goes off?', '["Nothing", "Its contents", "Its speed"]', 1 from courses c where c.slug = 'o-computer-science';
insert into revision_questions(id, student_id, course_id, prompt, options, correct)
select '00000000-0000-0000-0000-00000000aa02', :'bea', c.id, 'Which tab has the SUM button?', '["Home", "View"]', 0 from courses c where c.slug = 'o-microsoft-office';
insert into revision_questions(id, student_id, course_id, prompt, options, correct)
select '00000000-0000-0000-0000-00000000aa03', :'cy', c.id, 'Debit or credit?', '["Debit", "Credit"]', 0 from courses c where c.slug = 'o-accounting';
select pg_temp.check(pg_temp.fails($$insert into revision_questions(student_id, course_id, prompt, options, correct)
  select '$$ || :'bea' || $$', id, 'Bad key?', '["A", "B"]', 2 from courses where slug = 'o-computer-science'$$, 'check'),
  'a tutor question''s answer must be one of its options');

-- the answers the game will send (built here: the temp table is postgres's)
select jsonb_build_array(jsonb_build_object('question_id', '00000000-0000-0000-0000-00000000aa01', 'choice', 1))
  || (select jsonb_agg(jsonb_build_object('question_id', id, 'choice', case when i = 3 then (correct + 1) % n else correct end) order by i) from cs where i <= 3)
  as answers1 \gset
select (select jsonb_agg(jsonb_build_object('question_id', id, 'choice', correct)) from cs where i > 3)
  || '[{"question_id": "00000000-0000-0000-0000-00000000ff01", "choice": 0}, {"question_id": "00000000-0000-0000-0000-00000000aa02", "choice": 0},
       {"question_id": "00000000-0000-0000-0000-00000000aa03", "choice": 0}]'::jsonb as answers2 \gset
select jsonb_agg(jsonb_build_object('question_id', id, 'choice', correct)) as answers3 from cs where i <= 2 \gset

set role service_role;
select game_speedup_questions(9595, 10) as sq \gset
select pg_temp.check((:'sq'::jsonb ->> 'linked')::boolean and jsonb_array_length(:'sq'::jsonb -> 'questions') = 10, 'speedup_questions: 10 for Bea');
select pg_temp.check(:'sq'::jsonb -> 'questions' -> 0 ->> 'id' = '00000000-0000-0000-0000-00000000aa01'
  and :'sq'::jsonb -> 'questions' -> 0 ->> 'kind' = 'revision' and (:'sq'::jsonb -> 'questions' -> 0 ->> 'correct')::int = 1,
  'the tutor''s question for Bea comes first, with its answer for the game server');
select pg_temp.check((select bool_and(e ->> 'course' = 'O Level Computer Science' or e ->> 'id' = '00000000-0000-0000-0000-00000000aa01') and count(*) filter (where e ->> 'kind' = 'revision') = 1
  from jsonb_array_elements(:'sq'::jsonb -> 'questions') e), 'every other question is O Level Computer Science: no Microsoft Office, no other subject');
select pg_temp.check(game_speedup_questions(9599, 3) = '{"linked": false}', 'speedup_questions for an unlinked account: linked false');

-- ---------------------------------------------------------------- 8a: right answers cut the build, at most by half
select game_speedup(9595, 'ty-9595-study_desk', 3600, :'answers1') as s1 \gset
select pg_temp.check((:'s1'::jsonb ->> 'right')::int = 3 and (:'s1'::jsonb ->> 'wrong')::int = 1 and (:'s1'::jsonb ->> 'cut_seconds')::int = 1080
  and (:'s1'::jsonb ->> 'max_cut_seconds')::int = 1800 and (:'s1'::jsonb ->> 'build_seconds')::int = 3600 and (:'s1'::jsonb ->> 'ok')::boolean,
  'speedup: 3 right, 1 wrong on a 1-hour build cuts 18 minutes (10% each), at most 30');
select game_speedup(9595, 'ty-9595-study_desk', 3600, :'answers1') as s2 \gset
select pg_temp.check((:'s2'::jsonb ->> 'right')::int = 0 and (:'s2'::jsonb ->> 'ignored')::int = 4 and (:'s2'::jsonb ->> 'cut_seconds')::int = 1080,
  'speedup: sending the same answers again changes nothing');
select game_speedup(9595, 'ty-9595-study_desk', 999999, :'answers2') as s3 \gset
select pg_temp.check((:'s3'::jsonb ->> 'right')::int = 3 and (:'s3'::jsonb ->> 'ignored')::int = 3 and (:'s3'::jsonb ->> 'right_total')::int = 6
  and (:'s3'::jsonb ->> 'cut_seconds')::int = 1800 and (:'s3'::jsonb ->> 'build_seconds')::int = 3600,
  'speedup: 6 right would be 60%, but the cut stops at half; the build time stays as first reported');
select pg_temp.check(((game_speedup(9595, 'ty-9595-front_path', 600, :'answers3')) ->> 'cut_seconds')::int = 120,
  'another build is counted on its own (2 right on 10 minutes: 2 minutes)');
select pg_temp.check((game_speedup(9595, 'ty-9595-study_desk', 3600, '[]') ->> 'cut_seconds')::int = 1800, 'speedup with no answers reports the cut so far');
reset role;
update economy_rules set value = 80 where key = 'speedup_max_percent';
set role service_role;
select pg_temp.check((game_speedup(9595, 'ty-9595-study_desk', 3600, '[]') ->> 'max_cut_seconds')::int = 1800, 'raising the rule above 50% still stops at half');
reset role;
update economy_rules set value = 50 where key = 'speedup_max_percent';
set role service_role;
select pg_temp.check(game_speedup(9599, 'x-1', 60, '[]') = '{"linked": false}', 'speedup for an unlinked account: linked false');
select pg_temp.check(pg_temp.fails('select game_speedup(9595, ''bad id!'', 60, ''[]'')', 'bad build id')
  and pg_temp.fails('select game_speedup(9595, ''b-1'', 0, ''[]'')', 'build_seconds')
  and pg_temp.fails('select game_speedup(9595, ''b-1'', 60, ''[{"question_id": "nope"}]'')', 'bad answer'), 'speedup: bad build id, time or answer refused');
reset role;
select pg_temp.check((select answered_at is not null and choice = 1 and is_right from revision_questions where id = '00000000-0000-0000-0000-00000000aa01'),
  'the tutor sees Bea''s answer to their question');
select pg_temp.check((select answered_at is null from revision_questions where id = '00000000-0000-0000-0000-00000000aa02')
  and (select answered_at is null from revision_questions where id = '00000000-0000-0000-0000-00000000aa03'),
  'a Microsoft Office question and another student''s question are ignored');
select pg_temp.check(exists (select 1 from review_items r join cs on cs.id = r.question_id and cs.i = 3 where r.user_id = :'bea'),
  'the wrong answer goes into Bea''s Fix my mistakes deck');
select pg_temp.check((select xp = :bea_xp and coins = :bea_coins from profiles where id = :'bea'), 'speed-ups give no XP or coins');
set role service_role;
select pg_temp.check(not ((game_speedup_questions(9595, 10) -> 'questions') @> '[{"id": "00000000-0000-0000-0000-00000000aa01"}]'),
  'an answered tutor question isn''t asked again');
reset role;

-- ---------------------------------------------------------------- who can see and call what
set role authenticated; select pg_temp.as_user(:'bea');
select pg_temp.check(pg_temp.fails('select game_speedup_questions(9595, 3)', 'permission denied')
  and pg_temp.fails('select game_speedup(9595, ''b-2'', 60, ''[]'')', 'permission denied'), 'students cannot call the speed-up functions');
select pg_temp.check((select count(*) from revision_questions) = 0, 'students cannot read the tutor''s questions (or their answers)');
select pg_temp.check((select count(*) from game_builds) = 2 and (select count(*) from game_speedup_answers) >= 9, 'Bea sees her own builds and answers');
select pg_temp.check(pg_temp.fails('insert into game_builds(user_id, build_id, build_seconds) values (auth.uid(), ''x'', 1)', 'permission denied'),
  'students cannot write builds');
reset role; select pg_temp.as_user(:'cy'); set role authenticated;
select pg_temp.check((select count(*) from game_builds) = 0, 'Cy cannot see Bea''s builds');
reset role; select pg_temp.as_user('00000000-0000-0000-0000-000000000001'); set role authenticated;
select pg_temp.check((select count(*) from revision_questions) >= 3, 'the tutor reads every revision question');
reset role; select pg_temp.as_user('');

-- ---------------------------------------------------------------- running the update again keeps rules and answers
update economy_rules set value = 20 where key = 'speedup_percent_per_right';
\i supabase/migrations/0043_revision_speedups.sql
select pg_temp.check(econ_int('speedup_percent_per_right') = 20 and (select count(*) from game_speedup_answers where user_id = :'bea') >= 9,
  're-running 0043 keeps a changed rule and the answers');
update economy_rules set value = 10 where key = 'speedup_percent_per_right';
