-- Game API v3 (0041 + 0042): tycoon/pet boost with the 2.75x ceiling, the game converting tokens and spending coins.
-- Runs after bounty_rules.sql, with fresh students.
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

-- tokens.sql and minigames.sql re-ran 0037 and 0039 to test re-runs, which put back the older award_xp and game_wallet.
-- Apply 0041 and 0042 again, the way Fun runs them: after every earlier update.
\i supabase/migrations/0041_game_boosts.sql
\i supabase/migrations/0042_game_spend_convert.sql

\set yas '00000000-0000-0000-0000-000000000091'
\set zed '00000000-0000-0000-0000-000000000092'
insert into auth.users values (:'yas', '{"full_name":"Yas","provider_id":"91"}'), (:'zed', '{"full_name":"Zed","provider_id":"92"}');
update profiles set status = 'approved', coins = 600, game_roblox_id = 9100 + right(id::text, 2)::int where id in (:'yas', :'zed');
insert into token_ledger(user_id, request_id, source, amount)
  select id, 'test:start', 'tutor_grant', 100 from profiles where id in (:'yas', :'zed');
select econ_int('convert_step_tokens') as step, econ('convert_coins_per_token') as rate \gset

select pg_temp.check(game_api_version() = 3, 'API version 3');
select pg_temp.check(econ('game_boost_xp_max') = 2.75 and econ('game_boost_coin_max') = 1.5 and econ_int('game_spend_max_coins') = 5000,
  'rules: boost at most 2.75x XP and 1.5x coins, the game spends at most 5000 coins at a time');

-- ---------------------------------------------------------------- the boost: stages + best pet, at most 2.75x
set role service_role;
select pg_temp.check((game_set_boost(9192, 7, '') ->> 'xp_mult')::numeric = 2.50 and (game_set_boost(9192, 7, '') ->> 'coin_mult')::numeric = 1.375,
  'complete tycoon, no pet: 2.5x XP, 1.375x coins');
select pg_temp.check((game_set_boost(9192, 5, 'owl') ->> 'xp_mult')::numeric = 2.10, 'stage 5 + owl: 2.1x');
select pg_temp.check((game_set_boost(9191, 7, 'dragon') ->> 'xp_mult')::numeric = 2.75 and (game_set_boost(9191, 7, 'dragon') ->> 'coin_mult')::numeric = 1.4375,
  'complete tycoon + dragon: 2.75x XP (not 3.0x), 1.4375x coins');
