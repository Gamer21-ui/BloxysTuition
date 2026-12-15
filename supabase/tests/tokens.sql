-- Study tokens, caps, conversion, tutor grant/remove, Scholar status and comebacks (0037). Runs after game.sql.
-- Uses fresh students so the earlier test files don't change the numbers.
\set ON_ERROR_STOP 1
reset role;
select set_config('request.jwt.claim.sub', '', false);
create or replace function pg_temp.as_user(u text) returns void language sql as $$ select set_config('request.jwt.claim.sub', u, false); $$;
create or replace function pg_temp.check(ok boolean, msg text) returns void language plpgsql as $f$
begin if not coalesce(ok, false) then raise exception 'FAILED: %', msg; end if; raise notice 'ok: %', msg; end $f$;
-- true when q fails with an error containing expect (anything it changed is rolled back)
create or replace function pg_temp.fails(q text, expect text) returns boolean language plpgsql as $f$
begin
  execute q;
  return false;
exception when others then
  if sqlerrm ilike '%' || expect || '%' then return true; end if;
  raise notice 'unexpected error from %: %', q, sqlerrm;
  return false;
end $f$;
-- take a quiz as u: right or wrong answers; fast = submitted instantly (flagged as bot speed)
create or replace function pg_temp.take_quiz(u uuid, qz uuid, right_answers boolean, fast boolean default false) returns jsonb
language plpgsql as $f$
declare att uuid; ans jsonb := '{}';
begin
  perform set_config('request.jwt.claim.sub', u::text, false);
  att := (start_quiz(qz)->>'attempt_id')::uuid;
  if not fast then update quiz_attempts set started_at = now() - interval '60 seconds' where id = att; end if;
  if right_answers then
    select jsonb_object_agg(k.question_id::text, k.correct) into ans
    from quiz_attempts a, unnest(a.question_ids) qid join question_keys k on k.question_id = qid where a.id = att;
  end if;
  return submit_quiz(att, ans) - 'results';
end $f$;
-- a finished, paid-out website battle between a (team 1) and b (team 2); winner 0 = draw
create or replace function pg_temp.battle(p_id uuid, a uuid, b uuid, winner int) returns void language plpgsql as $f$
begin
  insert into battles(id, code, mode, host_id, status) values (p_id, 'TK' || right(p_id::text, 6), '1v1', a, 'live');
  insert into battle_players(battle_id, user_id, team) values (p_id, a, 1), (p_id, b, 2);
  update battles set status = 'finished', winner_team = winner where id = p_id;
  update battles set rewarded = true where id = p_id;
end $f$;
create or replace function pg_temp.src(u uuid, s text) returns int language sql as $f$
  select coalesce(sum(amount), 0)::int from token_ledger where user_id = u and source = s $f$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set dan '00000000-0000-0000-0000-000000000011'
\set eve '00000000-0000-0000-0000-000000000012'
\set finn '00000000-0000-0000-0000-000000000013'
\set gus '00000000-0000-0000-0000-000000000014'
\set hana '00000000-0000-0000-0000-000000000015'
\set ira '00000000-0000-0000-0000-000000000016'
\set jay '00000000-0000-0000-0000-000000000017'
\set kim '00000000-0000-0000-0000-000000000018'
\set leo '00000000-0000-0000-0000-000000000019'
\set opp1 '00000000-0000-0000-0000-000000000020'
\set opp2 '00000000-0000-0000-0000-000000000021'
\set noah '00000000-0000-0000-0000-000000000022'
insert into auth.users values (:'dan', '{"full_name":"Dan"}'), (:'eve', '{"full_name":"Eve"}'), (:'finn', '{"full_name":"Finn"}'),
  (:'gus', '{"full_name":"Gus"}'), (:'hana', '{"full_name":"Hana"}'), (:'ira', '{"full_name":"Ira"}'), (:'jay', '{"full_name":"Jay"}'),
  (:'kim', '{"full_name":"Kim"}'), (:'leo', '{"full_name":"Leo"}'), (:'opp1', '{"full_name":"Opp One"}'),
  (:'opp2', '{"full_name":"Opp Two"}'), (:'noah', '{"full_name":"Noah"}');
