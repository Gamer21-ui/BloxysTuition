-- Website shop fixes (0038): price tiers, Streak Freeze 69, Homework Extension 250 once every 30 days, no on-time bonus.
-- Runs after tokens.sql.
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
\set tutor '00000000-0000-0000-0000-000000000001'
\set pat '00000000-0000-0000-0000-000000000031'

-- ============================================================ prices
select pg_temp.check((select price from shop_items where kind = 'streak_freeze' and code = 'streak-freeze') = 69, 'Streak Freeze costs 69');
select pg_temp.check((select price from shop_items where kind = 'powerup' and code = 'extension') = 250, 'Homework Extension costs 250');
select pg_temp.check(not exists (
  select 1 from shop_items where active and not tutor_only and not reward_only and kind not in ('streak_freeze', 'powerup')
    and not ((rarity = 'common' and price between 120 and 250) or (rarity = 'rare' and price between 250 and 450)
      or (rarity = 'epic' and price between 450 and 800) or (rarity = 'legendary' and price between 1000 and 1300 and min_level >= 10))),
  'every cosmetic for sale is inside its price tier (legendary: level 10+)');
select pg_temp.check(pg_temp.fails('update shop_items set price = 999 where kind = ''hat'' and code = ''beanie''', 'shop_items_price_tier')
  and pg_temp.fails('update shop_items set min_level = 3 where rarity = ''legendary'' and not tutor_only and not reward_only', 'shop_items_price_tier'),
  'prices and legendary level locks cannot leave their tier');
update shop_items set price = 200 where kind = 'hat' and code = 'beanie';
select pg_temp.check((select price from shop_items where kind = 'hat' and code = 'beanie') = 200, 'a price inside the tier can still be changed');
-- an old out-of-tier price is moved to the nearest end of its tier when the update runs (and running it again is safe)
alter table shop_items drop constraint shop_items_price_tier;
update shop_items set price = 60 where kind = 'hat' and code = 'beanie';
update shop_items set min_level = 2 where kind = 'hat' and code = 'astronaut';
\i supabase/migrations/0038_shop_rules.sql
select pg_temp.check((select price from shop_items where kind = 'hat' and code = 'beanie') = 120
  and (select min_level from shop_items where kind = 'hat' and code = 'astronaut') = 10, 'out-of-tier prices are moved into their tier');
update shop_items set price = 150 where kind = 'hat' and code = 'beanie';

-- ============================================================ Homework Extension: once every 30 days, no on-time bonus
insert into auth.users values (:'pat', '{"full_name":"Pat"}');
update profiles set status = 'approved', coins = 1000, xp = 300 where id = :'pat';  -- level 3 unlocks the extension
select id as course from courses where slug = 'o-computer-science' \gset
select to_char(today_local() + 30, 'FMDD Mon') as next30, to_char(today_local() + 1, 'FMDD Mon') as next1 \gset
insert into assignments(id, course_id, title, due_at, max_score) values
  ('00000000-0000-0000-0000-0000000a0101', :'course', 'Ext overdue', now() - interval '2 hours', 20),
  ('00000000-0000-0000-0000-0000000a0102', :'course', 'Ext on time', now() + interval '1 day', 20),
  ('00000000-0000-0000-0000-0000000a0103', :'course', 'Ext second', now() + interval '1 day', 20);
set role authenticated; select pg_temp.as_user(:'pat');
select buy_item((select id from shop_items where kind = 'powerup' and code = 'extension'));
select buy_item((select id from shop_items where kind = 'powerup' and code = 'extension'));
select use_extension('00000000-0000-0000-0000-0000000a0101');
select pg_temp.check(pg_temp.fails('select use_extension(''00000000-0000-0000-0000-0000000a0103'')',
    'one Homework Extension every 30 days: you can use your next one on ' || :'next30'),
  'Homework Extension: once every 30 days, and the error gives the next date');
reset role;
select pg_temp.check((select coins from profiles where id = :'pat') = 500
  and (select qty from user_powerups where user_id = :'pat' and code = 'extension') = 1
  and (select extended_at is not null from assignment_overrides where user_id = :'pat' and assignment_id = '00000000-0000-0000-0000-0000000a0101'),
  'Homework Extension: 250 each, the refused use keeps the second one');
-- hand in the extended one late (inside the extension) and one normally on time
insert into submissions(id, assignment_id, user_id) values
  ('00000000-0000-0000-0000-000000005101', '00000000-0000-0000-0000-0000000a0101', :'pat'),
  ('00000000-0000-0000-0000-000000005102', '00000000-0000-0000-0000-0000000a0102', :'pat');
create temp table on_time_before as
  select coalesce(sum(cp.progress), 0) as n from challenge_progress cp join challenges c on c.id = cp.challenge_id
  where cp.user_id = :'pat' and c.type = 'homework_on_time';
select pg_temp.as_user(:'tutor');
select grade_submission('00000000-0000-0000-0000-000000005101', 20, 'Extended');
select set_config('request.jwt.claim.sub', '', false);
select pg_temp.check((select coalesce(sum(cp.progress), 0) from challenge_progress cp join challenges c on c.id = cp.challenge_id
  where cp.user_id = :'pat' and c.type = 'homework_on_time') = (select n from on_time_before)
  and not exists (select 1 from token_ledger where user_id = :'pat' and source = 'homework'),
  'extended homework gets no on-time bonus (no "on time" quest progress, no tokens)');
select pg_temp.as_user(:'tutor');
select grade_submission('00000000-0000-0000-0000-000000005102', 20, 'On time');
select set_config('request.jwt.claim.sub', '', false);
select pg_temp.check((select coalesce(sum(cp.progress), 0) from challenge_progress cp join challenges c on c.id = cp.challenge_id
  where cp.user_id = :'pat' and c.type = 'homework_on_time') > (select n from on_time_before)
  and (select sum(amount) from token_ledger where user_id = :'pat' and source = 'homework') = 20,
  'homework handed in on time without an extension still gets the on-time bonus');
select pg_temp.check((select sum(amount) from xp_events where user_id = :'pat' and reason = 'homework' and ref = '00000000-0000-0000-0000-0000000a0101') > 0
  and (select sum(amount) from xp_events where user_id = :'pat' and reason = 'homework' and ref = '00000000-0000-0000-0000-0000000a0101')
    = (select sum(amount) from xp_events where user_id = :'pat' and reason = 'homework' and ref = '00000000-0000-0000-0000-0000000a0102'),
  'extended homework still gets its normal XP (same as the same mark on time)');
-- 29 days after the last use it is still blocked; 30 days after, the second extension works
update assignment_overrides set extended_at = now() - interval '29 days' where user_id = :'pat';
set role authenticated; select pg_temp.as_user(:'pat');
select pg_temp.check(pg_temp.fails('select use_extension(''00000000-0000-0000-0000-0000000a0103'')', 'you can use your next one on ' || :'next1'),
  'Homework Extension: still blocked 29 days after the last use (next one tomorrow)');
reset role;
update assignment_overrides set extended_at = now() - interval '30 days' where user_id = :'pat';
set role authenticated; select pg_temp.as_user(:'pat');
select use_extension('00000000-0000-0000-0000-0000000a0103') is not null as second_used \gset
reset role;
select pg_temp.check(:'second_used'::boolean and (select qty from user_powerups where user_id = :'pat' and code = 'extension') = 0,
  'Homework Extension: usable again 30 days after the last use');
