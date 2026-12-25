-- Game API v6 (0045): quiz_answers, duel_result, milestone rewards, notes for the game's book, the profile's new fields
-- (week_xp, track, milestones, theme), boards without website names. Runs after phase9.sql, with fresh students.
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
-- phase9.sql re-ran 0044, so apply 0045 again, as Fun would: last
\i supabase/migrations/0045_game_v6.sql
-- 0050 (v8) gave game_notes a subject: back to 0045's own game_notes for these checks (study_desk.sql updates again)
drop function if exists game_notes(bigint, integer, text);

\set tutor '00000000-0000-0000-0000-000000000001'
\set gus '00000000-0000-0000-0000-0000000000b1'
\set hal '00000000-0000-0000-0000-0000000000b2'
\set ivy '00000000-0000-0000-0000-0000000000b3'
\set jo '00000000-0000-0000-0000-0000000000b4'
\set kim '00000000-0000-0000-0000-0000000000b5'
\set lu '00000000-0000-0000-0000-0000000000b6'
insert into auth.users values (:'gus', '{"full_name":"Gus","provider_id":"b1"}'), (:'hal', '{"full_name":"Hal","provider_id":"b2"}'),
  (:'ivy', '{"full_name":"Ivy","provider_id":"b3"}'), (:'jo', '{"full_name":"Jo","provider_id":"b4"}'),
  (:'kim', '{"full_name":"Kim","provider_id":"b5"}'), (:'lu', '{"full_name":"Lu","provider_id":"b6"}');
update profiles set status = 'approved', tier = 'O', subjects = '{computer-science}', game_roblox_id = 9801 where id = :'gus';
update profiles set status = 'approved', tier = 'O', subjects = '{accounting}', game_roblox_id = 9802 where id = :'hal';
update profiles set status = 'approved', tier = 'AS', game_roblox_id = 9803, theme = 'retro', theme_mode = 'dark',
  created_at = now() - interval '100 days' where id = :'ivy';
update profiles set status = 'approved', tier = 'AS', game_roblox_id = 9804, created_at = now() - interval '400 days' where id = :'jo';
update profiles set status = 'approved', tier = 'A', game_roblox_id = 9805 where id = :'kim';
update profiles set status = 'approved', tier = 'AS', created_at = now() - interval '370 days' where id = :'lu';
select game_xp_cap as old_cap from site_settings where id = 1 \gset
update site_settings set game_xp_cap = 400 where id = 1;
insert into xp_events(user_id, amount, coins, multiplier, reason, ref) values (:'gus', 60, 0, 2, 'quiz', 'v6:boosted');

select pg_temp.check(game_api_version() = 6 and econ_int('game_quiz_xp_per_right') = 5 and econ_int('game_duel_win_xp') = 20
  and econ_int('game_duel_draw_xp') = 10 and econ_int('game_duel_daily') = 5 and econ_int('game_duel_per_opponent') = 3
  and econ_int('milestone_tycoon_xp') = 250 and econ_int('milestone_tycoon_coins') = 50 and econ_int('milestone_as_xp') = 150
  and econ_int('milestone_as_coins') = 25, 'API version 6 and its economy rules');
select pg_temp.check(to_regprocedure('game_track(bigint)') is null and to_regprocedure('game_tycoon_complete(bigint)') is null,
  'the v5 track and tycoon_complete functions are gone (profile.track and milestone replace them)');

-- ---------------------------------------------------------------- profile
select game_profile(9801) as pg \gset
select pg_temp.check((:'pg'::jsonb ->> 'week_xp')::int = 30 and (:'pg'::jsonb ->> 'week_xp')::bigint = weekly_study_xp(:'gus')
  and (:'pg'::jsonb ->> 'week_resets_at')::timestamptz = local_week_start() + interval '7 days'
  and (:'pg'::jsonb ->> 'alltime_xp')::bigint = (select lifetime_xp + xp from profiles where id = :'gus')
  and (:'pg'::jsonb ->> 'days_enrolled')::int = 0 and (:'pg'::jsonb ->> 'weeks_enrolled')::int = 0,
  'profile: week_xp (base XP since Monday, Mauritius time), when it resets, all-time XP, days enrolled');