update profiles set status = 'approved' where id in (:'dan', :'eve', :'finn', :'gus', :'hana', :'ira', :'jay', :'kim', :'leo', :'opp1', :'opp2', :'noah');
select id as course from courses where slug = 'o-computer-science' \gset
select id as q3 from quizzes where title = 'Chapter 3 quiz' and course_id = :'course' \gset
select id as q4 from quizzes where title = 'Chapter 4 quiz' and course_id = :'course' \gset

-- ============================================================ quizzes and the streak day
select pg_temp.take_quiz(:'dan', :'q3', true);          -- first pass: 5 (+5 streak, first study of the day)
select pg_temp.take_quiz(:'dan', :'q3', true);          -- passed before: nothing
select pg_temp.take_quiz(:'dan', :'q4', false, true);   -- bot speed (flagged): nothing, and it isn't a "try"
select pg_temp.take_quiz(:'dan', :'q4', false);         -- failed first try: 1
select pg_temp.take_quiz(:'dan', :'q4', false);         -- failed again: nothing
select pg_temp.take_quiz(:'dan', :'q4', true);          -- first pass: 5
select set_config('request.jwt.claim.sub', '', false);
select pg_temp.check(pg_temp.src(:'dan', 'quiz') = 11
  and (select count(*) from token_ledger where user_id = :'dan' and source = 'quiz') = 3,
  'quiz tokens: 5 for a first pass, 1 for a failed first try, nothing for retakes or bot-speed attempts');
select pg_temp.check(pg_temp.src(:'dan', 'streak') = 5
  and exists (select 1 from token_ledger where user_id = :'dan' and request_id = 'streak:' || today_local()),
  'streak day: 5 tokens once a day');

-- ============================================================ homework (marked by the tutor)
insert into assignments(id, course_id, title, due_at, max_score) values
  ('00000000-0000-0000-0000-0000000a0001', :'course', 'Tokens HW on time', now() + interval '2 days', 20),
  ('00000000-0000-0000-0000-0000000a0002', :'course', 'Tokens HW late', now() - interval '1 day', 20),
  ('00000000-0000-0000-0000-0000000a0003', :'course', 'Tokens HW extended', now() + interval '1 day', 20),
  ('00000000-0000-0000-0000-0000000a0004', :'course', 'Tokens HW re-marked', now() + interval '2 days', 20);
insert into assignment_overrides(assignment_id, user_id, extra_hours) values ('00000000-0000-0000-0000-0000000a0003', :'dan', 48);
insert into submissions(id, assignment_id, user_id) values
  ('00000000-0000-0000-0000-000000005001', '00000000-0000-0000-0000-0000000a0001', :'dan'),
  ('00000000-0000-0000-0000-000000005002', '00000000-0000-0000-0000-0000000a0002', :'dan'),
  ('00000000-0000-0000-0000-000000005003', '00000000-0000-0000-0000-0000000a0003', :'dan'),
  ('00000000-0000-0000-0000-000000005004', '00000000-0000-0000-0000-0000000a0004', :'dan'),
  ('00000000-0000-0000-0000-000000005005', '00000000-0000-0000-0000-0000000a0001', :'eve');
