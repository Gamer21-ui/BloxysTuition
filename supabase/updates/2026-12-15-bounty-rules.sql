-- bounty-rules (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Bounty rules decided by Fun (15 Dec 2026), like the Blox Fruits bounty system. Safe to run twice.
--   * Claims pay coins (never tokens), can happen any time, and stay outside the 175 weekly coin cap (as before).
--   * The bounty's owner loses half of every coin payout for their bounty (never below 0 coins).
--   * Anti-farming: once a player has claimed the same player's bounty 3 times, they can't claim that player's
--     bounty again for 2 weeks. Everyone else still can. (Claims made before this update don't count.)
--   * Team battles (Fun's review): there is one bounty per battle. Its coins are split equally between the winning
--     students (rounded down, any leftover dropped); each winner still gets the XP bonus on their own battle XP and
--     counts one claim. A paused winner's share isn't paid, and the owner loses 50% of what was actually paid.
--     A paused winner still gets their normal battle XP and coins: only the bounty is skipped.
-- Needs the tokens-scholar update (0037) first: the three numbers live in economy_rules.

do $$ begin
  if to_regclass('public.economy_rules') is null then
    raise exception 'Run the tokens-scholar update (2026-12-15) first: the bounty rules are stored in its economy_rules table.';
  end if;
end $$;

insert into economy_rules(key, value, note) values
  ('bounty_owner_loss_percent', 50, 'Percent of each bounty coin payout that the bounty''s owner loses'),
  ('bounty_claims_per_owner', 3, 'Times a player can claim the same player''s bounty before a pause (0 = no limit)'),
  ('bounty_claim_pause_days', 14, 'Days a player can''t claim that same player''s bounty after the limit')
on conflict (key) do nothing;

-- how many times each player has claimed each other player's bounty since their last pause
create table if not exists bounty_claim_limits (
  claimer_id uuid not null references profiles(id) on delete cascade,
  owner_id uuid not null references profiles(id) on delete cascade,
  claims int not null default 0,
  paused_until timestamptz,                  -- no claims of owner_id's bounty by claimer_id until then
  primary key (claimer_id, owner_id)
);
alter table bounty_claim_limits enable row level security;
drop policy if exists bounty_limits_select on bounty_claim_limits;
create policy bounty_limits_select on bounty_claim_limits for select using (claimer_id = auth.uid() or is_tutor());
revoke all on bounty_claim_limits from anon, authenticated;
grant select on bounty_claim_limits to authenticated;
grant all on bounty_claim_limits to service_role;

-- 'paused': this winner couldn't claim the bounty (the 3-claims limit).
-- Only widened when 'paused' is missing, so running this again can't drop a kind a later update adds.
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'bounty_events_kind_check' and pg_get_constraintdef(oid) like '%paused%') then
    alter table bounty_events drop constraint if exists bounty_events_kind_check;
    alter table bounty_events add constraint bounty_events_kind_check
      check (kind in ('streak', 'claim', 'hot', 'ended', 'survivor', 'paused'));
  end if;
end $$;

-- bounty_settle (last changed in 0032) with the two new rules, marked "0040". Everything else is unchanged.
create or replace function bounty_settle(p_battle uuid) returns void
language plpgsql security definer set search_path = public as $$
declare b battles%rowtype; c courses%rowtype; wpl record; lpl record; victim record; base numeric; pct numeric; bonus int; coins int;
        grows boolean; newstreak int; res jsonb; winner_name text; since timestamptz; dur text;
        lim bounty_claim_limits%rowtype; per_owner int := econ_int('bounty_claims_per_owner');
        paid_out int := 0; lost int := 0; claimed boolean := false; bounty_coins int := 0; claimers int := 0; share int := 0;
begin
  select * into b from battles where id = p_battle;
  if b.winner_team is null or b.winner_team = 0 then return; end if;            -- draws change nothing
  if (select count(distinct team) from battle_players where battle_id = b.id) < 2 then return; end if;
  select * into c from courses where id = b.course_id;

  -- the biggest streak on the losing side is the bounty (read before streaks are reset)
  select p.id, p.win_streak, p.display_name into victim
  from battle_players bp join profiles p on p.id = bp.user_id
  where bp.battle_id = b.id and bp.team <> b.winner_team and p.role = 'student'
  order by p.win_streak desc limit 1;

  -- 0040: one bounty per battle; the winning students split its coins equally (rounded down, the rest is dropped)
  select count(*) into claimers from battle_players bp join profiles p on p.id = bp.user_id
  where bp.battle_id = b.id and bp.team = b.winner_team and p.role = 'student';
  bounty_coins := coalesce((victim.win_streak / 5) * 250, 0);
  share := case when claimers > 0 then bounty_coins / claimers else 0 end;

  for wpl in select bp.user_id, bp.reward_xp, p.win_streak, p.display_name from battle_players bp join profiles p on p.id = bp.user_id
             where bp.battle_id = b.id and bp.team = b.winner_team and p.role = 'student' loop
    -- base XP this battle paid (before multipliers), so bonuses use the same boosts
    select coalesce(sum(amount / nullif(multiplier, 0)), 0) into base from xp_events
      where user_id = wpl.user_id and ref = b.id::text and reason in ('battle', 'duel', 'race');

    -- 1) claim the bounty
    if victim.id is not null and victim.win_streak >= 3 then
      -- 0040: 3 claims of the same player's bounty, then a pause for this claimer only.
      -- The row is created first so the lock below always holds, even for a first claim.
      insert into bounty_claim_limits(claimer_id, owner_id) values (wpl.user_id, victim.id) on conflict do nothing;
      select * into lim from bounty_claim_limits where claimer_id = wpl.user_id and owner_id = victim.id for update;
      if per_owner > 0 and lim.paused_until > now() then
        insert into bounty_events(battle_id, user_id, kind, other_id, streak) values (b.id, wpl.user_id, 'paused', victim.id, victim.win_streak);
        perform notify(wpl.user_id, 'Bounty paused', 'You''ve claimed ' || victim.display_name || '''s bounty ' || per_owner
          || ' times. You can claim it again on ' || to_char(lim.paused_until at time zone 'Indian/Mauritius', 'FMDD Mon')
          || '. Your normal battle rewards still count.', '/battles/' || b.code);
      else
        pct := least(victim.win_streak * 2.5, 50);
        bonus := round(base * pct / 100);
        coins := share;                                                   -- 0040: this winner's share
        if bonus > 0 or coins > 0 then
          res := award_xp(wpl.user_id, bonus, 'bounty', b.id::text, c.tier, coins, false);
        end if;
        insert into bounty_events(battle_id, user_id, kind, other_id, streak, xp, coins)
        values (b.id, wpl.user_id, 'claim', victim.id, victim.win_streak, coalesce((res->>'xp')::int, 0), coins);
        perform notify(wpl.user_id, '🎯 Bounty claimed!', 'You ended ' || victim.display_name || '''s ' || victim.win_streak || '-win streak: +'
          || pct || '% XP' || case when coins > 0 then ' and ' || coins || ' coins'
          || case when coins < bounty_coins then ' (your share of the ' || bounty_coins || '-coin bounty)' else '' end else '' end
          || '.', '/battles/' || b.code);
        res := null;
        claimed := true;
        paid_out := paid_out + coins;
        -- 0040: count the claim; the one that reaches the limit starts the pause (and the count starts again after it)
        update bounty_claim_limits set
          claims = case when per_owner > 0 and claims + 1 >= per_owner then 0 else claims + 1 end,
          paused_until = case when per_owner > 0 and claims + 1 >= per_owner
                              then now() + make_interval(days => econ_int('bounty_claim_pause_days')) end
        where claimer_id = wpl.user_id and owner_id = victim.id;
      end if;
    end if;

    -- 1b) survivor bonus: already Wanted and still winning → +25 XP and 25 coins, once a day
    if wpl.win_streak >= 3 and not exists (select 1 from bounty_events e where e.user_id = wpl.user_id and e.kind = 'survivor'
          and (e.created_at at time zone 'Indian/Mauritius')::date = today_local()) then
      res := award_xp(wpl.user_id, 25, 'bounty', b.id::text, c.tier, 25, false);
      insert into bounty_events(battle_id, user_id, kind, streak, xp, coins)
      values (b.id, wpl.user_id, 'survivor', wpl.win_streak, coalesce((res->>'xp')::int, 0), 25);
      res := null;
    end if;

    -- 2) grow the winner's streak (once per opponent per day)
    grows := exists (
      select 1 from battle_players o join profiles op on op.id = o.user_id
      where o.battle_id = b.id and o.team <> b.winner_team
        and not exists (select 1 from bounty_events e where e.user_id = wpl.user_id and e.kind = 'streak' and e.other_id = o.user_id
                          and (e.created_at at time zone 'Indian/Mauritius')::date = today_local()));
    if grows then
      newstreak := wpl.win_streak + 1;
      update profiles set win_streak = newstreak, best_win_streak = greatest(best_win_streak, newstreak),
        wanted_since = case when newstreak >= 3 then coalesce(wanted_since, now()) else wanted_since end where id = wpl.user_id;
      insert into bounty_events(battle_id, user_id, kind, other_id, streak)
      select b.id, wpl.user_id, 'streak', o.user_id, newstreak from battle_players o where o.battle_id = b.id and o.team <> b.winner_team;
      -- 3) the streaker's own bonus while hot
      if newstreak >= 3 then
        pct := least(newstreak * 2, 20);
        bonus := round(base * pct / 100);
        if bonus > 0 then res := award_xp(wpl.user_id, bonus, 'streak_bonus', b.id::text, c.tier, 0, false); end if;
        insert into bounty_events(battle_id, user_id, kind, streak, xp) values (b.id, wpl.user_id, 'hot', newstreak, coalesce((res->>'xp')::int, 0));
        res := null;
        if newstreak % 5 = 0 then
          perform notify(wpl.user_id, '🔥 ' || newstreak || '-win streak!', 'There''s now a ' || (newstreak / 5) * 250
            || '-coin bounty on your head. Everyone will be gunning for you.', '/battles');
        end if;
      end if;
    end if;
  end loop;

  -- 0040: the bounty's owner loses half of every coin payout (never below 0)
  if paid_out > 0 then
    select least(p.coins, floor(paid_out * econ('bounty_owner_loss_percent') / 100)::int) into lost
    from profiles p where p.id = victim.id for update;
    lost := greatest(0, coalesce(lost, 0));
    if lost > 0 then
      update profiles p set coins = p.coins - lost where p.id = victim.id;
      insert into xp_events(user_id, amount, coins, reason, ref) values (victim.id, 0, -lost, 'bounty_lost', b.id::text);
    end if;
  end if;

  -- 4) the losers' streaks end
  select string_agg(p.display_name, ' & ') into winner_name from battle_players bp join profiles p on p.id = bp.user_id
    where bp.battle_id = b.id and bp.team = b.winner_team;
  for lpl in select p.id, p.win_streak, p.wanted_since from battle_players bp join profiles p on p.id = bp.user_id
             where bp.battle_id = b.id and bp.team <> b.winner_team and p.win_streak > 0 loop
    if lpl.win_streak >= 3 then
      insert into bounty_events(battle_id, user_id, kind, other_id, streak, coins)
      values (b.id, lpl.id, 'ended', (select user_id from battle_players where battle_id = b.id and team = b.winner_team limit 1), lpl.win_streak,
              case when lpl.id = victim.id then lost else 0 end);
      dur := case when lpl.wanted_since is null then null
                  when now() - lpl.wanted_since >= interval '1 day' then extract(day from now() - lpl.wanted_since)::int || 'd ' || extract(hour from now() - lpl.wanted_since)::int || 'h'
                  else greatest(1, extract(epoch from now() - lpl.wanted_since)::int / 3600) || 'h' end;
      perform notify(lpl.id, 'Streak over', winner_name || ' ended your ' || lpl.win_streak || '-win streak'
        || case when lpl.id = victim.id and claimed then ' and took the bounty.' else '.' end
        || case when lpl.id = victim.id and lost > 0 then ' It cost you ' || lost || ' coins.' else '' end
        || case when dur is not null then ' You survived ' || dur || ' on the Most Wanted board.' else '' end, '/battles/' || b.code);
    end if;
    update profiles set win_streak = 0, wanted_since = null where id = lpl.id;
  end loop;
end $$;
revoke execute on function bounty_settle(uuid) from public, anon, authenticated;
grant execute on function bounty_settle(uuid) to service_role;
