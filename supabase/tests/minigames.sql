-- Roblox mini-games (0039): entry fees, pots, caps, repeat opponents, draws, cancels, expiry, wallet and security.
-- Runs after shop_rules.sql, with fresh students so earlier files don't change the numbers.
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
-- a player's row in a match state
create or replace function pg_temp.pl(st jsonb, rid bigint) returns jsonb language sql as $f$
  select p from jsonb_array_elements(st->'players') p where (p->>'roblox_id')::bigint = rid;
$f$;
create or replace function pg_temp.bal(u uuid) returns int language sql as $f$ select token_balance(u); $f$;

\set mia '00000000-0000-0000-0000-000000000061'
\set nik '00000000-0000-0000-0000-000000000062'
\set ola '00000000-0000-0000-0000-000000000063'
\set pip '00000000-0000-0000-0000-000000000064'
\set quin '00000000-0000-0000-0000-000000000065'
\set rex '00000000-0000-0000-0000-000000000066'
insert into auth.users values (:'mia', '{"full_name":"Mia","provider_id":"61"}'), (:'nik', '{"full_name":"Nik","provider_id":"62"}'),
  (:'ola', '{"full_name":"Ola","provider_id":"63"}'), (:'pip', '{"full_name":"Pip","provider_id":"64"}'),
  (:'quin', '{"full_name":"Quin","provider_id":"65"}'), (:'rex', '{"full_name":"Rex","provider_id":"66"}');
update profiles set status = 'approved', game_roblox_id = 6100 + right(id::text, 2)::int
  where id in (:'mia', :'nik', :'ola', :'pip', :'quin', :'rex');
update profiles set game_roblox_id = 6100 where id = '00000000-0000-0000-0000-000000000001';   -- the tutor plays too
insert into token_ledger(user_id, request_id, source, amount)
  select id, 'test:start', 'tutor_grant', case when id = :'pip' then 3 else 100 end from profiles
  where id in (:'mia', :'nik', :'ola', :'pip', :'quin', :'rex');

-- ---------------------------------------------------------------- students can't reach any of it
set role authenticated; select pg_temp.as_user(:'mia');
select pg_temp.check(pg_temp.fails($$select minigame_start('m-hack-01', '1v1', '[{"roblox_id":6161},{"roblox_id":6162}]')$$, 'permission denied'),
  'students cannot start mini-games');
select pg_temp.check(pg_temp.fails($$select minigame_finish('m-hack-01', '[6161]')$$, 'permission denied'), 'students cannot finish mini-games');
select pg_temp.check(pg_temp.fails($$select game_wallet(6161)$$, 'permission denied'), 'students cannot read the game wallet');
reset role;
select pg_temp.check(not has_function_privilege('anon', 'minigame_cancel(text)', 'execute')
  and not has_function_privilege('authenticated', 'minigame_close(text,text)', 'execute')
  and not has_function_privilege('authenticated', 'game_profile(bigint)', 'execute')
  and has_function_privilege('service_role', 'minigame_start(text,text,jsonb)', 'execute'), 'mini-game functions are server-only');

set role service_role;
select pg_temp.check(game_api_version() >= 2, 'API version 2 or later');

-- ---------------------------------------------------------------- A) 1v1: entries, pot, winner, no double pay
select minigame_start('m-1v1-a', '1v1', '[{"roblox_id":6161},{"roblox_id":6162}]') as s \gset
select pg_temp.check((:'s'::jsonb->>'pot')::int = 10 and (pg_temp.pl(:'s', 6161)->>'paid')::int = 5
  and (pg_temp.pl(:'s', 6162)->>'tokens')::int = 95, '1v1: both pay 5, pot 10');
select pg_temp.check((minigame_start('m-1v1-a', '1v1', '[{"roblox_id":6161},{"roblox_id":6162}]')->>'duplicate')::boolean
  and pg_temp.bal(:'mia') = 95, 'starting the same match again charges nothing');
select minigame_finish('m-1v1-a', '[6161]') as f \gset
select pg_temp.check((pg_temp.pl(:'f', 6161)->>'payout')::int = 10 and pg_temp.bal(:'mia') = 105 and pg_temp.bal(:'nik') = 95
  and :'f'::jsonb->>'status' = 'finished', '1v1: the winner takes the pot (10)');