select pg_temp.as_user(:'tutor');
select grade_submission('00000000-0000-0000-0000-000000005001', 15, 'Good');         -- on time, 75%: 15 + 5
select grade_submission('00000000-0000-0000-0000-000000005002', 20, 'Late');         -- late: nothing
select grade_submission('00000000-0000-0000-0000-000000005003', 20, 'Extended');     -- used an extension: nothing
select grade_submission('00000000-0000-0000-0000-000000005004', 10, 'Half');         -- on time, 50%: 15
select pg_temp.check(pg_temp.src(:'dan', 'homework') = 35, 'homework on time: 15, +5 at 70%; late or extended: nothing');
select grade_submission('00000000-0000-0000-0000-000000005004', 18, 'Better');       -- re-marked to 90%: +5
select grade_submission('00000000-0000-0000-0000-000000005004', 12, 'Oops');         -- lower re-mark takes nothing back
select grade_submission('00000000-0000-0000-0000-000000005004', 19, 'Final');        -- and the +5 is paid only once
select pg_temp.check(pg_temp.src(:'dan', 'homework') = 40
  and (select count(*) from token_ledger where user_id = :'dan' and source = 'homework') = 4,
  'a re-mark that reaches 70% adds the 5 once');

-- ============================================================ class
insert into class_sessions(id, title) values ('00000000-0000-0000-0000-0000000c0001', 'Tokens class');
select mark_attendance('00000000-0000-0000-0000-0000000c0001', :'dan', 'late');
select pg_temp.check(pg_temp.src(:'dan', 'class') = 5, 'class, late: 5');
select mark_attendance('00000000-0000-0000-0000-0000000c0001', :'dan', 'present');
select mark_attendance('00000000-0000-0000-0000-0000000c0001', :'dan', 'absent');
select mark_attendance('00000000-0000-0000-0000-0000000c0001', :'dan', 'present');
select pg_temp.check(pg_temp.src(:'dan', 'class') = 10, 'class: late -> present tops up to 10, re-marking pays nothing more');
select set_config('request.jwt.claim.sub', '', false);

-- ============================================================ battles: 4 win / 2 draw / 1 loss, repeats, 12 a day
select pg_temp.battle('00000000-0000-0000-0000-00000000b101', :'dan', :'eve', 1);   -- Dan 4, Eve 1
select pg_temp.battle('00000000-0000-0000-0000-00000000b102', :'dan', :'eve', 2);   -- same opponent again: 1 each
select pg_temp.battle('00000000-0000-0000-0000-00000000b103', :'dan', :'eve', 1);   -- 3rd: 1 each
select pg_temp.battle('00000000-0000-0000-0000-00000000b104', :'dan', :'eve', 1);   -- 4th: nothing
select pg_temp.check(pg_temp.src(:'dan', 'battle') = 6 and pg_temp.src(:'eve', 'battle') = 3
  and not exists (select 1 from token_ledger where ref = '00000000-0000-0000-0000-00000000b104'),
  'battles: win 4, loss 1; the 2nd and 3rd against the same opponent pay 1, then nothing');
select pg_temp.battle('00000000-0000-0000-0000-00000000b105', :'dan', :'finn', 0);  -- draw: 2 each
select pg_temp.check(pg_temp.src(:'finn', 'battle') = 2, 'battle draw: 2');
select pg_temp.battle('00000000-0000-0000-0000-00000000b106', :'dan', :'opp1', 1);  -- Dan 4 -> 12 today
select pg_temp.battle('00000000-0000-0000-0000-00000000b107', :'dan', :'opp2', 1);  -- Dan capped: 0
select pg_temp.check(pg_temp.src(:'dan', 'battle') = 12
  and exists (select 1 from token_ledger where user_id = :'dan' and ref = '00000000-0000-0000-0000-00000000b107'
              and amount = 0 and requested = 4)
  and pg_temp.src(:'opp2', 'battle') = 1, 'battles: at most 12 tokens a day (the capped win is kept as a 0 row)');

-- ============================================================ daily cap 50 (quiz + streak + battle); homework and class not capped
insert into token_ledger(user_id, request_id, source, amount, requested, base) values (:'eve', 'test:fill', 'quiz', 46, 46, 46);
select pg_temp.battle('00000000-0000-0000-0000-00000000b108', :'eve', :'opp1', 1);  -- Eve wins: 4 asked, 1 left today
select pg_temp.as_user(:'tutor');
select grade_submission('00000000-0000-0000-0000-000000005005', 20, 'Full marks');   -- 15 + 5, not capped
select mark_attendance('00000000-0000-0000-0000-0000000c0001', :'eve', 'present');   -- 10, not capped
select set_config('request.jwt.claim.sub', '', false);
select pg_temp.check((select amount from token_ledger where user_id = :'eve' and ref = '00000000-0000-0000-0000-00000000b108') = 1,
  'daily cap: quiz + streak + battle tokens stop at 50');