select pg_temp.check(:'pg'::jsonb -> 'track' ->> 'name' = 'standard' and (:'pg'::jsonb -> 'track' ->> 'cost_percent')::int = 100
  and (:'pg'::jsonb -> 'track' ->> 'on_leaderboards')::boolean and :'pg'::jsonb -> 'track' -> 'as_year_at' = 'null'
  and :'pg'::jsonb -> 'milestones' = '[]' and :'pg'::jsonb ->> 'theme' = 'bloxy' and :'pg'::jsonb ->> 'theme_mode' = 'light',
  'profile: O Level standard track, no milestones, the default theme');
select pg_temp.check(game_profile(9805) -> 'track' ->> 'name' = 'a_fast' and (game_profile(9805) -> 'track' ->> 'cost_percent')::int = 40
  and (game_profile(9805) -> 'track' ->> 'gate_divisor')::numeric = 3.5 and not (game_profile(9805) -> 'track' ->> 'on_leaderboards')::boolean,
  'profile: A Level fast track, 40% cost, 3.5x shorter gates, off the boards');
select pg_temp.check(game_profile(9803) -> 'track' ->> 'name' = 'as' and (game_profile(9803) ->> 'days_enrolled')::int = 100
  and (game_profile(9803) -> 'track' ->> 'as_year_at')::date = (select (created_at at time zone 'Indian/Mauritius')::date + 365 from profiles where id = :'ivy')
  and game_profile(9803) ->> 'theme' = 'retro' and game_profile(9803) ->> 'theme_mode' = 'dark',
  'profile: AS track with the date of the one-year milestone; Ivy''s retro theme in dark mode');
select pg_temp.check(game_profile(9899) = '{"linked": false}', 'profile for an unlinked account: linked false');
set role authenticated; select pg_temp.as_user(:'gus');
update profiles set theme_mode = 'dark' where id = auth.uid();
select pg_temp.check((select theme_mode from profiles where id = :'gus') = 'dark', 'a student saves their own light/dark mode');
select pg_temp.check(pg_temp.fails('update profiles set theme_mode = ''purple'' where id = auth.uid()', 'theme_mode_check'), 'only light or dark');
update profiles set theme_mode = 'light' where id = auth.uid();
reset role;

-- ---------------------------------------------------------------- boards: never a website name
select game_leaderboard('alltime', 50, 9801) as lb \gset
select pg_temp.check(jsonb_array_length(:'lb'::jsonb -> 'rows') > 0
  and not exists (select 1 from jsonb_array_elements(:'lb'::jsonb -> 'rows') r where r ? 'name')
  and not exists (select 1 from jsonb_array_elements(:'lb'::jsonb -> 'rows') r where not r ? 'roblox_id')
  and (:'lb'::jsonb -> 'me' ->> 'on_board')::boolean, 'game boards: roblox_id, title, level and XP, no website names');

-- ---------------------------------------------------------------- quiz_answers
create temp table qa as select q.id, k.correct, jsonb_array_length(q.options) as n, row_number() over (order by q.id) as i
  from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id join chapters ch on ch.id = q.chapter_id
  where c.slug = 'o-computer-science' and q.source = 'quiz' and q.battle_ok and is_live(ch.status, ch.release_at) order by q.id limit 6;
insert into revision_questions(id, student_id, course_id, prompt, options, correct)
select '00000000-0000-0000-0000-00000000bb01', :'gus', c.id, 'Binary of 5?', '["101", "110"]', 0 from courses c where c.slug = 'o-computer-science';
insert into revision_questions(id, student_id, course_id, prompt, options, correct)
select '00000000-0000-0000-0000-00000000bb02', :'gus', c.id, 'Bits in a byte?', '["4", "8"]', 1 from courses c where c.slug = 'o-computer-science';
-- the round: 2 bank right, 1 bank wrong, the tutor's question right, one with no answer in time, one unknown id
select (select id from qa where i = 3) as wrong_q, (select id from qa where i = 4) as late_q,
  ((select jsonb_agg(jsonb_build_object('question_id', id, 'choice', case when i = 3 then (correct + 1) % n else correct end, 'ms', 2500.4) order by i) from qa where i <= 3)
  || jsonb_build_array(jsonb_build_object('question_id', '00000000-0000-0000-0000-00000000bb01', 'choice', 0),
                       jsonb_build_object('question_id', (select id from qa where i = 4), 'choice', null),
                       jsonb_build_object('question_id', '00000000-0000-0000-0000-00000000bb02'),
                       jsonb_build_object('question_id', '00000000-0000-0000-0000-0000000000ff', 'choice', 1)))::text as round1,
  (select jsonb_agg(jsonb_build_object('question_id', id, 'choice', correct)) from qa where i = 5)::text as round2,
  (select xp from profiles where id = :'gus') as gus_xp0 \gset
