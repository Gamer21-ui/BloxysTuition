-- game-v6 (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 1 of 3: run the parts in order.

-- Bloxy's Academy x Roblox: game API v6, the website side of what the game branch calls (roblox/README.md,
-- "What the website must add"). Safe to run twice. Needs 0044 first. NOT run yet: Fun runs it by hand.
--
-- quiz_answers: every mini-game's question round, Obby gates and Duel rounds. Each answer is checked here, counts once
--   per match (a retry pays nothing, and a match may send its question round and its in-game questions separately),
--   right ones earn game_quiz_xp_per_right XP under the tutor's daily game XP cap, wrong bank answers go to the
--   student's Fix my mistakes deck, and the tutor's own revision questions are marked answered. No coins or tokens.
-- duel_result: a Duel Arena match into the student's battle results (/battles and the battle-wins board). The same
--   match counts once; XP for a win or a draw under the daily game XP cap, at most game_duel_daily duels a day and
--   game_duel_per_opponent a day against the same player. No coins or tokens (the match prize is the mini-game pot).
-- milestone: tycoon_complete / as_one_year. The title and cosmetics from 0044 plus a one-off XP + coin reward
--   (economy rules), paid once per student whoever triggers it (the game, or the daily tick for AS students).
-- notes: short study notes for the game's book: the student's own (written on /me) and the tutor's shared ones (one
--   student, or everyone taking a course). Plain text, 1-140 characters, no links or @names. The tutor's private
--   notes (tutor_notes) are never sent.
-- profile: + days_enrolled, alltime_xp, week_xp (the weekly board's score), week_resets_at, track, milestones, theme
--   (the API turns theme + theme_mode into colours). Boards for the game no longer carry website names.
-- The v5 actions track and tycoon_complete are replaced by profile.track and milestone. game_api_version() -> 6.

do $$ begin
  if to_regprocedure('public.game_leaderboard(text,integer,bigint)') is null then
    raise exception 'Run the phase9 update (2026-12-15, both parts) first, then this one.';
  end if;
end $$;

insert into economy_rules(key, value, note) values
  ('game_quiz_xp_per_right', 5, 'Roblox mini-games: XP for each right answer to a website question (daily game XP cap)'),
  ('game_duel_win_xp', 20, 'Roblox Duel Arena: XP for a win (daily game XP cap)'),
  ('game_duel_draw_xp', 10, 'Roblox Duel Arena: XP for a draw (daily game XP cap)'),
  ('game_duel_daily', 5, 'Roblox Duel Arena: duels a day that give XP and count on the battle-wins board'),
  ('game_duel_per_opponent', 3, 'Roblox Duel Arena: of those, at most this many a day against the same player'),
  ('milestone_tycoon_xp', 250, 'Milestone reward: whole tycoon finished, XP'),
  ('milestone_tycoon_coins', 50, 'Milestone reward: whole tycoon finished, coins'),
  ('milestone_as_xp', 150, 'Milestone reward: one year on the AS course, XP'),
  ('milestone_as_coins', 25, 'Milestone reward: one year on the AS course, coins')
on conflict (key) do nothing;

-- ================================================================ theme mode (the site keeps light/dark in a cookie)
alter table profiles add column if not exists theme_mode text not null default 'light';

alter table profiles drop constraint if exists profiles_theme_mode_check;

alter table profiles add constraint profiles_theme_mode_check check (theme_mode in ('light', 'dark'));

grant update (theme_mode) on profiles to authenticated;

-- ================================================================ milestones: a one-off reward, paid once
alter table profile_milestones add column if not exists xp int not null default 0;

alter table profile_milestones add column if not exists coins int not null default 0;

alter table profile_milestones add column if not exists reward_paid boolean not null default false;

-- 0044's grant plus the reward. true = this call gave something (a new milestone, or the reward of one given before
-- rewards existed); false = nothing new.
create or replace function grant_milestone(p_user uuid, p_key text) returns boolean
language plpgsql security definer set search_path = public as $$
declare v_title text; fresh boolean; paid boolean; res jsonb; v_xp int; v_coins int; reward text;
begin
  insert into profile_milestones(user_id, key) values (p_user, p_key) on conflict do nothing;
  fresh := found;
  select reward_paid into paid from profile_milestones where user_id = p_user and key = p_key for update;
  if paid then return false; end if;
  -- XP + coins from the economy rules; not boosted by the game and not under any weekly coin cap
  res := award_xp(p_user, greatest(0, econ_int(case p_key when 'tycoon_complete' then 'milestone_tycoon_xp' else 'milestone_as_xp' end)),
                  'milestone', p_key, null,
                  greatest(0, econ_int(case p_key when 'tycoon_complete' then 'milestone_tycoon_coins' else 'milestone_as_coins' end)), false);
  v_xp := coalesce((res ->> 'xp')::int, 0);
  v_coins := coalesce((res ->> 'coins')::int, 0);
  update profile_milestones set reward_paid = true, xp = v_xp, coins = v_coins where user_id = p_user and key = p_key;
  reward := case when v_xp > 0 or v_coins > 0 then ' Reward: ' || v_xp || ' XP and ' || v_coins || ' coins.' else '' end;
  if fresh then
    insert into user_items(user_id, item_id)
    select p_user, id from shop_items where reward_only and data ->> 'milestone' = p_key on conflict do nothing;
    select data ->> 'text' into v_title from shop_items where reward_only and kind = 'title' and data ->> 'milestone' = p_key limit 1;
    if v_title is not null then update profiles set title = v_title where id = p_user; end if;
    if p_key = 'tycoon_complete' then
      perform notify(p_user, '🏛️ Tycoon complete!', 'You finished the whole academy. The Academy Architect title, the Architect frame '
        || 'and the Architect name style are yours for good.' || reward, '/shop');
    else
      perform notify(p_user, '🎓 One year of AS', 'A full year on the AS course: the AS Graduate title and the AS Laurel frame '
        || 'are yours for good.' || reward, '/shop');
    end if;
  elsif reward <> '' then
    perform notify(p_user, '🎁 Milestone reward', 'For your ' || case p_key when 'tycoon_complete' then 'finished tycoon' else 'year on the AS course' end
      || ':' || reward, '/dashboard');
  end if;
  return true;