select pg_temp.check((select amount from token_ledger where user_id = :'eve' and request_id = 'streak:' || today_local()) = 0,
  'daily cap: the streak token counts too');
select pg_temp.check(pg_temp.src(:'eve', 'homework') = 20 and pg_temp.src(:'eve', 'class') = 10,
  'daily cap: homework and class tokens are never capped');
select token_earn(:'opp1', 'class', 10, 'x', 'test:same-request') as first_pay \gset
select token_earn(:'opp1', 'class', 10, 'x', 'test:same-request') as second_pay \gset
select pg_temp.check(:first_pay = 10 and :second_pay = 10
  and (select count(*) from token_ledger where request_id = 'test:same-request') = 1, 'the same request id pays only once');

-- ============================================================ weekly coin cap 175 (quizzes, arcade, battles, conversions)
insert into xp_events(user_id, amount, coins, reason, ref) values (:'finn', 0, 170, 'quiz', 'test');
select coins as finn_coins0 from profiles where id = :'finn' \gset
select (award_xp(:'finn', 10, 'quiz', 'test', null, 10, false))->>'coins' as quiz_coins \gset
select (award_xp(:'finn', 10, 'homework', 'test', null, 10, false))->>'coins' as hw_coins \gset
select coins as finn_coins1 from profiles where id = :'finn' \gset
select pg_temp.check(:quiz_coins = 5 and :hw_coins = 10 and :finn_coins1 = :finn_coins0 + 15,
  'weekly cap: quiz coins stop at 175; homework coins are not capped');
set role authenticated; select pg_temp.as_user(:'finn');
select arcade_finish('bit-patrol', 100, true) as arc \gset
reset role;
select pg_temp.check((:'arc'::jsonb->>'coins')::int = 0 and (:'arc'::jsonb->>'xp')::int > 0
  and (select coins from arcade_plays where user_id = :'finn' order by id desc limit 1) = 0,
  'weekly cap: an arcade win past the cap pays XP and reports 0 coins');
insert into xp_events(user_id, amount, coins, reason, ref, created_at) values (:'opp2', 0, 500, 'quiz', 'test', local_week_start() - interval '1 hour');
select (award_xp(:'opp2', 0, 'battle', 'test', null, 10, false))->>'coins' as opp2_coins \gset
select pg_temp.check(:opp2_coins = 10, 'weekly cap: last week''s coins don''t count');

-- ============================================================ converting tokens to coins
set role authenticated; select pg_temp.as_user(:'dan');
select pg_temp.check(pg_temp.fails('select convert_tokens(3, ''conv-dan-0001'')', 'steps of 2'), 'convert: steps of 2 tokens');
select pg_temp.check(pg_temp.fails('select convert_tokens(4, ''x'')', 'bad request id'), 'convert: needs a proper request id');
select pg_temp.check(pg_temp.fails('select convert_tokens(100000, ''conv-dan-0002'')', 'not enough tokens'), 'convert: not more than you have');
select (my_tokens())->>'balance' as dan_bal0 \gset
select coins as dan_coins0 from profiles where id = :'dan' \gset
select convert_tokens(4, 'conv-dan-0001') as conv \gset
select convert_tokens(4, 'conv-dan-0001') as conv_again \gset
select (my_tokens())->>'balance' as dan_bal1 \gset
select coins as dan_coins1 from profiles where id = :'dan' \gset
select my_tokens() as mt \gset
reset role;
select pg_temp.check(:dan_bal0 = 78 and (:'conv'::jsonb->>'coins')::int = 10 and :dan_bal1 = 74 and :dan_coins1 = :dan_coins0 + 10,
  'convert: 4 tokens -> 10 coins (balance = sum of the ledger)');