select pg_temp.check((minigame_finish('m-1v1-a', '[6162]')->>'duplicate')::boolean and pg_temp.bal(:'mia') = 105 and pg_temp.bal(:'nik') = 95,
  'finishing twice pays nothing more');

-- ---------------------------------------------------------------- B) draw, C) cancel: entries come back
select minigame_start('m-draw', '1v1', '[{"roblox_id":6161},{"roblox_id":6163}]') is not null as started \gset
select minigame_finish('m-draw', '[]') as f \gset
select pg_temp.check((:'f'::jsonb->>'draw')::boolean and pg_temp.bal(:'mia') = 105 and pg_temp.bal(:'ola') = 100
  and (pg_temp.pl(:'f', 6163)->>'refund')::int = 5, 'a draw refunds every entry');
select minigame_start('m-cancel', '1v1', '[{"roblox_id":6162},{"roblox_id":6163}]') is not null as started \gset
select pg_temp.check(pg_temp.bal(:'nik') = 90, 'entry taken');
select minigame_cancel('m-cancel')->>'status' as cancel_status \gset
select pg_temp.check(:'cancel_status' = 'cancelled' and pg_temp.bal(:'nik') = 95 and pg_temp.bal(:'ola') = 100,
  'a cancelled game refunds every entry');
select pg_temp.check((minigame_cancel('m-cancel')->>'duplicate')::boolean and (minigame_finish('m-cancel', '[6162]')->>'duplicate')::boolean
  and pg_temp.bal(:'nik') = 95, 'a cancelled game cannot be cancelled again or paid');

-- ---------------------------------------------------------------- D) who plays for nothing, and why
select minigame_start('m-nopay', '1v1', '[{"roblox_id":6164},{"roblox_id":6199}]') as s \gset
select pg_temp.check(pg_temp.pl(:'s', 6164)->>'reason' = 'no_tokens' and pg_temp.pl(:'s', 6199)->>'reason' = 'not_linked'
  and not (pg_temp.pl(:'s', 6199)->>'linked')::boolean and (:'s'::jsonb->>'pot')::int = 0, 'too few tokens or not linked: plays for nothing');
select pg_temp.check((pg_temp.pl(minigame_finish('m-nopay', '[6164]'), 6164)->>'payout')::int = 0 and pg_temp.bal(:'pip') = 3,
  'winning an unpaid game pays nothing');
select minigame_start('m-tutor', '1v1', '[{"roblox_id":6100},{"roblox_id":6165}]') as s \gset
select pg_temp.check(pg_temp.pl(:'s', 6100)->>'reason' = 'not_student' and (:'s'::jsonb->>'pot')::int = 5, 'the tutor plays for nothing');
select pg_temp.pl(minigame_finish('m-tutor', '[6165]'), 6165)->>'payout' as tutor_game_payout \gset
select pg_temp.check(:tutor_game_payout = 5 and pg_temp.bal(:'quin') = 100, 'the only payer who wins gets the pot (their own entry back)');

-- ---------------------------------------------------------------- F) 3 games a day against the same opponent pay, the 4th doesn't
select minigame_start('m-r2', '1v1', '[{"roblox_id":6161},{"roblox_id":6162}]') is not null as s2 \gset
select minigame_finish('m-r2', '[6162]') is not null as f2 \gset
select minigame_start('m-r3', '1v1', '[{"roblox_id":6162},{"roblox_id":6161}]') is not null as s3 \gset
select minigame_finish('m-r3', '[6162]') is not null as f3 \gset
select pg_temp.check(pg_temp.bal(:'mia') = 95 and pg_temp.bal(:'nik') = 105, 'games 2 and 3 against the same opponent still pay');
select minigame_start('m-r4', '1v1', '[{"roblox_id":6161},{"roblox_id":6162}]') as s \gset
select pg_temp.check(pg_temp.pl(:'s', 6161)->>'reason' = 'repeat_opponent' and pg_temp.pl(:'s', 6162)->>'reason' = 'repeat_opponent'
  and (:'s'::jsonb->>'pot')::int = 0 and pg_temp.bal(:'mia') = 95, 'the 4th game against the same opponent: no entry, no tokens');
select minigame_finish('m-r4', '[6161]') is not null as f4 \gset
select pg_temp.check(pg_temp.bal(:'mia') = 95, 'and its win pays nothing');