select pg_temp.check(game_set_boost(9199, 3, 'owl') = '{"linked": false}', 'boost for a Roblox account nobody linked: linked false');
select pg_temp.check(pg_temp.fails('select game_set_boost(9191, 8, '''')', 'bad stages') and pg_temp.fails('select game_set_boost(9191, 1, ''unicorn'')', 'unknown pet'),
  'boost: stages 0-7 and known pets only');
reset role;
update economy_rules set value = 3.5 where key = 'game_boost_coin_max';
select pg_temp.check((game_boost(:'yas')).coin_mult = 1.4375, 'coins follow the XP boost (a quarter of it), so they stay under 1.5x');
update economy_rules set value = 1.5 where key = 'game_boost_coin_max';

-- ---------------------------------------------------------------- award_xp: boost on study rewards, then the caps
select xp as yas_xp0, coins as yas_c0 from profiles where id = :'yas' \gset
select award_xp(:'yas', 100, 'quiz', 'test:boost-1', null, 40) as r1 \gset
select pg_temp.check((:'r1'::jsonb ->> 'xp')::int = 275 and (:'r1'::jsonb ->> 'coins')::int = 58,
  'a quiz at 2.75x: 100 XP -> 275, 40 coins -> 58 (x1.4375)');
insert into xp_events(user_id, amount, coins, reason, ref) values (:'yas', 0, 92, 'quiz', 'test:fill-to-150');
select award_xp(:'yas', 100, 'quiz', 'test:boost-2', null, 40) as r2 \gset
select pg_temp.check((:'r2'::jsonb ->> 'coins')::int = 25, 'the weekly coin cap comes after the boost: 58 boosted coins, 25 left this week');
select award_xp(:'yas', 10, 'achievement', 'test:no-boost') as r3 \gset
select pg_temp.check((:'r3'::jsonb ->> 'xp')::int = 10, 'not a study reward (achievement): no boost');
select pg_temp.check(not game_boost_reason('convert') and not game_boost_reason('game') and not game_boost_reason('bounty'),
  'conversions, game XP and bounties are never boosted');
select pg_temp.check(pg_get_functiondef('token_earn(uuid,text,int,text,text)'::regprocedure) not like '%game_boost%'
  and pg_get_functiondef('minigame_finish(text,jsonb)'::regprocedure) not like '%game_boost%',
  'tokens and mini-game prizes never see the boost');

-- ---------------------------------------------------------------- convert: the shop page's rules, never boosted
set role service_role;
select game_convert(9192, :step, 'conv-zed-0001') as c1 \gset
select pg_temp.check((:'c1'::jsonb -> 'converted' ->> 'coins')::int = floor(:step * :rate) and (:'c1'::jsonb ->> 'duplicate')::boolean = false
  and (:'c1'::jsonb ->> 'tokens')::int = 100 - :step and (:'c1'::jsonb ->> 'coins')::int = 600 + floor(:step * :rate)
  and (:'c1'::jsonb ->> 'ok')::boolean,
  'convert: Zed (boosted 2.1x) gets the plain rate, and the answer carries both balances');
select game_convert(9192, :step, 'conv-zed-0001') as c2 \gset
select pg_temp.check((:'c2'::jsonb ->> 'duplicate')::boolean and (:'c2'::jsonb ->> 'coins')::int = 600 + floor(:step * :rate),
  'convert: the same request id converts once');
select pg_temp.check((:'c1'::jsonb -> 'convert' ->> 'step')::int = :step and (:'c1'::jsonb -> 'convert') ? 'max'
  and (:'c1'::jsonb -> 'week' ->> 'cap')::int = 175, 'convert: answer says what can be converted next and the weekly cap');
select pg_temp.check(pg_temp.fails(format('select game_convert(9191, %s, ''conv-yas-0001'')', :step), 'weekly coin limit'),
  'convert: Yas''s weekly coin cap is full, so no conversion');
select pg_temp.check(pg_temp.fails(format('select game_convert(9192, %s, ''conv-zed-0002'')', :step + 1), 'steps of'), 'convert: steps only');
select pg_temp.check(pg_temp.fails(format('select game_convert(9192, %s, ''conv-zed-0003'')', 1000 * :step), 'not enough tokens'), 'convert: not more than you have');
select pg_temp.check(pg_temp.fails('select game_convert(9192, 10, ''x'')', 'bad request id'), 'convert: request id needed');
select pg_temp.check(game_convert(9199, 10, 'conv-nobody-1') = '{"linked": false}', 'convert for an unlinked account: linked false');
reset role;
select pg_temp.check((select coins from xp_events where user_id = :'zed' and reason = 'convert' and ref = 'conv-zed-0001') = floor(:step * :rate)
  and (select multiplier from xp_events where user_id = :'zed' and reason = 'convert' and ref = 'conv-zed-0001') = 1,
  'convert writes one plain xp_events row (multiplier 1)');

-- ---------------------------------------------------------------- spend: coins on tycoon upgrades and pets
select coins as zed_c0 from profiles where id = :'zed' \gset
set role service_role;
select game_spend(9192, 250, 'pet:owl', 'pet-9192-owl') as s1 \gset
select pg_temp.check((:'s1'::jsonb ->> 'coins')::int = :zed_c0 - 250 and (:'s1'::jsonb -> 'spent' ->> 'coins')::int = 250
  and :'s1'::jsonb -> 'spent' ->> 'item' = 'pet:owl' and not (:'s1'::jsonb ->> 'duplicate')::boolean and (:'s1'::jsonb ->> 'ok')::boolean,
  'spend: 250 coins on the owl');
select game_spend(9192, 250, 'pet:owl', 'pet-9192-owl') as s2 \gset
select pg_temp.check((:'s2'::jsonb ->> 'duplicate')::boolean and (:'s2'::jsonb ->> 'coins')::int = :zed_c0 - 250,
  'spend: the same request id charges once');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 4000, ''tycoon:dome'', ''ty-9192-dome'')', 'not enough coins (you have'),
  'spend: not more coins than you have');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 5001, ''tycoon:dome'', ''ty-9192-dome'')', 'at most 5000 coins'), 'spend: at most 5000 at a time');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 0, ''tycoon:dome'', ''ty-9192-dome'')', 'at least 1 coin'), 'spend: at least 1 coin');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 5, ''pet owl'', ''ty-9192-x'')', 'bad item'), 'spend: item names are simple ids');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 5, ''pet:owl'', ''a b'')', 'bad request id'), 'spend: request id needed');
select pg_temp.check(game_spend(9199, 5, 'pet:owl', 'pet-9199-owl') = '{"linked": false}', 'spend for an unlinked account: linked false');
select game_spend(9191, 40, 'tycoon:front_path', 'ty-9191-front_path') as s3 \gset
reset role;
select pg_temp.check((select count(*) from game_spends where user_id = :'zed') = 1 and (select coins from profiles where id = :'zed') = :zed_c0 - 250,
  'spend: one row, refused spends change nothing');
select pg_temp.check(not exists (select 1 from xp_events where user_id = :'zed' and coins < 0), 'spending leaves xp_events (and the weekly cap) alone');
select pg_temp.check((game_wallet(9192) -> 'convert' ->> 'step')::int = :step and (game_wallet(9192) -> 'convert') ? 'max',
  'wallet says how many tokens can be converted');

-- ---------------------------------------------------------------- students can't call any of it; they see their own spends
set role authenticated; select pg_temp.as_user(:'zed');
select pg_temp.check(pg_temp.fails('select game_spend(9192, 1, ''pet:owl'', ''hack-0001'')', 'permission denied')
  and pg_temp.fails('select game_convert(9192, 10, ''hack-0002x'')', 'permission denied')
  and pg_temp.fails('select game_set_boost(9192, 7, ''dragon'')', 'permission denied')
  and pg_temp.fails('select convert_tokens_for(auth.uid(), 10, ''hack-0003x'')', 'permission denied')
  and pg_temp.fails('select game_balance(auth.uid())', 'permission denied'),
  'students cannot call the game''s spend, convert, boost or helpers');
select pg_temp.check(pg_temp.fails('insert into game_spends(user_id, request_id, item, coins) values (auth.uid(), ''x-1234'', ''pet:owl'', 1)', 'permission denied'),
  'students cannot write game_spends');
select pg_temp.check((select count(*) from game_spends) = 1, 'a student sees only their own spends');
select pg_temp.check((select stages from game_boosts) = 5, 'a student sees only their own boost');
select convert_tokens(:step, 'web-conv-zed-0001') as w1 \gset
select pg_temp.check((:'w1'::jsonb ->> 'coins')::int = floor(:step * :rate) and not (:'w1'::jsonb ->> 'duplicate')::boolean,
  'the shop page''s convert_tokens still works the same');
reset role; select pg_temp.as_user('00000000-0000-0000-0000-000000000001'); set role authenticated;
select pg_temp.check((select count(*) from game_spends) >= 2, 'the tutor sees every spend');
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select 1 from game_spends', 'permission denied'), 'anon cannot read spends');
reset role;

-- ---------------------------------------------------------------- running both updates again keeps the 2.75x ceiling and changed rules
update economy_rules set value = 2.5 where key = 'game_boost_xp_max';
\i supabase/migrations/0041_game_boosts.sql
\i supabase/migrations/0042_game_spend_convert.sql
select pg_temp.check(econ('game_boost_xp_max') = 2.5 and (game_boost(:'yas')).xp_mult = 2.5, 're-running 0041 then 0042 keeps a changed ceiling');
update economy_rules set value = 2.75 where key = 'game_boost_xp_max';
select pg_temp.check((game_boost(:'yas')).xp_mult = 2.75 and (select count(*) from game_spends where user_id = :'zed') = 1,
  'back to 2.75x, spends kept');