select pg_temp.check((:'conv_again'::jsonb->>'duplicate')::boolean and (select count(*) from token_ledger where request_id = 'convert:conv-dan-0001') = 1,
  'convert: a repeated request converts once');
select pg_temp.check(exists (select 1 from xp_events where user_id = :'dan' and reason = 'convert' and coins = 10),
  'convert: the coins count toward the weekly cap');
select pg_temp.check((:'mt'::jsonb->>'balance')::int = token_balance(:'dan')
  and (:'mt'::jsonb->>'convert_max')::int = least((token_balance(:'dan') / 2) * 2, ((175 - weekly_capped_coins(:'dan')) / 5) * 2)
  and (:'mt'::jsonb->>'battle_today')::int = 12 and (:'mt'::jsonb->>'today')::int = 28,
  'my_tokens: balance, today''s capped tokens and the most you can convert');
set role authenticated; select pg_temp.as_user(:'finn');
select pg_temp.check(pg_temp.fails('select convert_tokens(2, ''conv-finn-0001'')', 'weekly coin limit'), 'convert: refused once the weekly coin cap is used');
reset role;

-- ============================================================ tutor grant / remove
select token_balance(:'finn') as finn_bal0 \gset
set role authenticated; select pg_temp.as_user(:'dan');
select pg_temp.check(pg_temp.fails(format('select tutor_grant_tokens(%L, 100, ''me'')', :'dan'), 'tutor only')
  and pg_temp.fails(format('select tutor_remove_tokens(%L, 1, ''x'')', :'eve'), 'tutor only'), 'students cannot grant or remove tokens');
select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails(format('select tutor_grant_tokens(%L, 10, ''  '')', :'finn'), 'add a reason'), 'tutor grant needs a reason');
select pg_temp.check(pg_temp.fails(format('select tutor_grant_tokens(%L, 0, ''x'')', :'finn'), 'between 1 and 1000'), 'tutor grant amount is checked');
select tutor_grant_tokens(:'finn', 10, 'Helped Ben with binary', 'grant-finn-0001') as g1 \gset
select tutor_grant_tokens(:'finn', 10, 'Helped Ben with binary', 'grant-finn-0001') as g2 \gset
reset role;
select pg_temp.check(token_balance(:'finn') = :finn_bal0 + 10 and (:'g2'::jsonb->>'duplicate')::boolean, 'tutor grant: added once per request id');
select pg_temp.check(exists (select 1 from notifications where user_id = :'finn' and title = 'Your tutor gave you +10 tokens'
  and body = 'Helped Ben with binary'), 'tutor grant: the student is told how many and why');
set role authenticated; select pg_temp.as_user(:'tutor');
select tutor_remove_tokens(:'finn', 1000, 'Battle farming') as r1 \gset
select pg_temp.check(pg_temp.fails(format('select tutor_remove_tokens(%L, 5, ''again'')', :'finn'), 'no tokens'), 'tutor remove: nothing to remove at 0');
reset role;
select pg_temp.check((:'r1'::jsonb->>'removed')::int = :finn_bal0 + 10 and token_balance(:'finn') = 0, 'tutor remove: never below 0');
select pg_temp.check(pg_temp.fails(format('update token_ledger set amount = 1000 where user_id = %L', :'dan'), 'append-only')
  and pg_temp.fails(format('delete from token_ledger where user_id = %L', :'dan'), 'append-only'), 'ledger rows cannot be edited or deleted');
select token_earn(:'leo', 'class', 10, 'x', 'test:leo');
delete from auth.users where id = :'leo';
select pg_temp.check(not exists (select 1 from token_ledger where user_id = :'leo'), 'deleting an account still removes its ledger rows');

