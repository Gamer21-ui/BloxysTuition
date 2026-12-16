-- 0048: tutor events: exam week double XP and the live quiz, read by the game through the API action "events".
-- Runs after limited_warden.sql, with fresh students.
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
-- XP and the newest XP row of a student
create or replace function pg_temp.xp(u uuid) returns int language sql as $$ select xp from profiles where id = u $$;
create or replace function pg_temp.last_mult(u uuid) returns numeric language sql as $$
  select multiplier from xp_events where user_id = u order by id desc limit 1 $$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set ada '00000000-0000-0000-0000-0000000000e1'
\set ben '00000000-0000-0000-0000-0000000000e2'
\set cal '00000000-0000-0000-0000-0000000000e3'
\set dee '00000000-0000-0000-0000-0000000000e4'
insert into auth.users values (:'ada', '{"full_name":"Ada","provider_id":"e1"}'), (:'ben', '{"full_name":"Ben","provider_id":"e2"}'),
  (:'cal', '{"full_name":"Cal","provider_id":"e3"}'), (:'dee', '{"full_name":"Dee","provider_id":"e4"}');
update profiles set status = 'approved', tier = 'O' where id in (:'ada', :'ben', :'cal', :'dee');
update profiles set game_roblox_id = 9481 where id = :'cal';
update profiles set game_roblox_id = 9482 where id = :'dee';
-- Ben has the whole tycoon and a dragon: 2.50 + 0.50 = 3.00, capped at 2.75x XP (1.4375x coins)
insert into game_boosts(user_id, stages, pet) values (:'ben', 7, 'dragon');
select game_xp_cap as old_cap from site_settings where id = 1 \gset

-- ---------------------------------------------------------------- the update, run twice, keeps what the tutor set
update site_settings set double_xp = true, live_quiz_at = date_trunc('second', now()) - interval '1 minute' where id = 1;
\i supabase/migrations/0048_tutor_events.sql
\i supabase/migrations/0048_tutor_events.sql
select pg_temp.check((select double_xp and live_quiz_at is not null from site_settings where id = 1),
  'events: running the update again keeps the switch and a running quiz');
select pg_temp.check(econ_int('live_quiz_minutes') = 10, 'events: a live quiz lasts 10 minutes (economy rule live_quiz_minutes)');
update site_settings set double_xp = false, live_quiz_at = null where id = 1;
select pg_temp.check(game_events() = '{"ok": true, "events": {"double_xp": false, "live_quiz_at": null}}',
  'events: both off by default');

-- ---------------------------------------------------------------- who may call what
set role authenticated; select pg_temp.as_user(:'ada');
select pg_temp.check(pg_temp.fails('select tutor_set_double_xp(true)', 'tutor only')
  and pg_temp.fails('select tutor_live_quiz(true)', 'tutor only'), 'events: students can''t switch double XP or start a quiz');
select pg_temp.check(pg_temp.fails('select game_events()', 'permission denied')
  and pg_temp.fails('select xp_event_mult(''quiz'')', 'permission denied')
  and pg_temp.fails('select live_quiz_running()', 'permission denied'), 'events: only the game server reads the events');
reset role;
select pg_temp.check((select double_xp = false and live_quiz_at is null from site_settings where id = 1), 'events: the refused calls changed nothing');
set role service_role;
select pg_temp.check((game_events() ->> 'ok')::boolean, 'events: the game server (service role) reads them');
reset role;

-- ---------------------------------------------------------------- double XP
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(tutor_set_double_xp(true), 'double XP: the tutor switches it on');
reset role;
select pg_temp.check(game_events() -> 'events' -> 'double_xp' = 'true', 'double XP: the game sees it');

select pg_temp.xp(:'ada') as ada0, (select coins from profiles where id = :'ada') as ada_c0 \gset
select award_xp(:'ada', 10, 'quiz', 'events:q1', null, 6, true);
select pg_temp.check(pg_temp.xp(:'ada') = :ada0 + 20 and pg_temp.last_mult(:'ada') = 2
  and (select coins from profiles where id = :'ada') = :ada_c0 + 6, 'double XP: a quiz gives 2x XP, the coins stay the same');
select award_xp(:'ada', 10, 'homework', 'events:h1', null, 0, false);
select pg_temp.check(pg_temp.xp(:'ada') = :ada0 + 40, 'double XP: homework too');
select award_xp(:'ada', 10, 'bonus', 'events:b1', null, 0, false);
select award_xp(:'ada', 10, 'achievement', 'events:a1', null, 0, false);
select award_xp(:'ada', 10, 'challenge', 'events:c1', null, 0, false);
select pg_temp.check(pg_temp.xp(:'ada') = :ada0 + 70 and pg_temp.last_mult(:'ada') = 1,
  'double XP: tutor bonuses, achievements and challenges are not doubled');
select pg_temp.check(weekly_study_xp(:'ada') = 50, 'double XP: the weekly board counts XP before the 2x (10 + 10 + 30)');

-- stacks with the game boost: 2.75x (the cap) then 2x = 5.5x; coins only get the game boost
select pg_temp.xp(:'ben') as ben0, (select coins from profiles where id = :'ben') as ben_c0 \gset
select award_xp(:'ben', 10, 'homework', 'events:h2', null, 8, false);
select pg_temp.check(pg_temp.xp(:'ben') = :ben0 + 55 and pg_temp.last_mult(:'ben') = 5.5
  and (select coins from profiles where id = :'ben') = :ben_c0 + 12,
  'double XP: on top of the 2.75x game boost = 5.5x XP; coins get only the 1.4375x boost (8 -> 12)');