end $$;

-- AS students a year after enrolling get the milestone (and anyone whose reward wasn't paid yet). Daily cron.
create or replace function track_tick() returns int
language plpgsql security definer set search_path = public as $$
declare u uuid; n int := 0;
begin
  for u in select p.id from profiles p
           where p.status = 'approved' and p.role = 'student' and p.tier = 'AS'
             and today_local() - (p.created_at at time zone 'Indian/Mauritius')::date >= econ_int('as_milestone_days')
             and not exists (select 1 from profile_milestones m where m.user_id = p.id and m.key = 'as_year' and m.reward_paid) loop
    if grant_milestone(u, 'as_year') then n := n + 1; end if;
  end loop;
  return n;
end $$;

-- the API's milestone names (as_one_year is stored as as_year)
create or replace function milestone_api_name(p_key text) returns text language sql immutable as $$
  select case p_key when 'as_year' then 'as_one_year' else p_key end;
$$;

-- the game says a milestone was reached. tycoon_complete is trusted; as_one_year is checked here (AS, a year enrolled).
create or replace function game_milestone(p_roblox bigint, p_milestone text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare p profiles%rowtype; v_key text; due date; had boolean; fresh boolean; m profile_milestones%rowtype;
begin
  v_key := case p_milestone when 'tycoon_complete' then 'tycoon_complete' when 'as_one_year' then 'as_year' end;
  if v_key is null then raise exception 'milestone must be tycoon_complete or as_one_year'; end if;
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  had := exists (select 1 from profile_milestones where user_id = p.id and key = v_key);
  if p.role <> 'student' and not had then
    return jsonb_build_object('ok', false, 'linked', true, 'error', 'not_eligible', 'message', 'Milestones are for students.');
  end if;
  if v_key = 'as_year' and not had then
    if p.tier <> 'AS' then
      return jsonb_build_object('ok', false, 'linked', true, 'error', 'not_eligible', 'message', 'The one-year milestone is for AS Level students.');
    end if;
    due := (p.created_at at time zone 'Indian/Mauritius')::date + econ_int('as_milestone_days');
    if today_local() < due then
      return jsonb_build_object('ok', false, 'linked', true, 'error', 'not_yet', 'due_on', due,
        'message', 'Not a full year on the AS course yet: it comes on ' || to_char(due, 'FMDD Mon YYYY') || '.');
    end if;
  end if;
  fresh := grant_milestone(p.id, v_key);
  select * into m from profile_milestones where user_id = p.id and key = v_key;
  return jsonb_build_object('ok', true, 'linked', true, 'duplicate', not fresh, 'milestone', p_milestone,
    'xp', m.xp, 'coins', m.coins, 'granted_at', m.granted_at,
    'title', (select data ->> 'text' from shop_items where reward_only and kind = 'title' and data ->> 'milestone' = v_key limit 1),
    'items', coalesce((select jsonb_agg(jsonb_build_object('kind', kind, 'code', code, 'name', name) order by sort)
                       from shop_items where reward_only and data ->> 'milestone' = v_key), '[]'::jsonb));
end $$;

-- ================================================================ profile: track, week XP, milestones, theme
-- the student's level track (0044's track_info, reshaped for profile.track)
create or replace function track_info(p_user uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; fast boolean;
begin
  select * into p from profiles where id = p_user;
  fast := p.tier = 'A';
  return jsonb_build_object(
    'name', case p.tier when 'A' then 'a_fast' when 'AS' then 'as' else 'standard' end,
    'cost_percent', case when fast then econ_int('a_track_cost_percent') else 100 end,
    'gate_divisor', case when fast then econ('a_track_gate_divisor') else 1 end,
    'on_leaderboards', p.role = 'student' and not fast,
    'as_year_at', case when p.tier = 'AS' then (p.created_at at time zone 'Indian/Mauritius')::date + econ_int('as_milestone_days') end);
end $$;

-- game_profile (0039) plus the fields the game's tracks, boards, awards and GUI theme read
create or replace function game_profile(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; days int;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  days := greatest(0, today_local() - (p.created_at at time zone 'Indian/Mauritius')::date);
  return jsonb_build_object(
    'linked', true, 'name', p.display_name, 'role', p.role, 'tier', p.tier, 'subjects', to_jsonb(p.subjects),
    'xp', p.xp, 'level', level_from_xp(p.xp), 'prestige', coalesce(p.prestige, 0), 'xp_boost', 1 + 0.15 * coalesce(p.prestige, 0),
    'coins', p.coins, 'streak', p.streak, 'title', p.title, 'name_style', p.name_style, 'frame', p.frame,
    'today', game_today(p.id),
    'tokens', token_balance(p.id),
    'weeks_enrolled', days / 7,
    'scholar', coalesce((scholar_status(p.id) ->> 'scholar')::boolean, false))
  || jsonb_build_object(
    'days_enrolled', days,
    'alltime_xp', (p.lifetime_xp + p.xp)::bigint,
    'week_xp', weekly_study_xp(p.id),
    'week_resets_at', local_week_start() + interval '7 days',
    'track', track_info(p.id),
    'milestones', coalesce((select jsonb_agg(jsonb_build_object('key', milestone_api_name(m.key), 'granted_at', m.granted_at,
        'xp', m.xp, 'coins', m.coins,
        'title', (select s.data ->> 'text' from shop_items s where s.reward_only and s.kind = 'title' and s.data ->> 'milestone' = m.key limit 1))
        order by m.granted_at) from profile_milestones m where m.user_id = p.id), '[]'::jsonb),
    'theme', p.theme, 'theme_mode', p.theme_mode);
end $$;

-- ================================================================ boards: no website names in the game
create or replace function game_leaderboard(p_board text, p_limit int default 10, p_roblox bigint default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare n int := least(greatest(coalesce(p_limit, 10), 1), 50); v_rows jsonb; me jsonb; who profiles%rowtype;
begin
  if p_board is null or p_board not in ('alltime', 'weekly') then raise exception 'board must be alltime or weekly'; end if;
  -- roblox_id null: a student who hasn't linked the game (the game shows a placeholder, never a website name)
  select coalesce(jsonb_agg(jsonb_build_object('rank', place, 'roblox_id', roblox_id, 'title', title,
           'level', level, 'prestige', prestige, 'xp', xp) order by place), '[]'::jsonb)
    into v_rows from board_table(p_board) where place <= n;
  if p_roblox is not null then
    select * into who from profiles where game_roblox_id = p_roblox and status = 'approved';
    if found then
      select jsonb_build_object('rank', place, 'xp', xp, 'level', level, 'on_board', true) into me
      from board_table(p_board) where user_id = who.id;
      if me is null then
        me := jsonb_build_object('rank', null, 'level', level_from_xp(who.xp), 'on_board', false,
          'xp', case when p_board = 'alltime' then (who.lifetime_xp + who.xp)::bigint else weekly_study_xp(who.id) end,
          'reason', case when who.tier = 'A' then 'a_level_track' else 'not_a_student' end);
      end if;
    end if;
  end if;
  return jsonb_build_object('board', p_board, 'rows', v_rows, 'me', me,
    'resets_at', case when p_board = 'weekly' then local_week_start() + interval '7 days' end);
end $$;
