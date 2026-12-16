-- 0046: the Doomsday Heroes pack (suit slot, 20 hero items) and the update tour (progress, starter tokens, game link).
-- Runs after game_v6.sql, with fresh students.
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
-- applied twice, as Fun might
\i supabase/migrations/0046_heroes_tour.sql
\i supabase/migrations/0046_heroes_tour.sql
-- the Warden is limited time from 0047 on (tested in limited_warden.sql): keep it on sale here, whatever today's date
update site_settings set limited_ends_at = null where id = 1;

\set tutor '00000000-0000-0000-0000-000000000001'
\set mo '00000000-0000-0000-0000-0000000000c1'
\set ned '00000000-0000-0000-0000-0000000000c2'
\set oli '00000000-0000-0000-0000-0000000000c3'
insert into auth.users values (:'mo', '{"full_name":"Mo","provider_id":"c1"}'), (:'ned', '{"full_name":"Ned","provider_id":"c2"}'),
  (:'oli', '{"full_name":"Oli","provider_id":"c3"}');
update profiles set status = 'approved', tier = 'O', coins = 2000, game_roblox_id = 9901 where id = :'mo';
update profiles set status = 'approved', tier = 'AS', coins = 100 where id = :'ned';
update profiles set status = 'approved', tier = 'A', coins = 0, game_roblox_id = 9903 where id = :'oli';

-- ---------------------------------------------------------------- the pack
select pg_temp.check((select count(*) from shop_items where data->>'pack' = 'doomsday') = 20
  and (select count(distinct data->>'hero') from shop_items where data->>'pack' = 'doomsday') = 8
  and (select count(*) from shop_items where data->>'pack' = 'doomsday' and kind = 'suit') = 8
  and (select count(*) from shop_items where data->>'pack' = 'doomsday' and kind = 'face_acc') = 8
  and (select count(*) from shop_items where data->>'pack' = 'doomsday' and kind = 'back') = 4
  and (select bool_and(active and not tutor_only and not reward_only and min_level = 1) from shop_items where data->>'pack' = 'doomsday'),
  'pack: 8 heroes, a mask and a suit each, a back item for the top four; all on sale from level 1 (and running the update twice adds nothing)');
select pg_temp.check((select max(price) from shop_items where data->>'pack' = 'doomsday') = 500
  and (select bool_and(price = 500) from shop_items where data->>'hero' = 'warden')
  and (select bool_and(price between 450 and 490 and rarity = 'epic') from shop_items where data->>'hero' in ('anvilstar', 'riftwalker', 'tidebreaker'))
  and (select bool_and(price between 150 and 300) from shop_items where data->>'hero' in ('voltfox', 'bytefire', 'gearjack', 'paperstorm')),
  'prices: the Doomsday hero 500 (the most), legendary heroes 450-490, the rest 150-300');
select pg_temp.check((select count(distinct price) from shop_items where data->>'pack' = 'doomsday' group by data->>'hero' order by 1 desc limit 1) = 1,
  'prices: every piece of one hero costs the same');

-- ---------------------------------------------------------------- buying and wearing a suit
set role authenticated; select pg_temp.as_user(:'mo');
select buy_item(id) from shop_items where code = 'warden_armour' and kind = 'suit';
select equip_item('suit', 'warden_armour');
reset role;
select pg_temp.check((select blocky->>'suit' from profiles where id = :'mo') = 'warden_armour'
  and (select coins from profiles where id = :'mo') = 1500
  and exists (select 1 from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'mo' and s.code = 'warden_armour'),
  'suit: bought for 500 coins and worn (profiles.blocky.suit)');
set role authenticated; select pg_temp.as_user(:'mo');
select pg_temp.check(pg_temp.fails('select equip_item(''suit'', ''anvilstar_suit'')', 'do not own'), 'suit: can''t wear one you don''t own');
select pg_temp.check(pg_temp.fails('select equip_item(''cape'', ''warden_cloak'')', 'bad kind'), 'equip: still refuses unknown slots');
select equip_item('suit', null);
reset role;
select pg_temp.check((select blocky->>'suit' from profiles where id = :'mo') = 'none', 'suit: taken off');
set role authenticated; select pg_temp.as_user(:'ned');
select pg_temp.check(pg_temp.fails($q$select buy_item(id) from shop_items where code = 'warden_helm'$q$, 'not enough coins'), 'pack: still needs the coins');
reset role;

-- ---------------------------------------------------------------- tour progress
set role authenticated; select pg_temp.as_user(:'ned');
select pg_temp.check(tour_save('game-heroes-2026-12', 2) ->> 'step' = '2', 'tour: saves the step');
select pg_temp.check(tour_save('game-heroes-2026-12', 4) ->> 'step' = '4', 'tour: moves on');
select pg_temp.check(pg_temp.fails('select tour_save(''Bad Tour!'', 1)', 'bad tour'), 'tour: checks the tour name');
select pg_temp.check(pg_temp.fails('select tour_save(''game-heroes-2026-12'', 0)', 'bad step'), 'tour: checks the step');
select pg_temp.check(pg_temp.fails('insert into update_tours(user_id, tour, step) values (auth.uid(), ''other-tour'', 1)', 'denied'),
  'tour: students can''t write the table directly');
