-- Bounty rules (0040): the owner loses half of each coin payout, and 3 claims of the same player's bounty
-- start a 2-week pause for that claimer only. Runs after minigames.sql, with fresh students.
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
-- a classic battle the winners win; the first loser starts on the given win streak
create or replace function pg_temp.fight(p_code text, winners uuid[], losers uuid[], p_streak int default 5) returns uuid
language plpgsql as $f$
declare b uuid; u uuid;
begin
  update profiles set win_streak = p_streak, wanted_since = now() - interval '2 hours' where id = losers[1];
  insert into battles(code, mode, host_id, status, style, course_id)
  values (p_code, case when cardinality(winners) + cardinality(losers) > 2 then '2v2' else '1v1' end, winners[1], 'live', 'classic',
          (select id from courses where slug = 'o-computer-science')) returning id into b;
  foreach u in array winners loop insert into battle_players(battle_id, user_id, team, score) values (b, u, 1, 500); end loop;
  foreach u in array losers loop insert into battle_players(battle_id, user_id, team, score) values (b, u, 2, 100); end loop;
  perform battle_finish(b);
  return b;
end $f$;
-- coins the owner lost in a battle (0 if none)
create or replace function pg_temp.lost(u uuid, b uuid) returns int language sql as $f$
  select coalesce(-sum(coins), 0)::int from xp_events where user_id = u and reason = 'bounty_lost' and ref = b::text;
$f$;
create or replace function pg_temp.lim(c uuid, o uuid) returns bounty_claim_limits language sql as $f$
  select * from bounty_claim_limits where claimer_id = c and owner_id = o;
$f$;

\set uma '00000000-0000-0000-0000-000000000081'
\set vic '00000000-0000-0000-0000-000000000082'
\set wes '00000000-0000-0000-0000-000000000083'
\set xan '00000000-0000-0000-0000-000000000084'
insert into auth.users values (:'uma', '{"full_name":"Uma","provider_id":"81"}'), (:'vic', '{"full_name":"Vic","provider_id":"82"}'),
  (:'wes', '{"full_name":"Wes","provider_id":"83"}'), (:'xan', '{"full_name":"Xan","provider_id":"84"}');
update profiles set status = 'approved', win_streak = 0 where id in (:'uma', :'vic', :'wes', :'xan');
update profiles set coins = 1000 where id = :'vic';

select pg_temp.check((select count(*) from economy_rules where key in
  ('bounty_owner_loss_percent', 'bounty_claims_per_owner', 'bounty_claim_pause_days')) = 3, 'the three bounty rules are in economy_rules');
select pg_temp.check(econ_int('bounty_owner_loss_percent') = 50 and econ_int('bounty_claims_per_owner') = 3 and econ_int('bounty_claim_pause_days') = 14,
  'rules: owner loses 50%, 3 claims, then a 14-day pause');
select pg_temp.check(not coin_capped_reason('bounty') and not coin_capped_reason('bounty_lost'), 'bounty coins stay outside the weekly coin cap');

-- ---------------------------------------------------------------- B1: Uma claims Vic's 5-streak bounty, with her weekly cap already full
insert into xp_events(user_id, amount, coins, reason, ref) values (:'uma', 0, 175, 'quiz', 'test:fill-weekly-cap');
select pg_temp.check(weekly_capped_coins(:'uma') >= 175, 'Uma''s weekly coin cap is full before the claim');
select coins as uma0 from profiles where id = :'uma' \gset
select pg_temp.fight('BR-B1', array[:'uma'::uuid], array[:'vic'::uuid]) as b1 \gset
select pg_temp.check((select coins from bounty_events where battle_id = :'b1' and kind = 'claim' and user_id = :'uma') = 250,
  'B1 claim pays 250 coins');
select pg_temp.check((select coalesce(sum(coins), 0) from xp_events where user_id = :'uma' and reason = 'bounty' and ref = :'b1') = 250,
  'B1 the 250 coins are paid in full although the weekly cap is full');
select pg_temp.check((select coins from profiles where id = :'uma') >= :uma0 + 250, 'B1 Uma''s coins went up by at least 250');
select pg_temp.check(pg_temp.lost(:'vic', :'b1') = 125, 'B1 Vic loses half the payout: 125 coins');
select pg_temp.check((select coins from bounty_events where battle_id = :'b1' and kind = 'ended' and user_id = :'vic') = 125,
  'B1 Vic''s "ended" event shows the 125 coins lost');
