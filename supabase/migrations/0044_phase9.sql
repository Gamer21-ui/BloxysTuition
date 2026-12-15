-- Bloxy's Academy x Roblox, phase 9 (website side): level tracks, the all-time and weekly boards, monthly voted
-- shop items, tycoon completion rewards. Safe to run twice. Needs 0043 first. NOT run yet: Fun runs it by hand.
--
-- Level tracks (from profiles.tier): O = standard; AS = one-year course, at one year enrolled the student earns the
--   "AS Graduate" title + a rare frame; A (A2, last year) = fast track: the tycoon costs a_track_cost_percent (40%)
--   and week-gates are a_track_gate_divisor (3.5x) shorter, and A Level students aren't on the all-time or weekly board.
-- Boards: all-time = every XP ever (boosted) + level (the existing "xp" board); weekly = base XP this week before any
--   multiplier (tycoon/pet boost, prestige, harder-content bonus), from Monday 00:00 Mauritius time.
-- Earned titles and cosmetics are reward-only shop items in user_items, and each milestone is a row in
--   profile_milestones: nothing deletes them, so they survive promotions, prestige and comeback resets.
-- Monthly vote: the tutor puts unreleased items up for this month's vote; students vote (one vote, changeable);
--   after the month ends the winner goes into the shop (shop_vote_tick, daily cron and the shop page).
-- game_api_version() -> 5.

do $$ begin
  if to_regprocedure('public.game_speedup(bigint,text,integer,jsonb)') is null then
    raise exception 'Run the revision-speedups update (2026-12-15) first, then this one.';
  end if;
end $$;

insert into economy_rules(key, value, note) values
  ('a_track_cost_percent', 40, 'A Level fast track: tycoon prices in percent of the normal price'),
  ('a_track_gate_divisor', 3.5, 'A Level fast track: tycoon week-gates are this many times shorter'),
  ('as_milestone_days', 365, 'AS track: days enrolled before the AS Graduate title and frame')
on conflict (key) do nothing;

-- ================================================================ rewards (reward-only: earned, never sold)
insert into shop_items(code, kind, name, description, price, rarity, min_level, data, active, sort, tutor_only, reward_only)
select v.code, v.kind, v.name, v.description, 0, v.rarity, 1, v.data::jsonb, true, v.sort, false, true from (values
  ('t-architect', 'title', 'Academy Architect', 'Earned by finishing the whole tycoon in the Roblox game.', 'legendary', '{"text": "Academy Architect", "milestone": "tycoon_complete"}', 900),
  ('architect', 'frame', 'Architect Frame', 'Ultra-rare: earned by finishing the whole tycoon.', 'legendary', '{"milestone": "tycoon_complete"}', 901),
  ('architect', 'name_style', 'Architect Name', 'Ultra-rare: earned by finishing the whole tycoon.', 'legendary', '{"milestone": "tycoon_complete"}', 902),
  ('t-as-graduate', 'title', 'AS Graduate', 'Earned by a full year on the AS course.', 'rare', '{"text": "AS Graduate", "milestone": "as_year"}', 903),
  ('as_laurel', 'frame', 'AS Laurel Frame', 'Rare: earned by a full year on the AS course.', 'rare', '{"milestone": "as_year"}', 904)
) v(code, kind, name, description, rarity, data, sort)
where not exists (select 1 from shop_items s where s.kind = v.kind and s.code = v.code);

create table if not exists profile_milestones (
  user_id uuid not null references profiles(id) on delete cascade,
  key text not null check (key in ('as_year', 'tycoon_complete')),
  granted_at timestamptz not null default now(),
  primary key (user_id, key)
);
alter table profile_milestones enable row level security;
drop policy if exists profile_milestones_select on profile_milestones;
create policy profile_milestones_select on profile_milestones for select using (user_id = auth.uid() or is_tutor());
revoke all on profile_milestones from anon, authenticated;
grant select on profile_milestones to authenticated;
grant all on profile_milestones to service_role;