-- ---------------------------------------------------------------- G) team 2v2: the winners share the pot; H) 1v2: the solo winner takes 15
select minigame_start('m-team', 'team', '[{"roblox_id":6161,"team":1},{"roblox_id":6162,"team":1},{"roblox_id":6165,"team":2},{"roblox_id":6166,"team":2}]') as s \gset
select pg_temp.check((:'s'::jsonb->>'pot')::int = 20 and pg_temp.pl(:'s', 6161)->>'reason' is null,
  'team game: a fresh opponent on the other side means Mia can still win (pot 20)');
select minigame_finish('m-team', '[6165, 6166]') as f \gset
select pg_temp.check((pg_temp.pl(:'f', 6165)->>'payout')::int = 10 and (pg_temp.pl(:'f', 6166)->>'payout')::int = 10
  and pg_temp.bal(:'quin') = 105 and pg_temp.bal(:'rex') = 105 and pg_temp.bal(:'mia') = 90, '2v2: each winner gets half the pot');
select minigame_start('m-1v2', 'team', '[{"roblox_id":6163,"team":1},{"roblox_id":6165,"team":2},{"roblox_id":6166,"team":2}]') is not null as s \gset
select minigame_finish('m-1v2', '[6163]') as f \gset
select pg_temp.check((pg_temp.pl(:'f', 6163)->>'payout')::int = 15 and pg_temp.bal(:'ola') = 110, '1v2: the solo winner takes the pot of 15');

-- ---------------------------------------------------------------- I) free-for-all: at most 20 a game
select minigame_start('m-ffa', 'ffa', '[{"roblox_id":6161},{"roblox_id":6162},{"roblox_id":6163},{"roblox_id":6164},{"roblox_id":6165},{"roblox_id":6166}]') as s \gset
select pg_temp.check((:'s'::jsonb->>'pot')::int = 25 and pg_temp.pl(:'s', 6164)->>'reason' = 'no_tokens'
  and (select count(distinct p->>'team') from jsonb_array_elements(:'s'::jsonb->'players') p) = 6, 'free-for-all: everyone is their own side, pot 25');
select minigame_finish('m-ffa', '[6166]') as f \gset
select pg_temp.check((pg_temp.pl(:'f', 6166)->>'payout')::int = 20 and pg_temp.bal(:'rex') = 115, 'free-for-all win is capped at 20');

-- ---------------------------------------------------------------- J) 30 a day
select pg_temp.check(minigame_won_today(:'rex') = 30, 'Rex has won 30 today');
select minigame_start('m-cap', '1v1', '[{"roblox_id":6166},{"roblox_id":6163}]') as s \gset
select pg_temp.check(pg_temp.pl(:'s', 6166)->>'reason' = 'daily_cap' and (pg_temp.pl(:'s', 6163)->>'paid')::int = 5,
  'after 30 won today: no entry and nothing more to win');
select minigame_finish('m-cap', '[6166]') is not null as f \gset
select pg_temp.check(pg_temp.bal(:'rex') = 115 and minigame_won_today(:'rex') = 30, 'Rex wins but gets nothing past the daily cap');

-- ---------------------------------------------------------------- K) prizes are cut to what's left of today's 30
reset role;
insert into token_ledger(user_id, request_id, source, amount) values (:'quin', 'test:won-9', 'minigame_win', 9);   -- Quin: 15 + 9 = 24 won
set role service_role;
select minigame_start('m-room', '1v1', '[{"roblox_id":6165},{"roblox_id":6161}]') is not null as s \gset
reset role;
insert into token_ledger(user_id, request_id, source, amount) values (:'quin', 'test:won-4', 'minigame_win', 4);   -- another game paid meanwhile: 28
set role service_role;
select pg_temp.check((pg_temp.pl(minigame_finish('m-room', '[6165]'), 6165)->>'payout')::int = 5,
  'with only 2 left of the daily 30, a winner still gets their entry back (5), not the pot (10)');

-- ---------------------------------------------------------------- L) a game that never finished is refunded
select minigame_start('m-old', '1v1', '[{"roblox_id":6161},{"roblox_id":6163}]') is not null as s \gset
select pg_temp.bal(:'mia') as mia_before_expiry \gset
reset role; update minigame_matches set created_at = now() - interval '3 hours' where match_id = 'm-old'; set role service_role;
select minigame_start('m-next', '1v1', '[{"roblox_id":6162},{"roblox_id":6166}]') is not null as s \gset
reset role;
select pg_temp.check((select status from minigame_matches where match_id = 'm-old') = 'cancelled'
  and pg_temp.bal(:'mia') = :mia_before_expiry + 5, 'an unfinished game is refunded after 2 hours');