select pg_temp.check((select body from notifications where user_id = :'vic' and title = 'Streak over' order by id desc limit 1)
  like '%took the bounty. It cost you 125 coins.%', 'B1 Vic''s notification says what the bounty cost');
select pg_temp.check((pg_temp.lim(:'uma', :'vic')).claims = 1 and (pg_temp.lim(:'uma', :'vic')).paused_until is null, 'B1 Uma has 1 claim on Vic');
select pg_temp.check((select win_streak from profiles where id = :'vic') = 0, 'B1 Vic''s streak is over');

-- ---------------------------------------------------------------- B2, B3: the third claim starts a 2-week pause
select pg_temp.fight('BR-B2', array[:'uma'::uuid], array[:'vic'::uuid]) as b2 \gset
select pg_temp.check(pg_temp.lost(:'vic', :'b2') = 125 and (pg_temp.lim(:'uma', :'vic')).claims = 2, 'B2 second claim: Vic loses 125, 2 claims');
select pg_temp.fight('BR-B3', array[:'uma'::uuid], array[:'vic'::uuid]) as b3 \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b3' and kind = 'claim' and user_id = :'uma' and coins = 250)
  and pg_temp.lost(:'vic', :'b3') = 125, 'B3 third claim still pays (250) and costs Vic 125');
select pg_temp.check((pg_temp.lim(:'uma', :'vic')).claims = 0
  and (pg_temp.lim(:'uma', :'vic')).paused_until between now() + interval '13 days 23 hours' and now() + interval '14 days 1 hour',
  'B3 the third claim starts a 14-day pause for Uma on Vic (count starts again)');

-- ---------------------------------------------------------------- B4: Uma beats Vic while paused: no claim, no loss, the streak still ends
select coins as uma4 from profiles where id = :'uma' \gset
select pg_temp.fight('BR-B4', array[:'uma'::uuid], array[:'vic'::uuid]) as b4 \gset
select pg_temp.check(not exists (select 1 from bounty_events where battle_id = :'b4' and kind = 'claim'), 'B4 paused: no claim');
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b4' and kind = 'paused' and user_id = :'uma' and other_id = :'vic' and streak = 5),
  'B4 paused: a "paused" event for Uma');
select pg_temp.check(not exists (select 1 from xp_events where user_id = :'uma' and reason = 'bounty' and ref = :'b4'), 'B4 paused: no bounty XP or coins');
select pg_temp.check(pg_temp.lost(:'vic', :'b4') = 0
  and (select coins from bounty_events where battle_id = :'b4' and kind = 'ended' and user_id = :'vic') = 0, 'B4 paused: Vic loses nothing');
select pg_temp.check((select win_streak from profiles where id = :'vic') = 0, 'B4 paused: Vic''s streak still ends');
select pg_temp.check((select body from notifications where user_id = :'uma' and title = 'Bounty paused' order by id desc limit 1)
  = 'You''ve claimed Vic''s bounty 3 times. You can claim it again on '
    || to_char((pg_temp.lim(:'uma', :'vic')).paused_until at time zone 'Indian/Mauritius', 'FMDD Mon') || '. Your normal battle rewards still count.',
  'B4 Uma is told "Bounty paused" and when she can claim Vic''s bounty again');
select pg_temp.check((select reward_xp from battle_players where battle_id = :'b4' and user_id = :'uma') > 0
  and exists (select 1 from xp_events where user_id = :'uma' and reason = 'battle' and ref = :'b4' and amount > 0),
  'B4 a paused winner still gets their normal battle XP');
select pg_temp.check((select body from notifications where user_id = :'vic' and title = 'Streak over' order by id desc limit 1)
  not like '%took the bounty%', 'B4 Vic''s notification doesn''t say anyone took the bounty');
select pg_temp.check((pg_temp.lim(:'uma', :'vic')).claims = 0, 'B4 a paused win doesn''t count as a claim');