-- game XP: doubled, and still under the tutor's daily game XP cap
update site_settings set game_xp_cap = 400 where id = 1;
select pg_temp.xp(:'cal') as cal0, pg_temp.xp(:'dee') as dee0 \gset
select game_duel_result('events-duel-1', '[{"roblox_id": 9481, "right": 4, "won": true}, {"roblox_id": 9482, "right": 2}]') as duel \gset
select pg_temp.check(pg_temp.xp(:'cal') = :cal0 + 2 * econ_int('game_duel_win_xp') and pg_temp.xp(:'dee') = :dee0
  and (:'duel'::jsonb -> 'players' -> 0 ->> 'xp')::int = 2 * econ_int('game_duel_win_xp'),
  'double XP: a Duel Arena win gives 2x XP, and the game is told the doubled XP');
update site_settings set game_xp_cap = (game_today(:'cal') ->> 'xp_used')::int + 30 where id = 1;
select pg_temp.xp(:'cal') as cal1 \gset
select award_xp(:'cal', 10, 'game', 'events:g1', null, 0, false);
select award_xp(:'cal', 10, 'game', 'events:g2', null, 0, false);
select award_xp(:'cal', 10, 'game', 'events:g3', null, 0, false);
select pg_temp.check(pg_temp.xp(:'cal') = :cal1 + 30 and (game_today(:'cal') ->> 'xp_used')::int = (game_today(:'cal') ->> 'xp_cap')::int
  and not exists (select 1 from xp_events where user_id = :'cal' and ref = 'events:g3'),
  'double XP: game XP stops at the daily cap (20, then the last 10, then nothing)');

-- off again: back to normal
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(not tutor_set_double_xp(false), 'double XP: the tutor switches it off');
reset role;
select pg_temp.xp(:'ada') as ada1, pg_temp.xp(:'cal') as cal2 \gset
select award_xp(:'ada', 10, 'quiz', 'events:q2', null, 0, true);
update site_settings set game_xp_cap = (game_today(:'cal') ->> 'xp_used')::int + 30 where id = 1;
select award_xp(:'cal', 10, 'game', 'events:g4', null, 0, false);
select pg_temp.check(pg_temp.xp(:'ada') = :ada1 + 10 and pg_temp.xp(:'cal') = :cal2 + 10 and pg_temp.last_mult(:'ada') = 1,
  'double XP: off means 1x again, on the website and in the game');
select pg_temp.check(game_events() -> 'events' -> 'double_xp' = 'false', 'double XP: the game sees it off');
update site_settings set game_xp_cap = coalesce(:'old_cap'::int, 400) where id = 1;

-- ---------------------------------------------------------------- the live quiz
set role authenticated; select pg_temp.as_user(:'tutor');
select tutor_live_quiz(true) as q1 \gset
select tutor_live_quiz(true) as q1b \gset
reset role;
select pg_temp.check(:'q1'::timestamptz between now() - interval '5 seconds' and now()
  and date_trunc('second', :'q1'::timestamptz) = :'q1'::timestamptz and :'q1b'::timestamptz = :'q1'::timestamptz,
  'live quiz: Start sets it to now (whole seconds); a second press keeps the same quiz');
select pg_temp.check((game_events() -> 'events' ->> 'live_quiz_at')::timestamptz = :'q1'::timestamptz
  and game_events() -> 'events' ->> 'live_quiz_at' ~ '^\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d[+-]\d\d:\d\d$',
  'live quiz: the game gets the start time (ISO 8601, with its UTC offset)');
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(tutor_live_quiz(false) is null, 'live quiz: Stop');
reset role;
select pg_temp.check(game_events() -> 'events' -> 'live_quiz_at' = 'null', 'live quiz: stopped means null for the game');

-- over after live_quiz_minutes: null for the game, and Start begins a new one
update site_settings set live_quiz_at = date_trunc('second', now()) - interval '11 minutes' where id = 1;
select pg_temp.check(game_events() -> 'events' -> 'live_quiz_at' = 'null', 'live quiz: over after 10 minutes');
update economy_rules set value = 20 where key = 'live_quiz_minutes';
select pg_temp.check(game_events() -> 'events' ->> 'live_quiz_at' is not null, 'live quiz: the length is the economy rule');
update economy_rules set value = 10 where key = 'live_quiz_minutes';
set role authenticated; select pg_temp.as_user(:'tutor');
select tutor_live_quiz(true) as q2 \gset
reset role;
select pg_temp.check(:'q2'::timestamptz between now() - interval '5 seconds' and now(),
  'live quiz: Start after the last one ended begins a new one');
update site_settings set live_quiz_at = null where id = 1;

-- ---------------------------------------------------------------- the update's last query reads installed = true
select pg_temp.check((select exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'double_xp')
  and exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'live_quiz_at')
  and exists (select 1 from economy_rules where key = 'live_quiz_minutes')
  and to_regprocedure('game_events()') is not null and to_regprocedure('tutor_live_quiz(boolean)') is not null
  and pg_get_functiondef('award_xp(uuid,integer,text,text,tier,integer,boolean)'::regprocedure) like '%xp_event_mult%'),
  'events: the update check reads installed = true');
select set_config('request.jwt.claim.sub', '', false);