select pg_temp.check((select count(*) from update_tours) = 1, 'tour: a student sees only their own progress');
select tour_save('game-heroes-2026-12', 4, false, true) as skip \gset
select pg_temp.check((:'skip'::jsonb ->> 'skipped')::boolean and (:'skip'::jsonb ->> 'done')::boolean, 'tour: skipping ends it');
select pg_temp.check(tour_save('game-heroes-2026-12', 2) ->> 'step' = '4' and (tour_save('game-heroes-2026-12', 5, true) ->> 'skipped')::boolean,
  'tour: once over, it never changes again');
reset role;
select pg_temp.check((select done_at is not null and skipped and step = 4 from update_tours where user_id = :'ned'), 'tour: skipped at step 4');
set role authenticated; select pg_temp.as_user(:'mo');
-- as the site does it: Finish on step 6 opens the Doomsday Heroes screen (step 7); closing that screen ends the tour
select pg_temp.check(tour_save('game-heroes-2026-12', 7) ->> 'done' = 'false', 'tour: the Doomsday Heroes screen saves as step 7');
select tour_save('game-heroes-2026-12', 7, true);
reset role;
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((select count(*) from update_tours where tour = 'game-heroes-2026-12') = 2, 'tour: the tutor sees everyone''s progress');
reset role;
select pg_temp.check((select done_at is not null and not skipped and step = 7 from update_tours where user_id = :'mo'), 'tour: finished');

-- ---------------------------------------------------------------- starter tokens
set role authenticated; select pg_temp.as_user(:'ned');
select pg_temp.check(pg_temp.fails('select claim_starter_tokens()', 'link your Roblox account first'), 'starter: only once the game is linked');
select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails('select claim_starter_tokens()', 'for students'), 'starter: students only');
select pg_temp.as_user(:'oli');
select claim_starter_tokens() as c1 \gset
select claim_starter_tokens() as c2 \gset
reset role;
select pg_temp.check((:'c1'::jsonb ->> 'tokens')::int = 14 and not (:'c1'::jsonb ->> 'already')::boolean and (:'c1'::jsonb ->> 'balance')::int = 14,
  'starter: 14 tokens');
select pg_temp.check((:'c2'::jsonb ->> 'tokens')::int = 0 and (:'c2'::jsonb ->> 'already')::boolean and (:'c2'::jsonb ->> 'balance')::int = 14
  and (select count(*) from token_ledger where user_id = :'oli' and source = 'starter') = 1,
  'starter: paid once, a second claim pays nothing');
set role authenticated; select pg_temp.as_user(:'oli');
select pg_temp.check((my_tokens() ->> 'today')::int = 0 and (my_tokens() ->> 'balance')::int = 14,
  'starter: not counted in today''s quiz/streak/battle limit');
select convert_tokens(4, 'tour-oli-0001') as cv \gset
reset role;
select pg_temp.check((:'cv'::jsonb ->> 'coins')::int = 10 and (select coins from profiles where id = :'oli') = 10 and token_balance(:'oli') = 10,
  'tour step 6: 4 tokens convert into 10 coins');
update economy_rules set value = 0 where key = 'starter_tokens';
update profiles set game_roblox_id = 9902 where id = :'ned';
set role authenticated; select pg_temp.as_user(:'ned');
select pg_temp.check(pg_temp.fails('select claim_starter_tokens()', 'switched off'), 'starter: 0 in the economy rules switches it off');
reset role;
update economy_rules set value = 14 where key = 'starter_tokens';
select pg_temp.check(pg_temp.fails($q$insert into token_ledger(user_id, request_id, source, amount) values ('$q$ || :'ned' || $q$', 'x-neg', 'starter', -3)$q$, 'token_ledger_source_check'),
  'starter: always a positive amount');

-- ---------------------------------------------------------------- the game link (Tutor HQ)
set role authenticated; select pg_temp.as_user(:'mo');
select pg_temp.check(pg_temp.fails('select tutor_set_game_url(''https://www.roblox.com/games/1/x'')', 'tutor only'), 'game link: tutor only');
select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails('select tutor_set_game_url(''http://www.roblox.com/games/1/x'')', 'paste the game'), 'game link: https only');
select pg_temp.check(pg_temp.fails('select tutor_set_game_url(''https://roblox.com.evil.example/games/1'')', 'paste the game'), 'game link: roblox.com only');
select pg_temp.check(tutor_set_game_url('  https://www.roblox.com/games/123456/FunnyBloxy-Academy  ') = 'https://www.roblox.com/games/123456/FunnyBloxy-Academy',
  'game link: saved (trimmed)');
reset role;
select pg_temp.check((select roblox_game_url from site_settings where id = 1) = 'https://www.roblox.com/games/123456/FunnyBloxy-Academy', 'game link: in site_settings');
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(tutor_set_game_url('https://ro.blox.com/Ebh5?af_dp=roblox') = 'https://ro.blox.com/Ebh5?af_dp=roblox', 'game link: Roblox share links work too');
select pg_temp.check(tutor_set_game_url('') is null, 'game link: empty clears it');
select pg_temp.as_user(:'mo');
select pg_temp.check((select roblox_game_url from site_settings) is null, 'game link: students can read it');
reset role;