set role service_role;
select minigame_cancel('m-next') is not null as c \gset

-- ---------------------------------------------------------------- bad calls
select pg_temp.check(pg_temp.fails($$select minigame_start('m-bad-1', 'duel', '[{"roblox_id":6161},{"roblox_id":6162}]')$$, 'mode must be'), 'unknown mode refused');
select pg_temp.check(pg_temp.fails($$select minigame_start('m-bad-2', '1v1', '[{"roblox_id":6161}]')$$, '2 to 16 players'), 'one player refused');
select pg_temp.check(pg_temp.fails($$select minigame_start('m-bad-3', '1v1', '[{"roblox_id":6161},{"roblox_id":6162},{"roblox_id":6163}]')$$, 'two sides'), '1v1 with 3 players refused');
select pg_temp.check(pg_temp.fails($$select minigame_start('m-bad-4', 'team', '[{"roblox_id":6161},{"roblox_id":6162}]')$$, 'two sides'), 'team game without teams refused');
select pg_temp.check(not exists (select 1 from minigame_matches where match_id like 'm-bad-%'), 'a refused start leaves nothing behind');
select pg_temp.check(minigame_finish('m-nope', '[1]')->>'error' = 'unknown_match' and minigame_cancel('m-nope')->>'error' = 'unknown_match', 'unknown match');
select minigame_start('m-who', '1v1', '[{"roblox_id":6161},{"roblox_id":6165}]') is not null as s \gset
select pg_temp.check(minigame_finish('m-who', '[6199]')->>'error' = 'winner_not_in_match', 'a winner must be in the match');
select minigame_cancel('m-who') is not null as c \gset

-- ---------------------------------------------------------------- wallet, profile and the ledger
select game_wallet(6161) as w \gset
select pg_temp.check((:'w'::jsonb->>'tokens')::int = pg_temp.bal(:'mia') and (:'w'::jsonb->'minigames'->>'won_today')::int = 10
  and (:'w'::jsonb->'minigames'->>'entry')::int = 5 and (:'w'::jsonb->'minigames'->'max_per_game'->>'ffa')::int = 20
  and (:'w'::jsonb->'week'->>'cap')::int = 175, 'game wallet: tokens, mini-game allowance, weekly coin cap');
select pg_temp.check(not (game_wallet(6199)->>'linked')::boolean, 'wallet for an unlinked player');
select game_profile(6161) as p \gset
select pg_temp.check((:'p'::jsonb->>'tokens')::int = pg_temp.bal(:'mia') and (:'p'::jsonb->>'weeks_enrolled')::int = 0
  and :'p'::jsonb ? 'scholar' and :'p'::jsonb->>'name' = 'Mia', 'game profile has tokens, weeks enrolled and Scholar');
reset role;
select pg_temp.check(not exists (select 1 from token_ledger where source = 'minigame_win' and multiplier <> 1)
  and not exists (select 1 from token_ledger where source = 'minigame_entry' and amount >= 0), 'mini-game prizes are never boosted');
select pg_temp.check(pg_temp.fails($$insert into token_ledger(user_id, request_id, source, amount) values ('$$ || :'mia' || $$', 'x', 'minigame_win', -5)$$, 'token_ledger_source_check'),
  'a mini-game prize cannot be negative');

-- ---------------------------------------------------------------- students see only their own games
set role authenticated; select pg_temp.as_user(:'mia');
select pg_temp.check((select count(*) from minigame_players where user_id <> auth.uid()) = 0
  and (select count(*) from minigame_players) > 0, 'students see only their own mini-game rows');
select pg_temp.check(not exists (select 1 from minigame_matches where match_id = 'm-nopay')
  and exists (select 1 from minigame_matches where match_id = 'm-ffa'), 'and only the games they played');
select pg_temp.check(pg_temp.fails($$insert into minigame_matches(match_id, mode, entry) values ('m-fake', '1v1', 0)$$, 'permission denied'),
  'students cannot write mini-game rows');
reset role;