select game_quiz_answers(9801, 'match-v6-0001', :'round1'::jsonb, 'quiz_battle') as r1 \gset
select pg_temp.check((:'r1'::jsonb ->> 'right')::int = 3 and (:'r1'::jsonb ->> 'wrong')::int = 1 and (:'r1'::jsonb ->> 'ignored')::int = 2
  and (:'r1'::jsonb ->> 'xp')::int = 15 and not (:'r1'::jsonb ->> 'duplicate')::boolean and not (:'r1'::jsonb ->> 'capped')::boolean,
  'quiz answers: 3 right (bank and the tutor''s own) = 15 XP, 1 wrong; no answer and an unknown id change nothing');
select pg_temp.check((select xp from profiles where id = :'gus') = :gus_xp0 + 15
  and exists (select 1 from review_items where user_id = :'gus' and question_id = :'wrong_q')
  and not exists (select 1 from review_items where user_id = :'gus' and question_id = :'late_q')
  and (select is_right and choice = 0 from revision_questions where id = '00000000-0000-0000-0000-00000000bb01')
  and (select answered_at is null from revision_questions where id = '00000000-0000-0000-0000-00000000bb02')
  and (select ms from game_answers where user_id = :'gus' and question_id = :'wrong_q') = 2500,
  'the wrong one is in Fix my mistakes, the tutor''s question is marked right, the unanswered one comes again');
select pg_temp.check((select count(*) from xp_events where user_id = :'gus' and reason = 'game' and ref = 'quiz-battle:match-v6-0001') = 1
  and exists (select 1 from game_answers where user_id = :'gus' and match_id = 'match-v6-0001' and mode = 'quiz-battle'),
  'the mini-game''s name is kept for the mistakes page ("Roblox Quiz battle")');
select game_quiz_answers(9801, 'match-v6-0001', :'round1'::jsonb, 'quiz_battle') as r2 \gset
select pg_temp.check((:'r2'::jsonb ->> 'duplicate')::boolean and (:'r2'::jsonb ->> 'xp')::int = 0 and (:'r2'::jsonb ->> 'right')::int = 0
  and (select xp from profiles where id = :'gus') = :gus_xp0 + 15, 'the same answers again (a retry): nothing more');
select game_quiz_answers(9801, 'match-v6-0001', :'round2'::jsonb) as r3 \gset
select pg_temp.check((:'r3'::jsonb ->> 'right')::int = 1 and (:'r3'::jsonb ->> 'xp')::int = 5 and not (:'r3'::jsonb ->> 'duplicate')::boolean,
  'the same match''s in-game questions sent after its question round still count');
update site_settings set game_xp_cap = (select coalesce(sum(amount), 0) from xp_events where user_id = :'gus' and reason = 'game'
  and (created_at at time zone 'Indian/Mauritius')::date = today_local()) + 3 where id = 1;
select game_quiz_answers(9801, 'match-v6-0002', (select jsonb_agg(jsonb_build_object('question_id', id, 'choice', correct)) from qa where i = 6)) as r4 \gset
select pg_temp.check((:'r4'::jsonb ->> 'right')::int = 1 and (:'r4'::jsonb ->> 'xp')::int = 3 and (:'r4'::jsonb ->> 'capped')::boolean,
  'the tutor''s daily game XP cap still applies');
