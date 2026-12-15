-- Phase 9 (0044): level tracks, all-time and weekly boards, tycoon completion and AS one-year rewards, monthly shop vote.
-- Runs after speedups.sql, with fresh students.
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
\i supabase/migrations/0044_phase9.sql

\set ada '00000000-0000-0000-0000-0000000000a1'
\set cal '00000000-0000-0000-0000-0000000000a3'
\set dee '00000000-0000-0000-0000-0000000000a4'
\set fay '00000000-0000-0000-0000-0000000000a6'
insert into auth.users values (:'ada', '{"full_name":"Ada","provider_id":"a1"}'), (:'cal', '{"full_name":"Cal","provider_id":"a3"}'),
  (:'dee', '{"full_name":"Dee","provider_id":"a4"}'), (:'fay', '{"full_name":"Fay","provider_id":"a6"}');
update profiles set status = 'approved', tier = 'O', game_roblox_id = 9701 where id = :'ada';
update profiles set status = 'approved', tier = 'A', game_roblox_id = 9703, xp = 90000 where id = :'cal';
update profiles set status = 'approved', tier = 'AS', game_roblox_id = 9704, created_at = now() - interval '400 days' where id = :'dee';
update profiles set status = 'approved', tier = 'AS', created_at = now() - interval '366 days' where id = :'fay';
insert into xp_events(user_id, amount, coins, multiplier, reason, ref, created_at) values
  (:'ada', 275, 0, 2.75, 'quiz', 'p9:boosted', now()),
  (:'ada', 50, 0, 1, 'homework', 'p9:plain', now()),
  (:'ada', 500, 0, 1, 'quiz', 'p9:last-week', local_week_start() - interval '1 day');

select pg_temp.check(game_api_version() = 5 and econ_int('a_track_cost_percent') = 40 and econ('a_track_gate_divisor') = 3.5
  and econ_int('as_milestone_days') = 365, 'API version 5; A Level track 40% cost, 3.5x shorter gates; AS milestone at 365 days');

-- ---------------------------------------------------------------- boards
select pg_temp.check(weekly_study_xp(:'ada') = 150, 'weekly board: base XP since Monday (275 at 2.75x counts 100, last week doesn''t count)');
set role authenticated; select pg_temp.as_user(:'ada');
select pg_temp.check((select value from get_leaderboard('weekly', 500) where id = :'ada') = 150, 'the site''s weekly board shows Ada''s 150');
select pg_temp.check(not exists (select 1 from get_leaderboard('weekly', 500) where id = :'cal')
  and not exists (select 1 from get_leaderboard('xp', 500) where id = :'cal'), 'A Level (fast track) students are on neither board');
select pg_temp.check(exists (select 1 from get_leaderboard('monthly', 500) where id = :'cal'), 'other boards are unchanged');
reset role; set role service_role;
select game_leaderboard('weekly', 5, 9701) as lb \gset
select pg_temp.check(jsonb_array_length(:'lb'::jsonb -> 'rows') <= 5 and (:'lb'::jsonb -> 'me' ->> 'on_board')::boolean
  and (:'lb'::jsonb -> 'me' ->> 'xp')::int = 150 and (:'lb'::jsonb ->> 'resets_at')::timestamptz = local_week_start() + interval '7 days',
  'game weekly board: top 5, Ada''s own place and when it resets');
select game_leaderboard('alltime', 3, 9703) as lb2 \gset
select pg_temp.check(not (:'lb2'::jsonb -> 'me' ->> 'on_board')::boolean and :'lb2'::jsonb -> 'me' ->> 'reason' = 'a_level_track'
  and :'lb2'::jsonb -> 'rows' -> 0 ->> 'roblox_id' is distinct from '9703', 'game all-time board: Cal (A Level, 90,000 XP) is not on it');
select pg_temp.check(pg_temp.fails('select game_leaderboard(''daily'')', 'alltime or weekly'), 'only the two boards');

-- ---------------------------------------------------------------- level tracks
select game_track(9703) as t1 \gset
select pg_temp.check(:'t1'::jsonb ->> 'track' = 'a_fast' and (:'t1'::jsonb -> 'tycoon' ->> 'cost_percent')::int = 40
  and (:'t1'::jsonb -> 'tycoon' ->> 'gate_divisor')::numeric = 3.5 and not (:'t1'::jsonb ->> 'on_leaderboards')::boolean,
  'track: A Level fast track, 40% cost, gates 3.5x shorter, off the boards');