-- gives a milestone's reward items once, wears its title, tells the student. true = newly granted
create or replace function grant_milestone(p_user uuid, p_key text) returns boolean
language plpgsql security definer set search_path = public as $$
declare v_title text;
begin
  insert into profile_milestones(user_id, key) values (p_user, p_key) on conflict do nothing;
  if not found then return false; end if;
  insert into user_items(user_id, item_id)
  select p_user, id from shop_items where reward_only and data ->> 'milestone' = p_key on conflict do nothing;
  select data ->> 'text' into v_title from shop_items where reward_only and kind = 'title' and data ->> 'milestone' = p_key limit 1;
  if v_title is not null then update profiles set title = v_title where id = p_user; end if;
  if p_key = 'tycoon_complete' then
    perform notify(p_user, '🏛️ Tycoon complete!', 'You finished the whole academy. The Academy Architect title, the Architect frame '
      || 'and the Architect name style are yours for good.', '/shop');
  else
    perform notify(p_user, '🎓 One year of AS', 'A full year on the AS course: the AS Graduate title and the AS Laurel frame '
      || 'are yours for good.', '/shop');
  end if;
  return true;
end $$;

-- ================================================================ level tracks
create or replace function track_info(p_user uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; days int; fast boolean;
begin
  select * into p from profiles where id = p_user;
  days := greatest(0, today_local() - (p.created_at at time zone 'Indian/Mauritius')::date);
  fast := p.tier = 'A';
  return jsonb_build_object(
    'track', case p.tier when 'A' then 'a_fast' when 'AS' then 'as' else 'standard' end, 'tier', p.tier,
    'days_enrolled', days, 'weeks_enrolled', days / 7,
    'tycoon', jsonb_build_object('cost_percent', case when fast then econ_int('a_track_cost_percent') else 100 end,
                                 'gate_divisor', case when fast then econ('a_track_gate_divisor') else 1 end),
    'on_leaderboards', not fast,
    'as_year_at', case when p.tier = 'AS' then (p.created_at at time zone 'Indian/Mauritius')::date + econ_int('as_milestone_days') end,
    'title', p.title,
    'milestones', coalesce((select jsonb_agg(jsonb_build_object('key', m.key, 'granted_at', m.granted_at,
        'title', (select s.data ->> 'text' from shop_items s where s.reward_only and s.kind = 'title' and s.data ->> 'milestone' = m.key limit 1))
        order by m.granted_at) from profile_milestones m where m.user_id = p_user), '[]'::jsonb));
end $$;

-- AS students a year (as_milestone_days) after enrolling get their milestone. Daily cron; returns how many got it.
create or replace function track_tick() returns int
language plpgsql security definer set search_path = public as $$
declare u uuid; n int := 0;
begin
  for u in select p.id from profiles p
           where p.status = 'approved' and p.role = 'student' and p.tier = 'AS'
             and today_local() - (p.created_at at time zone 'Indian/Mauritius')::date >= econ_int('as_milestone_days')
             and not exists (select 1 from profile_milestones m where m.user_id = p.id and m.key = 'as_year') loop
    if grant_milestone(u, 'as_year') then n := n + 1; end if;
  end loop;
  return n;
end $$;

-- ================================================================ boards
-- base XP this week: what was earned before any multiplier (boosts, prestige, harder-content bonus)
create or replace function weekly_study_xp(p_user uuid) returns bigint language sql stable security definer set search_path = public as $$
  select coalesce(sum(round(amount / coalesce(nullif(multiplier, 0), 1))), 0)::bigint
  from xp_events where user_id = p_user and created_at >= local_week_start() and amount <> 0;
$$;

-- get_leaderboard (0016) plus the "weekly" board, and A Level (fast track) students off the all-time and weekly boards
create or replace function get_leaderboard(p_kind text, p_limit int default 50) returns table(
  id uuid, display_name text, avatar_mode text, discord_avatar_url text, roblox_headshot_url text,
  blocky jsonb, title text, level int, value bigint, name_style text, frame text, prestige int)
language sql stable security definer set search_path = public as $$
  with cur as (select starts_at, ends_at from seasons where status = 'active' order by number desc limit 1)
  select p.id, p.display_name, p.avatar_mode, p.discord_avatar_url, p.roblox_headshot_url, p.blocky, p.title,
         level_from_xp(p.xp),
         case p_kind
           when 'xp' then p.lifetime_xp + p.xp
           when 'weekly' then weekly_study_xp(p.id)
           when 'season' then (select coalesce(sum(e.amount), 0) from xp_events e, cur
                                 where e.user_id = p.id and e.created_at >= cur.starts_at and e.created_at < cur.ends_at)
           when 'ranked' then p.rating::bigint
           when 'monthly' then (select coalesce(sum(amount), 0) from xp_events e where e.user_id = p.id
                                  and e.created_at >= date_trunc('month', now()))
           when 'attendance' then (select count(*) from attendance a where a.user_id = p.id and a.status in ('present','late'))
           when 'speedrun' then (select coalesce(max(q.points), 0) from quiz_attempts q join quizzes z on z.id = q.quiz_id
                                  where q.user_id = p.id and z.kind = 'speedrun' and not q.flagged)
           when 'battles' then (select count(*) from battles b join battle_players bp on bp.battle_id = b.id
                                  where bp.user_id = p.id and b.status = 'finished' and b.winner_team = bp.team)
           else 0 end as value,
         p.name_style, p.frame, p.prestige
  from profiles p
  where p.status = 'approved' and p.role = 'student' and is_approved()
    and (p_kind <> 'ranked' or p.ranked_played > 0)
    and (p_kind <> 'season' or exists (select 1 from cur))
    and (p_kind not in ('xp', 'weekly') or p.tier <> 'A')
  order by value desc, p.xp desc
  limit p_limit;
$$;

-- the same two boards for the game (A Level fast-track students aren't on them)
create or replace function board_table(p_board text) returns table(user_id uuid, roblox_id bigint, name text, title text,
  level int, prestige int, xp bigint, place int)
language sql stable security definer set search_path = public as $$
  select b.id, b.game_roblox_id, b.display_name, b.title, b.level, b.prestige, b.xp,
         (row_number() over (order by b.xp desc, b.total desc, b.display_name))::int
  from (select p.id, p.game_roblox_id, p.display_name, p.title, level_from_xp(p.xp) as level, coalesce(p.prestige, 0) as prestige,
               (p.lifetime_xp + p.xp)::bigint as total,
               case when p_board = 'alltime' then (p.lifetime_xp + p.xp)::bigint else weekly_study_xp(p.id) end as xp
        from profiles p where p.status = 'approved' and p.role = 'student' and p.tier <> 'A') b;
$$;

-- p_roblox (optional) adds that player's own place as "me"
create or replace function game_leaderboard(p_board text, p_limit int default 10, p_roblox bigint default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare n int := least(greatest(coalesce(p_limit, 10), 1), 50); v_rows jsonb; me jsonb; who profiles%rowtype;
begin
  if p_board is null or p_board not in ('alltime', 'weekly') then raise exception 'board must be alltime or weekly'; end if;
  select coalesce(jsonb_agg(jsonb_build_object('rank', place, 'roblox_id', roblox_id, 'name', name, 'title', title,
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

-- ================================================================ game: track and tycoon completion
create or replace function game_track(p_roblox bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p.role = 'student' and p.tier = 'AS'
     and today_local() - (p.created_at at time zone 'Indian/Mauritius')::date >= econ_int('as_milestone_days') then
    perform grant_milestone(p.id, 'as_year');
  end if;
  return jsonb_build_object('linked', true) || track_info(p.id);
end $$;

create or replace function game_tycoon_complete(p_roblox bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare p profiles%rowtype; fresh boolean;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  fresh := grant_milestone(p.id, 'tycoon_complete');
  return jsonb_build_object('ok', true, 'linked', true, 'new', fresh, 'title', 'Academy Architect',
    'items', (select jsonb_agg(jsonb_build_object('kind', kind, 'code', code, 'name', name) order by sort)
              from shop_items where reward_only and data ->> 'milestone' = 'tycoon_complete'),
    'granted_at', (select granted_at from profile_milestones where user_id = p.id and key = 'tycoon_complete'));
end $$;

-- ================================================================ monthly vote for new shop items
create table if not exists shop_vote_items (
  month date not null,                         -- the month the vote runs (1st of the month, Mauritius time)
  item_id uuid not null references shop_items(id) on delete cascade,
  primary key (month, item_id)
);
create table if not exists shop_votes (
  month date not null,
  user_id uuid not null references profiles(id) on delete cascade,
  item_id uuid not null,
  voted_at timestamptz not null default now(),
  primary key (month, user_id),
  foreign key (month, item_id) references shop_vote_items(month, item_id) on delete cascade
);
create table if not exists shop_vote_results (
  month date primary key,
  item_id uuid references shop_items(id) on delete set null,   -- null: nobody voted
  votes int not null default 0,
  released_at timestamptz not null default now()
);
alter table shop_vote_items enable row level security;
alter table shop_votes enable row level security;
alter table shop_vote_results enable row level security;
drop policy if exists shop_vote_items_select on shop_vote_items;
create policy shop_vote_items_select on shop_vote_items for select using (is_approved());
drop policy if exists shop_votes_select on shop_votes;
create policy shop_votes_select on shop_votes for select using (user_id = auth.uid() or is_tutor());
drop policy if exists shop_vote_results_select on shop_vote_results;
create policy shop_vote_results_select on shop_vote_results for select using (is_approved());
revoke all on shop_vote_items, shop_votes, shop_vote_results from anon, authenticated;
grant select on shop_vote_items, shop_votes, shop_vote_results to authenticated;
grant all on shop_vote_items, shop_votes, shop_vote_results to service_role;

create or replace function month_local() returns date language sql stable as $$
  select date_trunc('month', today_local())::date;
$$;

-- a student votes (or changes their vote) for one of this month's items
create or replace function shop_vote(p_item uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare m date := month_local();
begin
  if not is_approved() or not exists (select 1 from profiles where id = auth.uid() and role = 'student') then
    raise exception 'only students vote';
  end if;
  if not exists (select 1 from shop_vote_items where month = m and item_id = p_item) then
    raise exception 'that item isn''t in this month''s vote';
  end if;
  insert into shop_votes(month, user_id, item_id) values (m, auth.uid(), p_item)
  on conflict (month, user_id) do update set item_id = excluded.item_id, voted_at = now()
  where shop_votes.month = m and shop_votes.user_id = auth.uid();
  return jsonb_build_object('month', m, 'item_id', p_item);
end $$;

-- this month's vote for the shop page: the items, their votes, my vote, and last month's winner
create or replace function shop_vote_state() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare m date := month_local();
begin
  if not is_approved() then raise exception 'not approved'; end if;
  return jsonb_build_object('month', m, 'ends_at', (m + interval '1 month')::date,
    'my_vote', (select item_id from shop_votes where month = m and user_id = auth.uid()),
    'items', coalesce((select jsonb_agg(jsonb_build_object('id', s.id, 'code', s.code, 'kind', s.kind, 'name', s.name,
        'description', s.description, 'rarity', s.rarity, 'price', s.price,
        'votes', (select count(*) from shop_votes v where v.month = m and v.item_id = s.id)) order by s.sort, s.name)
      from shop_vote_items c join shop_items s on s.id = c.item_id where c.month = m), '[]'::jsonb),
    'last_winner', (select jsonb_build_object('month', r.month, 'name', s.name, 'votes', r.votes)
      from shop_vote_results r join shop_items s on s.id = r.item_id order by r.month desc limit 1));
end $$;

-- after a month ends: its most-voted item goes into the shop (ties: the cheaper, then the first by name). Idempotent.
create or replace function shop_vote_tick() returns int
language plpgsql security definer set search_path = public as $$
declare m date; win record; n int := 0;
begin
  for m in select distinct month from shop_vote_items c
           where month < month_local() and not exists (select 1 from shop_vote_results r where r.month = c.month) order by 1 loop
    select s.id, s.name, count(v.user_id)::int as votes into win
    from shop_vote_items c join shop_items s on s.id = c.item_id left join shop_votes v on v.month = c.month and v.item_id = c.item_id
    where c.month = m group by s.id, s.name, s.price order by count(v.user_id) desc, s.price, s.name limit 1;
    if win.votes = 0 then
      insert into shop_vote_results(month, item_id, votes) values (m, null, 0) on conflict do nothing;
      continue;
    end if;
    insert into shop_vote_results(month, item_id, votes) values (m, win.id, win.votes) on conflict do nothing;
    if not found then continue; end if;
    update shop_items set active = true where id = win.id;
    perform notify(p.id, '🛍️ New in the shop', win.name || ' won the vote and is in the shop now.', '/shop')
    from profiles p where p.status = 'approved' and p.role = 'student';
    n := n + 1;
  end loop;
  return n;
end $$;

create or replace function game_api_version() returns int language sql immutable as $$ select 5 $$;

-- ================================================================ who may call what
do $$ declare f text; begin
  foreach f in array array['grant_milestone(uuid,text)', 'track_info(uuid)', 'track_tick()', 'weekly_study_xp(uuid)', 'board_table(text)',
                           'game_leaderboard(text,integer,bigint)', 'game_track(bigint)', 'game_tycoon_complete(bigint)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  foreach f in array array['shop_vote(uuid)', 'shop_vote_state()', 'shop_vote_tick()'] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