update site_settings set game_xp_cap = 400 where id = 1;
select pg_temp.check(game_quiz_answers(9899, 'match-v6-0003', '[]') = '{"linked": false}', 'quiz answers for an unlinked account: linked false');
select pg_temp.check(pg_temp.fails('select game_quiz_answers(9801, ''match-v6-0004'', ''[]'', ''Quiz Battle!'')', 'bad game name')
  and pg_temp.fails('select game_quiz_answers(9801, ''m'', ''[]'')', 'bad match id')
  and pg_temp.fails('select game_quiz_answers(9801, ''match-v6-0004'', (select jsonb_agg(jsonb_build_object(''question_id'', gen_random_uuid())) from generate_series(1, 61)))', 'at most 60')
  and pg_temp.fails('select game_quiz_answers(9801, ''match-v6-0004'', ''[{"question_id": "nope"}]'')', 'bad answer'),
  'quiz answers: bad game name, match id, too many or bad answers are refused');

-- ---------------------------------------------------------------- duel_result
create or replace function pg_temp.duel(m text, a bigint, b bigint, w int) returns jsonb language sql as $$
  select game_duel_result(m, jsonb_build_array(jsonb_build_object('roblox_id', a, 'right', 4, 'health_left', 60, 'won', w = 1),
                                               jsonb_build_object('roblox_id', b, 'right', 2, 'health_left', 0, 'won', w = 2)));
$$;
select (select xp from profiles where id = :'gus') as gus_xp1, (select xp from profiles where id = :'hal') as hal_xp1,
  (select coins from profiles where id = :'gus') as gus_coins1, token_balance(:'gus') as gus_tokens1 \gset
select pg_temp.duel('duel-v6-0001', 9801, 9802, 1) as d1 \gset
select pg_temp.check((:'d1'::jsonb ->> 'ok')::boolean and not (:'d1'::jsonb ->> 'duplicate')::boolean
  and :'d1'::jsonb -> 'players' -> 0 ->> 'result' = 'win' and (:'d1'::jsonb -> 'players' -> 0 ->> 'xp')::int = 20
  and :'d1'::jsonb -> 'players' -> 1 ->> 'result' = 'loss' and (:'d1'::jsonb -> 'players' -> 1 ->> 'xp')::int = 0
  and (:'d1'::jsonb -> 'players' -> 1 ->> 'counted')::boolean, 'duel: the winner gets 20 XP, the loser none; both counted');
select pg_temp.check((select xp from profiles where id = :'gus') = :gus_xp1 + 20 and (select coins from profiles where id = :'gus') = :gus_coins1
  and token_balance(:'gus') = :gus_tokens1 and (select right_answers = 4 and health_left = 60 from game_duel_players where match_id = 'duel-v6-0001' and roblox_id = 9801),
  'no coins or tokens from a duel; the right answers and health left are kept');
select pg_temp.duel('duel-v6-0001', 9801, 9802, 2) as d1b \gset
select pg_temp.check((:'d1b'::jsonb ->> 'duplicate')::boolean and :'d1b'::jsonb -> 'players' -> 0 ->> 'result' = 'win'
  and (select xp from profiles where id = :'gus') = :gus_xp1 + 20, 'the same match again: recorded once, the first result stands');
select pg_temp.duel('duel-v6-0002', 9801, 9802, 0) as d2 \gset
select pg_temp.check(:'d2'::jsonb -> 'players' -> 0 ->> 'result' = 'draw' and (:'d2'::jsonb -> 'players' -> 0 ->> 'xp')::int = 10
  and (:'d2'::jsonb -> 'players' -> 1 ->> 'xp')::int = 10 and (select winner_roblox is null from game_duels where match_id = 'duel-v6-0002'),
  'a draw: 10 XP each');
select pg_temp.duel('duel-v6-0003', 9802, 9801, 1) as d3 \gset
select pg_temp.duel('duel-v6-0004', 9801, 9802, 1) as d4 \gset
select pg_temp.check((:'d3'::jsonb -> 'players' -> 0 ->> 'counted')::boolean and not (:'d4'::jsonb -> 'players' -> 0 ->> 'counted')::boolean
  and (:'d4'::jsonb -> 'players' -> 0 ->> 'xp')::int = 0 and :'d4'::jsonb -> 'players' -> 0 ->> 'result' = 'win',
  'only 3 duels a day against the same player count; the 4th is recorded for nothing');
update economy_rules set value = 3 where key = 'game_duel_daily';
select pg_temp.duel('duel-v6-0005', 9801, 9877, 1) as d5 \gset
select pg_temp.check(not (:'d5'::jsonb -> 'players' -> 0 ->> 'counted')::boolean and not (:'d5'::jsonb -> 'players' -> 1 ->> 'linked')::boolean
  and (select user_id is null from game_duel_players where match_id = 'duel-v6-0005' and roblox_id = 9877),
  'the daily duel limit; an opponent who isn''t linked is kept as a Roblox player only');