select game_track(9701) as t2 \gset
select pg_temp.check(:'t2'::jsonb ->> 'track' = 'standard' and (:'t2'::jsonb -> 'tycoon' ->> 'cost_percent')::int = 100
  and (:'t2'::jsonb ->> 'on_leaderboards')::boolean and :'t2'::jsonb -> 'milestones' = '[]', 'track: O Level standard');
select game_track(9704) as t3 \gset
select pg_temp.check(:'t3'::jsonb ->> 'track' = 'as' and :'t3'::jsonb -> 'milestones' -> 0 ->> 'key' = 'as_year'
  and :'t3'::jsonb -> 'milestones' -> 0 ->> 'title' = 'AS Graduate' and :'t3'::jsonb ->> 'title' = 'AS Graduate',
  'track: Dee (AS, 400 days) gets the AS Graduate title on the spot, and wears it');
select pg_temp.check(game_track(9799) = '{"linked": false}', 'track for an unlinked account: linked false');
reset role;
select game_track(9704) as t4 \gset
select pg_temp.check((select count(*) from profile_milestones where user_id = :'dee') = 1
  and (select count(*) from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'dee' and s.data ->> 'milestone' = 'as_year') = 2
  and (select count(*) from notifications where user_id = :'dee' and title like '%One year of AS%') = 1, 'Dee owns the title and the rare frame, told once');
select track_tick() as tick1 \gset
select pg_temp.check(:tick1 >= 1 and exists (select 1 from profile_milestones where user_id = :'fay' and key = 'as_year'), 'the daily tick gives Fay (AS, 366 days) hers');
select track_tick() as tick2 \gset
select pg_temp.check(:tick2 = 0, 'and only once');

-- ---------------------------------------------------------------- tycoon completion
set role service_role;
select game_tycoon_complete(9701) as c1 \gset
select pg_temp.check((:'c1'::jsonb ->> 'new')::boolean and jsonb_array_length(:'c1'::jsonb -> 'items') = 3 and :'c1'::jsonb ->> 'title' = 'Academy Architect',
  'tycoon complete: title + ultra-rare frame and name style');
select pg_temp.check(not (game_tycoon_complete(9701) ->> 'new')::boolean, 'tycoon complete again: nothing new');
select pg_temp.check(game_tycoon_complete(9799) = '{"linked": false}', 'tycoon complete for an unlinked account: linked false');
reset role;
update profiles set tier = 'AS', xp = 0, lifetime_xp = 0, prestige = 0, title = 'Something else' where id = :'ada';
select pg_temp.check((select count(*) from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'ada' and s.data ->> 'milestone' = 'tycoon_complete') = 3
  and exists (select 1 from profile_milestones where user_id = :'ada' and key = 'tycoon_complete')
  and (track_info(:'ada') -> 'milestones' -> 0 ->> 'title') = 'Academy Architect',
  'after a promotion and a reset the title and cosmetics are still on the profile');
update profiles set tier = 'O' where id = :'ada';

-- ---------------------------------------------------------------- monthly vote
insert into shop_items(code, kind, name, description, price, rarity, min_level, data, active, sort, tutor_only, reward_only) values
  ('vote-a', 'hat', 'Vote Hat A', 'test', 150, 'common', 1, '{}', false, 990, false, false),
  ('vote-b', 'hat', 'Vote Hat B', 'test', 200, 'common', 1, '{}', false, 991, false, false),
  ('vote-c', 'hat', 'Vote Hat C', 'test', 150, 'common', 1, '{}', false, 992, false, false),
  ('vote-d', 'hat', 'Vote Hat D', 'test', 120, 'common', 1, '{}', false, 993, false, false);
insert into shop_vote_items(month, item_id) select month_local(), id from shop_items where code in ('vote-a', 'vote-b');
-- students can't see items that aren't in the shop (RLS): the page gets them from shop_vote_state
select (select id from shop_items where code = 'vote-a') as vote_a, (select id from shop_items where code = 'vote-b') as vote_b,
       (select id from shop_items where code = 'vote-c') as vote_c \gset