-- ---------------------------------------------------------------- B5, B6: everyone else can still claim it; team winners split one bounty
select pg_temp.fight('BR-B5', array[:'wes'::uuid], array[:'vic'::uuid]) as b5 \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b5' and kind = 'claim' and user_id = :'wes' and coins = 250)
  and pg_temp.lost(:'vic', :'b5') = 125, 'B5 Wes can still claim Vic''s bounty while Uma is paused');
select pg_temp.fight('BR-B6', array[:'wes'::uuid, :'xan'::uuid], array[:'vic'::uuid]) as b6 \gset
select pg_temp.check((select count(*) from bounty_events where battle_id = :'b6' and kind = 'claim' and coins = 125) = 2
  and (select coalesce(sum(coins), 0) from xp_events where reason = 'bounty' and ref = :'b6') = 250,
  'B6 2-vs-1: the two winners split one 250 bounty, 125 each');
select pg_temp.check((select count(*) from bounty_events where battle_id = :'b6' and kind = 'claim' and xp > 0) = 2,
  'B6 each winner still gets the XP bonus on their own battle XP');
select pg_temp.check(pg_temp.lost(:'vic', :'b6') = 125
  and (select coins from bounty_events where battle_id = :'b6' and kind = 'ended' and user_id = :'vic') = 125,
  'B6 Vic loses half of one bounty: 125');
select pg_temp.check((select body from notifications where user_id = :'wes' and title like '%Bounty claimed%' order by id desc limit 1)
  like '%and 125 coins (your share of the 250-coin bounty).', 'B6 the claim notification says it was a share');
select pg_temp.check((pg_temp.lim(:'wes', :'vic')).claims = 2 and (pg_temp.lim(:'xan', :'vic')).claims = 1, 'B6 each winner counts one claim');

-- ---------------------------------------------------------------- B6b: 2v2 with one winner paused
-- Uma (still paused on Vic) and Xan beat Vic and Wes: Xan gets only his share, Uma's share isn't paid
select pg_temp.fight('BR-B6B', array[:'uma'::uuid, :'xan'::uuid], array[:'vic'::uuid, :'wes'::uuid]) as b6b \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b6b' and kind = 'paused' and user_id = :'uma')
  and not exists (select 1 from bounty_events where battle_id = :'b6b' and kind = 'claim' and user_id = :'uma'),
  'B6b the paused winner doesn''t claim');
select pg_temp.check((select coins from bounty_events where battle_id = :'b6b' and kind = 'claim' and user_id = :'xan') = 125
  and (select coalesce(sum(coins), 0) from xp_events where reason = 'bounty' and ref = :'b6b') = 125,
  'B6b the other winner gets only his share (125); the paused share isn''t paid');
select pg_temp.check(pg_temp.lost(:'vic', :'b6b') = 62
  and (select coins from bounty_events where battle_id = :'b6b' and kind = 'ended' and user_id = :'vic') = 62,
  'B6b Vic loses 50% of what was actually paid: 62');
select pg_temp.check((pg_temp.lim(:'xan', :'vic')).claims = 2 and (pg_temp.lim(:'uma', :'vic')).claims = 0, 'B6b only the paying claim is counted');

-- ---------------------------------------------------------------- B7: when the pause is over, Uma can claim again
update bounty_claim_limits set paused_until = now() - interval '1 minute' where claimer_id = :'uma' and owner_id = :'vic';
select pg_temp.fight('BR-B7', array[:'uma'::uuid], array[:'vic'::uuid]) as b7 \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b7' and kind = 'claim' and user_id = :'uma'), 'B7 after the pause Uma can claim again');
select pg_temp.check((pg_temp.lim(:'uma', :'vic')).claims = 1 and (pg_temp.lim(:'uma', :'vic')).paused_until is null, 'B7 the count starts again at 1');

-- ---------------------------------------------------------------- B8: the owner never goes below 0 coins
update profiles set coins = 10 where id = :'vic';
select pg_temp.fight('BR-B8', array[:'uma'::uuid], array[:'vic'::uuid]) as b8 \gset
select pg_temp.check((select coins from profiles where id = :'vic') = 0, 'B8 Vic with few coins ends on 0, not below');
select pg_temp.check(pg_temp.lost(:'vic', :'b8') between 10 and 124
  and (select coins from bounty_events where battle_id = :'b8' and kind = 'ended' and user_id = :'vic') = pg_temp.lost(:'vic', :'b8'),
  'B8 Vic only loses the coins he had');
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b8' and kind = 'claim' and user_id = :'uma' and coins = 250),
  'B8 Uma still gets the full 250');

