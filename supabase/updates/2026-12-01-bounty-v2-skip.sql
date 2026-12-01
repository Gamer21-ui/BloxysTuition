-- Bounty v2 + vote to skip (1 Dec 2026). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Bounty v2 + duel skip votes (1 Dec 2026)
-- * Survivor bonus: a Wanted player (3+ streak) who wins again gets +25 XP and 25 coins, once a day.
-- * wanted_since: how long someone has been on the Most Wanted board (shown on their poster).
-- * Vote to skip: during a reveal, if every player votes, the battle moves on straight away.

alter table profiles add column if not exists wanted_since timestamptz;
alter table bounty_events drop constraint if exists bounty_events_kind_check;
alter table bounty_events add constraint bounty_events_kind_check check (kind in ('streak', 'claim', 'hot', 'ended', 'survivor'));
alter table battle_players add column if not exists skip_round int;
-- anyone already Wanted starts their clock now
update profiles set wanted_since = now() where win_streak >= 3 and wanted_since is null;

create or replace function bounty_settle(p_battle uuid) returns void
language plpgsql security definer set search_path = public as $$
declare b battles%rowtype; c courses%rowtype; wpl record; lpl record; victim record; base numeric; pct numeric; bonus int; coins int;
        grows boolean; newstreak int; res jsonb; winner_name text; since timestamptz; dur text;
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

  for wpl in select bp.user_id, bp.reward_xp, p.win_streak, p.display_name from battle_players bp join profiles p on p.id = bp.user_id
             where bp.battle_id = b.id and bp.team = b.winner_team and p.role = 'student' loop
    -- base XP this battle paid (before multipliers), so bonuses use the same boosts
    select coalesce(sum(amount / nullif(multiplier, 0)), 0) into base from xp_events
      where user_id = wpl.user_id and ref = b.id::text and reason in ('battle', 'duel', 'race');

    -- 1) claim the bounty
    if victim.id is not null and victim.win_streak >= 3 then
      pct := least(victim.win_streak * 2.5, 50);
      bonus := round(base * pct / 100);
      coins := (victim.win_streak / 5) * 250;
      if bonus > 0 or coins > 0 then
        res := award_xp(wpl.user_id, bonus, 'bounty', b.id::text, c.tier, coins, false);
      end if;
      insert into bounty_events(battle_id, user_id, kind, other_id, streak, xp, coins)
      values (b.id, wpl.user_id, 'claim', victim.id, victim.win_streak, coalesce((res->>'xp')::int, 0), coins);
      perform notify(wpl.user_id, '🎯 Bounty claimed!', 'You ended ' || victim.display_name || '''s ' || victim.win_streak || '-win streak: +'
        || pct || '% XP' || case when coins > 0 then ' and ' || coins || ' coins' else '' end || '.', '/battles/' || b.code);
      res := null;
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

  -- 4) the losers' streaks end
  select string_agg(p.display_name, ' & ') into winner_name from battle_players bp join profiles p on p.id = bp.user_id
    where bp.battle_id = b.id and bp.team = b.winner_team;
  for lpl in select p.id, p.win_streak, p.wanted_since from battle_players bp join profiles p on p.id = bp.user_id
             where bp.battle_id = b.id and bp.team <> b.winner_team and p.win_streak > 0 loop
    if lpl.win_streak >= 3 then
      insert into bounty_events(battle_id, user_id, kind, other_id, streak)
      values (b.id, lpl.id, 'ended', (select user_id from battle_players where battle_id = b.id and team = b.winner_team limit 1), lpl.win_streak);
      dur := case when lpl.wanted_since is null then null
                  when now() - lpl.wanted_since >= interval '1 day' then extract(day from now() - lpl.wanted_since)::int || 'd ' || extract(hour from now() - lpl.wanted_since)::int || 'h'
                  else greatest(1, extract(epoch from now() - lpl.wanted_since)::int / 3600) || 'h' end;
      perform notify(lpl.id, 'Streak over', winner_name || ' ended your ' || lpl.win_streak || '-win streak and took the bounty.'
        || case when dur is not null then ' You survived ' || dur || ' on the Most Wanted board.' else '' end, '/battles/' || b.code);
    end if;
    update profiles set win_streak = 0, wanted_since = null where id = lpl.id;
  end loop;
end $$;
revoke execute on function bounty_settle(uuid) from public, anon, authenticated;

drop function if exists most_wanted(int);
create function most_wanted(p_limit int default 5) returns table(
  id uuid, display_name text, avatar_mode text, discord_avatar_url text, roblox_headshot_url text, blocky jsonb,
  name_style text, frame text, tier tier, win_streak int, best_win_streak int, wanted_since timestamptz)
language sql stable security definer set search_path = public as $$
  select p.id, p.display_name, p.avatar_mode, p.discord_avatar_url, p.roblox_headshot_url, p.blocky, p.name_style, p.frame, p.tier,
         p.win_streak, p.best_win_streak, p.wanted_since
  from profiles p
  where is_approved() and p.status = 'approved' and p.role = 'student' and p.win_streak >= 3
  order by p.win_streak desc, p.wanted_since asc nulls last
  limit least(greatest(coalesce(p_limit, 5), 1), 20);
$$;
revoke all on function most_wanted(int) from public, anon;
grant execute on function most_wanted(int) to authenticated;

-- vote to skip the reveal: when everyone in the battle has voted, move on now
create or replace function vote_skip(p_battle uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare b battles%rowtype; voted int; total int;
begin
  select * into b from battles where id = p_battle for update;
  if not found or b.status <> 'live' or b.phase <> 'reveal' then return jsonb_build_object('skipped', false); end if;
  update battle_players set skip_round = b.current_round where battle_id = b.id and user_id = auth.uid();
  if not found then raise exception 'not in this battle'; end if;
  select count(*) filter (where skip_round = b.current_round), count(*) into voted, total from battle_players where battle_id = b.id;
  if voted >= total then
    if b.current_round >= b.round_count then
      perform battle_finish(b.id);
    else
      update battles set current_round = current_round + 1, phase = 'question', phase_started_at = now(), phase_ends_at = null where id = b.id;
    end if;
    return jsonb_build_object('skipped', true, 'voted', voted, 'total', total);
  end if;
  return jsonb_build_object('skipped', false, 'voted', voted, 'total', total);
end $$;
revoke all on function vote_skip(uuid) from public, anon;
grant execute on function vote_skip(uuid) to authenticated;