update economy_rules set value = 5 where key = 'game_duel_daily';
select pg_temp.check(pg_temp.duel('duel-v6-0006', 9877, 9878, 1) -> 'players' -> 0 ->> 'linked' = 'false'
  and not exists (select 1 from game_duels where match_id = 'duel-v6-0006'), 'nobody linked: nothing to record');
select pg_temp.check(pg_temp.fails('select game_duel_result(''duel-v6-0007'', ''[{"roblox_id": 9801}]'')', 'exactly 2')
  and pg_temp.fails('select game_duel_result(''duel-v6-0007'', ''[{"roblox_id": 9801}, {"roblox_id": 9801}]'')', 'two different')
  and pg_temp.fails('select game_duel_result(''duel-v6-0007'', ''[{"roblox_id": 9801, "won": true}, {"roblox_id": 9802, "won": true}]'')', 'only one')
  and pg_temp.fails('select game_duel_result(''duel-v6-0007'', ''[{"roblox_id": "x"}, {"roblox_id": 9802}]'')', 'bad player')
  and pg_temp.fails('select game_duel_result(''d'', ''[{"roblox_id": 9801}, {"roblox_id": 9802}]'')', 'bad match id'),
  'duel: exactly two different players, one winner at most, a proper match id');
set role authenticated; select pg_temp.as_user(:'gus');
select pg_temp.check((select value from get_leaderboard('battles', 500) where id = :'gus') = 1
  and (select value from get_leaderboard('battles', 500) where id = :'hal') = 1,
  'battle-wins board: each counted duel win (Gus duel 1, Hal duel 3), not the uncounted one');
select pg_temp.check((select count(*) from game_duel_players) = 5 and not exists (select 1 from game_duel_players where user_id is distinct from :'gus'),
  'a student sees only their own duel results');
reset role;

-- ---------------------------------------------------------------- milestone
select (select xp from profiles where id = :'gus') as gus_xp2, (select coins from profiles where id = :'gus') as gus_coins2 \gset
select game_milestone(9801, 'tycoon_complete') as m1 \gset
select pg_temp.check((:'m1'::jsonb ->> 'ok')::boolean and not (:'m1'::jsonb ->> 'duplicate')::boolean and :'m1'::jsonb ->> 'milestone' = 'tycoon_complete'
  and (:'m1'::jsonb ->> 'xp')::int = 250 and (:'m1'::jsonb ->> 'coins')::int = 50 and :'m1'::jsonb ->> 'title' = 'Academy Architect'
  and jsonb_array_length(:'m1'::jsonb -> 'items') = 3, 'tycoon complete: 250 XP and 50 coins, the Academy Architect title and two cosmetics');