set role authenticated; select pg_temp.as_user(:'ada');
select shop_vote(:'vote_a');
select shop_vote(:'vote_b');
select pg_temp.check((shop_vote_state() ->> 'my_vote')::uuid = :'vote_b'
  and jsonb_array_length(shop_vote_state() -> 'items') = 2
  and (select (e ->> 'votes')::int from jsonb_array_elements(shop_vote_state() -> 'items') e where e ->> 'name' = 'Vote Hat B') = 1
  and (select (e ->> 'votes')::int from jsonb_array_elements(shop_vote_state() -> 'items') e where e ->> 'name' = 'Vote Hat A') = 0,
  'a student votes and can change their vote; the page shows the counts');
select pg_temp.check(pg_temp.fails(format('select shop_vote(%L::uuid)', :'vote_c'), 'this month'), 'only this month''s items');
select pg_temp.check(pg_temp.fails(format('insert into shop_votes(month, user_id, item_id) values (month_local(), auth.uid(), %L)', :'vote_a'), 'permission denied'),
  'votes only through shop_vote');
reset role; select pg_temp.as_user('00000000-0000-0000-0000-000000000001'); set role authenticated;
select pg_temp.check(pg_temp.fails(format('select shop_vote(%L::uuid)', :'vote_a'), 'only students'), 'the tutor doesn''t vote');
reset role; select pg_temp.as_user('');
-- last month: C gets 2 votes, D gets 1. Two months ago: D alone, nobody voted.
insert into shop_vote_items(month, item_id) select (month_local() - interval '1 month')::date, id from shop_items where code in ('vote-c', 'vote-d');
insert into shop_vote_items(month, item_id) select (month_local() - interval '2 months')::date, id from shop_items where code = 'vote-d';
insert into shop_votes(month, user_id, item_id) select (month_local() - interval '1 month')::date, u, (select id from shop_items where code = 'vote-c')
  from unnest(array[:'ada', :'dee']::uuid[]) u;
insert into shop_votes(month, user_id, item_id) values ((month_local() - interval '1 month')::date, :'fay', (select id from shop_items where code = 'vote-d'));
select shop_vote_tick() as vt1 \gset
select pg_temp.check(:vt1 = 1 and (select active from shop_items where code = 'vote-c') and not (select active from shop_items where code = 'vote-d')
  and (select votes from shop_vote_results where month = (month_local() - interval '1 month')::date) = 2
  and (select item_id is null from shop_vote_results where month = (month_local() - interval '2 months')::date),
  'when the month ends the most-voted item goes into the shop; a month with no votes releases nothing');
select shop_vote_tick() as vt2 \gset
select pg_temp.check(:vt2 = 0 and (select count(*) from notifications where user_id = :'ada' and body like 'Vote Hat C won%') = 1,
  'it happens once, and students are told');

-- ---------------------------------------------------------------- who can call what
set role authenticated; select pg_temp.as_user(:'ada');
select pg_temp.check(pg_temp.fails('select game_leaderboard(''weekly'')', 'permission denied') and pg_temp.fails('select game_track(9701)', 'permission denied')
  and pg_temp.fails('select game_tycoon_complete(9701)', 'permission denied') and pg_temp.fails('select grant_milestone(auth.uid(), ''tycoon_complete'')', 'permission denied')
  and pg_temp.fails('select track_tick()', 'permission denied'), 'students cannot call the game''s board, track, tycoon or milestone functions');
select pg_temp.check((select count(*) from profile_milestones) = 1, 'a student sees only their own milestones');
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select shop_vote_state()', 'permission denied'), 'anon cannot see the vote');
reset role;

-- ---------------------------------------------------------------- running the update again
update economy_rules set value = 50 where key = 'a_track_cost_percent';
\i supabase/migrations/0044_phase9.sql
select pg_temp.check(econ_int('a_track_cost_percent') = 50 and (select count(*) from shop_items where code = 't-architect') = 1
  and (select count(*) from shop_votes) >= 4 and (select count(*) from profile_milestones where key = 'tycoon_complete') = 1,
  're-running 0044 keeps changed rules, votes and milestones, and adds no second reward item');
update economy_rules set value = 40 where key = 'a_track_cost_percent';