-- ---------------------------------------------------------------- B9: a 3-streak claim pays XP only, costs nothing, and still counts
update profiles set coins = 1000 where id = :'vic';
select pg_temp.fight('BR-B9', array[:'uma'::uuid], array[:'vic'::uuid], 3) as b9 \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b9' and kind = 'claim' and user_id = :'uma' and coins = 0),
  'B9 a 3-streak claim pays no coins');
select pg_temp.check(pg_temp.lost(:'vic', :'b9') = 0 and not exists (select 1 from xp_events where user_id = :'vic' and reason = 'bounty_lost' and ref = :'b9'),
  'B9 no coins paid out, so Vic loses nothing');
select pg_temp.check((select body from notifications where user_id = :'vic' and title = 'Streak over' order by id desc limit 1)
  like '%took the bounty.%' and (select body from notifications where user_id = :'vic' and title = 'Streak over' order by id desc limit 1) not like '%cost you%',
  'B9 Vic''s notification: bounty taken, no cost');
select pg_temp.check((pg_temp.lim(:'uma', :'vic')).claims = 0 and (pg_temp.lim(:'uma', :'vic')).paused_until > now(),
  'B9 the XP-only claim was Uma''s third, so she is paused again');

-- ---------------------------------------------------------------- B10: the rules can be switched off in economy_rules
update economy_rules set value = 0 where key = 'bounty_claims_per_owner';
update economy_rules set value = 0 where key = 'bounty_owner_loss_percent';
select pg_temp.fight('BR-B10', array[:'uma'::uuid], array[:'vic'::uuid]) as b10 \gset
select pg_temp.check(exists (select 1 from bounty_events where battle_id = :'b10' and kind = 'claim' and user_id = :'uma' and coins = 250),
  'B10 claim limit 0 = no limit: Uma claims despite her pause');
select pg_temp.check(pg_temp.lost(:'vic', :'b10') = 0, 'B10 loss 0% = Vic keeps his coins');
update economy_rules set value = 3 where key = 'bounty_claims_per_owner';
update economy_rules set value = 50 where key = 'bounty_owner_loss_percent';

-- ---------------------------------------------------------------- who can see and change the claim limits
set role authenticated; select pg_temp.as_user(:'uma');
select pg_temp.check((select count(*) from bounty_claim_limits) = 1 and (select owner_id from bounty_claim_limits) = :'vic',
  'students see only their own claim limits');
select pg_temp.check(pg_temp.fails(format('insert into bounty_claim_limits(claimer_id, owner_id) values (%L, %L)', :'uma', :'wes'), 'permission denied'),
  'students cannot add claim limits');
select pg_temp.check(pg_temp.fails(format('update bounty_claim_limits set paused_until = null where claimer_id = %L', :'uma'), 'permission denied'),
  'students cannot lift their own pause');
select pg_temp.check(pg_temp.fails(format('select bounty_settle(%L)', :'b1'), 'permission denied'), 'students cannot run bounty_settle');
select pg_temp.as_user('00000000-0000-0000-0000-000000000001');
select pg_temp.check((select count(*) from bounty_claim_limits) >= 3, 'the tutor sees every claim limit');
reset role; set role anon; select pg_temp.as_user('');
select pg_temp.check(pg_temp.fails('select 1 from bounty_claim_limits', 'permission denied'), 'anon cannot read claim limits');
reset role;

-- ---------------------------------------------------------------- running the update again keeps rules and counts
update economy_rules set value = 40 where key = 'bounty_owner_loss_percent';
select claims as wes_claims from bounty_claim_limits where claimer_id = :'wes' and owner_id = :'vic' \gset
\i supabase/migrations/0040_bounty_rules.sql
select pg_temp.check(econ_int('bounty_owner_loss_percent') = 40, 're-running 0040 keeps a changed rule');
select pg_temp.check((pg_temp.lim(:'wes', :'vic')).claims = :wes_claims, 're-running 0040 keeps the claim counts');
update economy_rules set value = 50 where key = 'bounty_owner_loss_percent';