-- (the 250 XP can also finish a site challenge, which pays its own XP: check the milestone's own payment)
select pg_temp.check((select amount = 250 and coins = 50 from xp_events where user_id = :'gus' and reason = 'milestone' and ref = 'tycoon_complete')
  and (select xp from profiles where id = :'gus') >= :gus_xp2 + 250 and (select coins from profiles where id = :'gus') >= :gus_coins2 + 50
  and (select title from profiles where id = :'gus') = 'Academy Architect'
  and (select count(*) from notifications where user_id = :'gus' and body like '%Reward: 250 XP and 50 coins.') = 1,
  'paid on the website, the title is worn, the student is told');
select game_milestone(9801, 'tycoon_complete') as m2 \gset
select pg_temp.check((:'m2'::jsonb ->> 'duplicate')::boolean and (:'m2'::jsonb ->> 'xp')::int = 250
  and (select count(*) from xp_events where user_id = :'gus' and reason = 'milestone') = 1,
  'again (the game retries): duplicate, says what was paid, pays nothing more');
select pg_temp.check(game_milestone(9801, 'as_one_year') ->> 'error' = 'not_eligible' and not (game_milestone(9801, 'as_one_year') ->> 'ok')::boolean,
  'as_one_year for an O Level student: not eligible');
select pg_temp.check(game_milestone(9803, 'as_one_year') ->> 'error' = 'not_yet'
  and (game_milestone(9803, 'as_one_year') ->> 'due_on')::date = (select (created_at at time zone 'Indian/Mauritius')::date + 365 from profiles where id = :'ivy')
  and not exists (select 1 from profile_milestones where user_id = :'ivy'), 'as_one_year after 100 days: not yet, with the date');
select game_milestone(9804, 'as_one_year') as m3 \gset
select pg_temp.check((:'m3'::jsonb ->> 'ok')::boolean and :'m3'::jsonb ->> 'milestone' = 'as_one_year' and (:'m3'::jsonb ->> 'xp')::int = 150
  and (:'m3'::jsonb ->> 'coins')::int = 25 and :'m3'::jsonb ->> 'title' = 'AS Graduate'
  and game_profile(9804) -> 'milestones' -> 0 ->> 'key' = 'as_one_year' and game_profile(9804) -> 'milestones' -> 0 ->> 'title' = 'AS Graduate',
  'as_one_year after 400 days: 150 XP, 25 coins, AS Graduate; the profile lists it by its API name');
select pg_temp.check(pg_temp.fails('select game_milestone(9801, ''as_year'')', 'tycoon_complete or as_one_year')
  and game_milestone(9899, 'tycoon_complete') = '{"linked": false}', 'unknown milestone refused; unlinked account: linked false');
-- given by 0044 before rewards existed: the reward is paid the next time
insert into profile_milestones(user_id, key) values (:'kim', 'tycoon_complete');
select game_milestone(9805, 'tycoon_complete') as m4 \gset
select pg_temp.check(not (:'m4'::jsonb ->> 'duplicate')::boolean and (:'m4'::jsonb ->> 'xp')::int = 250
  and (select count(*) from notifications where user_id = :'kim' and title like '%Milestone reward%') = 1,
  'a milestone given before rewards existed gets its reward once (A Level students can finish the tycoon too)');
select track_tick() as tick1 \gset
select pg_temp.check(:tick1 >= 1 and (select reward_paid and xp = 150 and coins = 25 from profile_milestones where user_id = :'lu' and key = 'as_year'),
  'the daily tick gives an AS student (370 days, not in the game) the milestone and its reward');
select track_tick() as tick2 \gset
select pg_temp.check(:tick2 = 0, 'and only once');

-- ---------------------------------------------------------------- notes
set role authenticated; select pg_temp.as_user(:'gus');
select note_add('Photosynthesis   makes glucose ', 'Biology') as n1 \gset
select pg_temp.check((select body = 'Photosynthesis makes glucose' and topic = 'Biology' and not from_tutor from study_notes where id = :'n1'),
  'a student writes a note (spaces tidied)');
select pg_temp.check(pg_temp.fails('select note_add(''see https://example.com'')', 'no links')
  and pg_temp.fails('select note_add(''ask @bloxy101 about it'')', 'no links')
  and pg_temp.fails('select note_add(''notes on mysite.com'')', 'no links')
  and pg_temp.fails('select note_add(repeat(''x'', 141))', '140 characters')
  and pg_temp.fails('select note_add(''   '')', 'write the note')
  and pg_temp.fails('select note_add(''ok'', repeat(''t'', 41))', '40 characters')
  and pg_temp.fails(format('select note_add(''hi'', null, %L)', :'hal'), 'your own book')
  and pg_temp.fails('insert into study_notes(student_id, body) values (auth.uid(), ''x'')', 'permission denied'),
  'notes: no links or @names, at most 140 characters (topics 40), only in your own book, only through note_add');
reset role; select pg_temp.as_user(:'tutor'); set role authenticated;
select note_add('Revise binary to hex', null, :'gus', (select id from courses where slug = 'o-computer-science')) as n2 \gset
select note_add('AND, OR and NOT gates', 'Logic', null, (select id from courses where slug = 'o-computer-science')) as n3 \gset
select pg_temp.check(pg_temp.fails('select note_add(''nobody'')', 'a student or a course'), 'the tutor picks a student or a course');
reset role; select pg_temp.as_user(:'gus'); set role authenticated;
select pg_temp.check((select count(*) from my_notes()) = 3 and (select from_tutor and shared from my_notes() where id = :'n3')
  and (select from_tutor and not shared from my_notes() where id = :'n2'), 'Gus''s book: his note, the tutor''s note for him, the tutor''s course note');
select pg_temp.check(not note_delete(:'n2') and exists (select 1 from study_notes where id = :'n2'), 'a student can''t delete the tutor''s notes');
reset role; select pg_temp.as_user(:'hal'); set role authenticated;
select pg_temp.check((select count(*) from my_notes()) = 0, 'Hal (Accounting) doesn''t get Computer Science notes');
reset role; select pg_temp.as_user('');
select game_notes(9801, 12) as gn \gset
select pg_temp.check((:'gn'::jsonb ->> 'linked')::boolean and jsonb_array_length(:'gn'::jsonb -> 'notes') = 3
  and exists (select 1 from jsonb_array_elements(:'gn'::jsonb -> 'notes') x where x ->> 'text' = 'AND, OR and NOT gates' and x ->> 'topic' = 'Logic' and (x ->> 'from_tutor')::boolean)
  and exists (select 1 from jsonb_array_elements(:'gn'::jsonb -> 'notes') x where x ->> 'text' = 'Revise binary to hex' and x ->> 'topic' = 'Computer Science')
  and exists (select 1 from jsonb_array_elements(:'gn'::jsonb -> 'notes') x where x ->> 'topic' = 'Biology' and not (x ->> 'from_tutor')::boolean)
  and not exists (select 1 from jsonb_array_elements(:'gn'::jsonb -> 'notes') x where x ? 'name' or x ? 'created_by'),
  'the game''s book: id, topic (the course when there is none), text, from_tutor, never a name');
select pg_temp.check(jsonb_array_length(game_notes(9801, 2) -> 'notes') = 2 and game_notes(9899) = '{"linked": false}',
  'at most count notes; unlinked account: linked false');
insert into study_notes(student_id, body, from_tutor, created_by) select :'gus', 'note ' || g, false, :'gus' from generate_series(1, 49) g;
select pg_temp.as_user(:'gus'); set role authenticated;
select pg_temp.check(pg_temp.fails('select note_add(''one too many'')', '50 notes'), 'at most 50 notes of your own');
select note_delete(:'n1') as del1 \gset
select pg_temp.check(:'del1'::boolean and not exists (select 1 from study_notes where id = :'n1'), 'a student deletes their own note');
reset role; select pg_temp.as_user('');
delete from study_notes where student_id = :'gus' and body like 'note %';

-- ---------------------------------------------------------------- who can call what
set role authenticated; select pg_temp.as_user(:'gus');
select pg_temp.check(pg_temp.fails('select game_quiz_answers(9801, ''match-v6-0009'', ''[]'')', 'permission denied')
  and pg_temp.fails('select pg_temp.duel(''duel-v6-0009'', 9801, 9802, 1)', 'permission denied')
  and pg_temp.fails('select game_milestone(9801, ''tycoon_complete'')', 'permission denied')
  and pg_temp.fails('select game_notes(9801)', 'permission denied')
  and pg_temp.fails(format('select notes_for(%L)', :'hal'), 'permission denied')
  and pg_temp.fails(format('select grant_milestone(%L, ''tycoon_complete'')', :'gus'), 'permission denied')
  and pg_temp.fails('select game_profile(9801)', 'permission denied'), 'students cannot call the game''s functions');
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select my_notes()', 'permission denied') and pg_temp.fails('select note_add(''x'')', 'permission denied'),
  'anon cannot read or write notes');
reset role;

-- ---------------------------------------------------------------- running the update again
update economy_rules set value = 7 where key = 'game_quiz_xp_per_right';
\i supabase/migrations/0045_game_v6.sql
select pg_temp.check(econ_int('game_quiz_xp_per_right') = 7 and (select count(*) from game_duels where match_id like 'duel-v6-%') = 5
  and (select count(*) from study_notes where id in (:'n2', :'n3')) = 2 and (select reward_paid from profile_milestones where user_id = :'gus' and key = 'tycoon_complete')
  and (select theme_mode from profiles where id = :'ivy') = 'dark',
  're-running 0045 keeps changed rules, duels, notes, paid milestones and saved themes');
update economy_rules set value = 5 where key = 'game_quiz_xp_per_right';
update site_settings set game_xp_cap = :old_cap where id = 1;