-- ============================================================ who can see and do what
set role authenticated; select pg_temp.as_user(:'eve');
select count(*) as eve_rows, count(*) filter (where user_id <> :'eve') as eve_sees_others from token_ledger \gset
select count(*) as rules_visible from economy_rules \gset
select pg_temp.check(:eve_rows > 0 and :eve_sees_others = 0, 'students see only their own token rows');
select pg_temp.check(:rules_visible >= 21, 'students can read the rules');   -- 21 from 0037, more from later updates
select pg_temp.check(pg_temp.fails(format('insert into token_ledger(user_id, request_id, source, amount) values (%L, ''hack'', ''tutor_grant'', 999)', :'eve'), 'permission denied')
  and pg_temp.fails('insert into study_days values (auth.uid(), current_date - 1)', 'permission denied')
  and pg_temp.fails('insert into comebacks(user_id) values (auth.uid())', 'permission denied')
  and pg_temp.fails('update economy_rules set value = 1000 where key = ''tokens_quiz_pass''', 'permission denied'),
  'students cannot write tokens, study days, comebacks or rules');
select pg_temp.check(pg_temp.fails(format('select token_earn(%L, ''class'', 50, ''x'', ''hack'')', :'eve'), 'permission denied')
  and pg_temp.fails(format('select scholar_status(%L)', :'dan'), 'permission denied')
  and pg_temp.fails(format('select award_xp(%L, 1, ''quiz'')', :'eve'), 'permission denied'),
  'students cannot call the internal functions');
select count(*) as eve_overview from token_overview() \gset
select pg_temp.as_user(:'tutor');
select count(*) as tutor_overview from token_overview() \gset
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select count(*) from token_ledger', 'permission denied')
  and pg_temp.fails('select my_tokens()', 'permission denied'), 'signed-out visitors get nothing');
reset role;
select count(*) as editor_overview from token_overview() \gset
select pg_temp.check(:eve_overview = 0 and :tutor_overview > 10 and :editor_overview = :tutor_overview,
  'token overview: the tutor and the SQL editor see every student, students see nothing');

-- ============================================================ Scholar
-- Gus is new (10 days of history): the 20-of-30 rule scaled to 10 days = 7 study days needed
insert into study_days(user_id, day) select :'gus', today_local() - d from unnest(array[9, 7, 6, 4, 3, 1, 0]) d;
select scholar_status(:'gus') as gs \gset
select pg_temp.check((:'gs'::jsonb->>'scholar')::boolean and (:'gs'::jsonb->>'needed')::int = 7 and (:'gs'::jsonb->>'new_rule')::boolean,
  'Scholar, new student: 7 of their 10 days');
delete from study_days where user_id = :'gus' and day = today_local() - 3;
set role authenticated; select pg_temp.as_user(:'gus');
select my_scholar() as gs2 \gset
reset role;
select pg_temp.check(not (:'gs2'::jsonb->>'scholar')::boolean and (:'gs2'::jsonb->>'days')::int = 6,
  'Scholar, new student: 6 of 10 is not enough (students can check their own)');
-- Hana has 60 days of history and studied 20 of the last 30
insert into study_days(user_id, day) select :'hana'::uuid, today_local() - 59 union all select :'hana'::uuid, today_local() - d from generate_series(10, 29) d;
select scholar_status(:'hana') as hs \gset
select pg_temp.check((:'hs'::jsonb->>'scholar')::boolean and (:'hs'::jsonb->>'needed')::int = 20 and not (:'hs'::jsonb->>'new_rule')::boolean,
  'Scholar: 20 study days in the last 30');
set role authenticated; select pg_temp.as_user(:'hana');
select pg_temp.check(pg_temp.fails('select use_comeback()', 'Scholar already'), 'comeback: not while you are a Scholar');
reset role;
delete from study_days where user_id = :'hana' and day = today_local() - 10;
select pg_temp.check(not (scholar_status(:'hana')->>'scholar')::boolean, 'Scholar: 19 of 30 is not enough');
-- Ira misses yesterday but a Streak Freeze covers it: the streak lives on, yesterday is still not a study day
insert into study_days(user_id, day) select :'ira', today_local() - d from generate_series(2, 5) d;
update profiles set last_study_date = today_local() - 2, streak = 4, best_streak = 4, streak_freezes = 1 where id = :'ira';
select award_xp(:'ira', 10, 'quiz', 'test', null, 0, true);
select pg_temp.check((select streak = 5 and streak_freezes = 0 from profiles where id = :'ira')
  and exists (select 1 from study_days where user_id = :'ira' and day = today_local())
  and not exists (select 1 from study_days where user_id = :'ira' and day = today_local() - 1)
  and (scholar_status(:'ira')->>'days')::int = 5, 'a Streak Freeze day keeps the streak but never counts for Scholar');

-- ============================================================ comebacks
insert into study_days(user_id, day) values (:'jay', today_local() - 40), (:'jay', today_local() - 1);
set role authenticated; select pg_temp.as_user(:'jay');
select use_comeback() as cb \gset
select pg_temp.check(pg_temp.fails('select use_comeback()', 'one comeback every 30 days'), 'comeback: one per 30 days');
select equip_item('title', 't-comeback');
reset role;
select pg_temp.check((:'cb'::jsonb->>'window_from')::date = today_local() and (:'cb'::jsonb->>'new_rule')::boolean
  and (select count(*) from comebacks where user_id = :'jay') = 1, 'comeback: the Scholar window restarts today (new-student rule)');
select pg_temp.check((select title from profiles where id = :'jay') = 'The Comeback Kid'
  and exists (select 1 from notifications where user_id = :'jay' and title = 'Comeback started'), 'comeback: earns the title The Comeback Kid');
insert into study_days(user_id, day) values (:'kim', today_local() - 50), (:'kim', today_local() - 20);
insert into comebacks(user_id, used_at) values (:'kim', now() - interval '10 days');
set role authenticated; select pg_temp.as_user(:'kim');
select pg_temp.check(pg_temp.fails('select use_comeback()', 'one comeback every 30 days'), 'comeback: 10 days after the last one is too soon');
reset role;
update comebacks set used_at = now() - interval '31 days' where user_id = :'kim';
set role authenticated; select pg_temp.as_user(:'kim');
select (use_comeback())->>'window_from' as kim_from \gset
select pg_temp.as_user(:'noah');
select pg_temp.check(pg_temp.fails('select use_comeback()', 'need some history'), 'comeback: not without any study history');
select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails('select use_comeback()', 'only students'), 'comeback: students only');
select pg_temp.as_user(:'dan');
select pg_temp.check(pg_temp.fails('select buy_item((select id from shop_items where code = ''t-comeback''))', 'not available'),
  'The Comeback Kid is not sold in the shop');
reset role;
select pg_temp.check(:'kim_from'::date = today_local(), 'comeback: allowed again after 30 days');

-- ============================================================ running the update again with real data
update economy_rules set value = 21 where key = 'scholar_min_days';
select count(*) as rows_before, sum(amount) as sum_before from token_ledger \gset
delete from study_days where user_id = :'dan';
\i supabase/migrations/0037_tokens_scholar.sql
select pg_temp.check((select value from economy_rules where key = 'scholar_min_days') = 21, 're-run: tuned rules are kept');
select pg_temp.check((select count(*) from token_ledger) = :rows_before and (select sum(amount) from token_ledger) = :sum_before,
  're-run: the ledger is untouched');
select pg_temp.check(exists (select 1 from study_days where user_id = :'dan' and day = today_local()), 're-run: study days are filled in from past activity');
select pg_temp.check(exists (select 1 from user_items ui join shop_items s on s.id = ui.item_id where ui.user_id = :'jay' and s.code = 't-comeback')
  and (select not active and reward_only from shop_items where code = 't-comeback'), 're-run: Comeback Kid owners keep it and it stays off sale');
update economy_rules set value = 20 where key = 'scholar_min_days';
