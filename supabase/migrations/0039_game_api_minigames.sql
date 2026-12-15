-- Vercel API for Roblox (phase 3), database side. Safe to run twice.
--   The game server (Roblox, through /api/game and a shared secret) is the only caller of everything here.
--   Mini-games pay study tokens, never coins: everyone who can win puts a 5-token entry into the pot, the winners share
--   the pot, at most 10 (1v1), 15 (team) or 20 (free-for-all) tokens a game and 30 a day. No entry and no tokens after
--   3 games a day against the same opponent. Never boosted. A game that never finishes is refunded.
--   Roblox match results (game_record) now pay XP only: coins come from converting tokens, under the weekly cap.

-- ================================================================ rules (change a value to retune)
insert into economy_rules(key, value, note) values
  ('minigame_entry', 5, 'Study tokens to enter a Roblox mini-game, only taken when the game can pay you (0 switches mini-game tokens off)'),
  ('minigame_cap_1v1', 10, 'Most one 1v1 mini-game can pay a winner (the pot of 2 entries)'),
  ('minigame_cap_team', 15, 'Most one team mini-game can pay a winner'),
  ('minigame_cap_ffa', 20, 'Most one free-for-all mini-game can pay a winner'),
  ('minigame_cap_daily', 30, 'Most tokens a student can win from mini-games in a day'),
  ('minigame_repeat_limit', 3, 'Games a day against the same opponent that can pay; after that: no entry, no tokens'),
  ('minigame_expire_minutes', 120, 'A mini-game that never finished is cancelled and refunded after this many minutes')
on conflict (key) do nothing;

-- the ledger learns three mini-game sources (entries out, prizes and refunds in)
alter table token_ledger drop constraint if exists token_ledger_source_check;
alter table token_ledger add constraint token_ledger_source_check check (
  (source in ('homework', 'class', 'quiz', 'streak', 'battle') and amount >= 0)
  or (source in ('tutor_grant', 'minigame_win', 'minigame_refund') and amount > 0)
  or (source in ('tutor_remove', 'convert', 'minigame_entry') and amount < 0));

-- ================================================================ mini-game matches
create table if not exists minigame_matches (
  match_id text primary key check (char_length(match_id) between 4 and 80),   -- made by the game server, used once
  mode text not null check (mode in ('1v1', 'team', 'ffa')),
  status text not null default 'open' check (status in ('open', 'finished', 'cancelled')),
  entry int not null,                        -- the entry fee when it started
  pot int not null default 0,                -- tokens paid in
  created_at timestamptz not null default now(),
  ended_at timestamptz
);
create index if not exists minigame_matches_open on minigame_matches(created_at) where status = 'open';

create table if not exists minigame_players (
  match_id text not null references minigame_matches(match_id) on delete cascade,
  roblox_id bigint not null,
  user_id uuid references profiles(id) on delete set null,   -- null = not linked: plays for nothing
  team int not null,                         -- free-for-all: everyone is their own team
  paid int not null default 0,               -- entry paid; 0 = playing for nothing (reason says why)
  reason text,                               -- not_linked, not_student, free_game, daily_cap, repeat_opponent, no_tokens
  won boolean,
  payout int not null default 0,
  refund int not null default 0,
  primary key (match_id, roblox_id)
);
create index if not exists minigame_players_roblox on minigame_players(roblox_id);
create index if not exists minigame_players_user on minigame_players(user_id);

alter table minigame_matches enable row level security;
alter table minigame_players enable row level security;
drop policy if exists minigame_players_select on minigame_players;
create policy minigame_players_select on minigame_players for select using (user_id = auth.uid() or is_tutor());
drop policy if exists minigame_matches_select on minigame_matches;
create policy minigame_matches_select on minigame_matches for select using (
  is_tutor() or exists (select 1 from minigame_players p where p.match_id = minigame_matches.match_id and p.user_id = auth.uid()));
revoke all on minigame_matches, minigame_players from anon, authenticated;
grant select on minigame_matches, minigame_players to authenticated;
grant all on minigame_matches, minigame_players to service_role;

-- ================================================================ helpers
-- prizes won today (refunds don't count)
create or replace function minigame_won_today(p_user uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce(sum(amount), 0)::int from token_ledger
  where user_id = p_user and source = 'minigame_win' and created_at >= local_day_start();
$$;

-- everything the game needs to show about one match
create or replace function minigame_state(p_match text) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('match_id', m.match_id, 'mode', m.mode, 'status', m.status, 'entry', m.entry, 'pot', m.pot,
    'players', coalesce((select jsonb_agg(jsonb_build_object(
        'roblox_id', p.roblox_id, 'linked', p.user_id is not null, 'team', p.team, 'for_tokens', p.paid > 0,
        'paid', p.paid, 'reason', p.reason, 'won', p.won, 'payout', p.payout, 'refund', p.refund,
        'tokens', case when p.user_id is not null then token_balance(p.user_id) end) order by p.team, p.roblox_id)
      from minigame_players p where p.match_id = m.match_id), '[]'::jsonb))
  from minigame_matches m where m.match_id = p_match;
$$;

-- give every entry back and close the match (draws, cancelled and abandoned games)
create or replace function minigame_close(p_match text, p_status text) returns void
language plpgsql security definer set search_path = public as $$
declare r record;
begin
  for r in select * from minigame_players where match_id = p_match and paid > 0 and refund = 0 and user_id is not null loop
    insert into token_ledger(user_id, request_id, source, amount, requested, base, ref)
    values (r.user_id, 'mg-refund:' || p_match, 'minigame_refund', r.paid, r.paid, r.paid, p_match)
    on conflict (user_id, request_id) do nothing;
    update minigame_players set refund = r.paid where match_id = p_match and roblox_id = r.roblox_id;
  end loop;
  update minigame_matches set status = p_status, ended_at = now() where match_id = p_match and status = 'open';
end $$;

-- games the server never finished (a crash, a shutdown) are refunded after minigame_expire_minutes
create or replace function minigame_expire() returns int
language plpgsql security definer set search_path = public as $$
declare r record; n int := 0;
begin
  for r in select match_id from minigame_matches
           where status = 'open' and created_at < now() - make_interval(mins => econ_int('minigame_expire_minutes'))
           for update skip locked loop
    perform minigame_close(r.match_id, 'cancelled');
    n := n + 1;
  end loop;
  return n;
end $$;

-- ================================================================ the three calls a mini-game makes
-- 1) start: p_players = [{"roblox_id": 123, "team": 1}, ...] (team only for mode 'team'). Takes the entry from every
--    player who can win something; the others play for nothing, with a reason. Same match_id again = no change.
create or replace function minigame_start(p_match text, p_mode text, p_players jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  v_entry int := econ_int('minigame_entry'); v_limit int := econ_int('minigame_repeat_limit');
  v_daily int := econ_int('minigame_cap_daily'); day0 timestamptz := local_day_start();
  r record; why text; n int; sides int;
begin
  if p_match is null or char_length(p_match) not between 4 and 80 then raise exception 'bad match id'; end if;
  if p_mode is null or p_mode not in ('1v1', 'team', 'ffa') then raise exception 'mode must be 1v1, team or ffa'; end if;
  if jsonb_typeof(p_players) is distinct from 'array' or jsonb_array_length(p_players) not between 2 and 16 then
    raise exception 'a mini-game needs 2 to 16 players';
  end if;
  perform minigame_expire();
  insert into minigame_matches(match_id, mode, entry) values (p_match, p_mode, v_entry) on conflict do nothing;
  if not found then return jsonb_build_object('ok', true, 'duplicate', true) || minigame_state(p_match); end if;

  insert into minigame_players(match_id, roblox_id, user_id, team)
  select p_match, x.rid, (select id from profiles where game_roblox_id = x.rid and status = 'approved'),
         case when p_mode = 'team' then x.team else x.n::int end
  from (select distinct on (y.rid) y.rid, y.team, y.n from (
          select (e->>'roblox_id')::bigint as rid, coalesce((e->>'team')::int, 0) as team, t.n
          from jsonb_array_elements(p_players) with ordinality as t(e, n)) y
        order by y.rid, y.n) x;
  select count(*), count(distinct team) into n, sides from minigame_players where match_id = p_match;
  if sides < 2 or (p_mode = '1v1' and n <> 2) then
    raise exception 'a mini-game needs two sides (1v1: exactly two players)';
  end if;

  -- lock every linked player in id order, so two games starting at once can't both spend the same tokens
  perform 1 from profiles where id in (select user_id from minigame_players where match_id = p_match) order by id for update;
  for r in select * from minigame_players where match_id = p_match order by roblox_id loop
    why := null;
    if r.user_id is null then why := 'not_linked';
    elsif (select role from profiles where id = r.user_id) <> 'student' then why := 'not_student';
    elsif v_entry <= 0 then why := 'free_game';
    elsif minigame_won_today(r.user_id) + v_entry > v_daily then why := 'daily_cap';
    elsif not exists (                                   -- someone on the other side they haven't played 3 times today
      select 1 from minigame_players o
      where o.match_id = p_match and o.team <> r.team
        and (select count(*) from minigame_players a
             join minigame_players b on b.match_id = a.match_id and b.team <> a.team
             join minigame_matches mm on mm.match_id = a.match_id
             where a.roblox_id = r.roblox_id and b.roblox_id = o.roblox_id and a.match_id <> p_match
               and mm.status <> 'cancelled' and mm.created_at >= day0) < v_limit) then why := 'repeat_opponent';
    elsif token_balance(r.user_id) < v_entry then why := 'no_tokens';
    end if;
    if why is null then
      insert into token_ledger(user_id, request_id, source, amount, requested, base, ref)
      values (r.user_id, 'mg-entry:' || p_match, 'minigame_entry', -v_entry, -v_entry, -v_entry, p_match);
      update minigame_players set paid = v_entry where match_id = p_match and roblox_id = r.roblox_id;
    else
      update minigame_players set reason = why where match_id = p_match and roblox_id = r.roblox_id;
    end if;
  end loop;
  update minigame_matches set pot = (select coalesce(sum(paid), 0) from minigame_players where match_id = p_match)
  where match_id = p_match;
  return jsonb_build_object('ok', true) || minigame_state(p_match);
end $$;

-- 2) finish: p_winners = [roblox_id, ...] (the whole winning team in a team game; [] = a draw, everyone refunded).
--    The winners who paid share the pot, each at most the mode's cap and what's left of today's 30; a winner always
--    gets at least their own entry back. Prizes are never boosted. Same match again = no change.
create or replace function minigame_finish(p_match text, p_winners jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare m minigame_matches%rowtype; v_daily int := econ_int('minigame_cap_daily'); v_cap int;
        wins bigint[]; n int; share int; room int; amt int; r record;
begin
  if jsonb_typeof(p_winners) is distinct from 'array' then raise exception 'winners must be a list of roblox ids'; end if;
  select * into m from minigame_matches where match_id = p_match for update;
  if not found then return jsonb_build_object('ok', false, 'error', 'unknown_match'); end if;
  if m.status <> 'open' then return jsonb_build_object('ok', true, 'duplicate', true) || minigame_state(p_match); end if;
  select coalesce(array_agg(distinct t.v::bigint), '{}') into wins from jsonb_array_elements_text(p_winners) as t(v);
  if exists (select 1 from unnest(wins) w where not exists (
               select 1 from minigame_players where match_id = p_match and roblox_id = w)) then
    return jsonb_build_object('ok', false, 'error', 'winner_not_in_match');
  end if;
  update minigame_players set won = (roblox_id = any(wins)) where match_id = p_match;
  if cardinality(wins) = 0 then
    perform minigame_close(p_match, 'finished');
    return jsonb_build_object('ok', true, 'draw', true) || minigame_state(p_match);
  end if;

  v_cap := econ_int('minigame_cap_' || m.mode);
  select count(*) into n from minigame_players where match_id = p_match and won and paid > 0 and user_id is not null;
  share := case when n > 0 then m.pot / n else 0 end;     -- what doesn't divide evenly (or goes over a cap) is gone
  perform 1 from profiles where id in (select user_id from minigame_players where match_id = p_match and won and paid > 0)
    order by id for update;
  for r in select * from minigame_players where match_id = p_match and won and paid > 0 and user_id is not null
           order by roblox_id loop
    room := greatest(0, v_daily - minigame_won_today(r.user_id));
    amt := least(share, v_cap, greatest(room, least(share, r.paid)));
    if amt > 0 then
      insert into token_ledger(user_id, request_id, source, amount, requested, base, ref)
      values (r.user_id, 'mg-win:' || p_match, 'minigame_win', amt, share, share, p_match)
      on conflict (user_id, request_id) do nothing;
    end if;
    update minigame_players set payout = amt where match_id = p_match and roblox_id = r.roblox_id;
  end loop;
  update minigame_matches set status = 'finished', ended_at = now() where match_id = p_match;
  return jsonb_build_object('ok', true) || minigame_state(p_match);
end $$;

-- 3) cancel: the game was abandoned before it finished. Every entry comes back.
create or replace function minigame_cancel(p_match text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare m minigame_matches%rowtype;
begin
  select * into m from minigame_matches where match_id = p_match for update;
  if not found then return jsonb_build_object('ok', false, 'error', 'unknown_match'); end if;
  if m.status <> 'open' then return jsonb_build_object('ok', true, 'duplicate', true) || minigame_state(p_match); end if;
  perform minigame_close(p_match, 'cancelled');
  return jsonb_build_object('ok', true) || minigame_state(p_match);
end $$;

-- ================================================================ wallet and profile for the game
create or replace function game_wallet(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object(
    'linked', true, 'tokens', token_balance(p.id), 'coins', p.coins,
    'today', jsonb_build_object(
      'tokens', (select coalesce(sum(amount), 0) from token_ledger
                 where user_id = p.id and source in ('quiz', 'streak', 'battle') and created_at >= local_day_start()),
      'cap', econ_int('cap_tokens_daily')),
    'week', jsonb_build_object('coins', weekly_capped_coins(p.id), 'cap', econ_int('cap_coins_weekly')),
    'minigames', jsonb_build_object(
      'entry', econ_int('minigame_entry'), 'won_today', minigame_won_today(p.id), 'daily_cap', econ_int('minigame_cap_daily'),
      'max_per_game', jsonb_build_object('1v1', econ_int('minigame_cap_1v1'), 'team', econ_int('minigame_cap_team'),
                                         'ffa', econ_int('minigame_cap_ffa')),
      'repeat_limit', econ_int('minigame_repeat_limit')));
end $$;

-- game_profile (from 0036) plus tokens, weeks enrolled (tycoon stages) and Scholar. Everything else is unchanged.
create or replace function game_profile(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object(
    'linked', true, 'name', p.display_name, 'role', p.role, 'tier', p.tier, 'subjects', to_jsonb(p.subjects),
    'xp', p.xp, 'level', level_from_xp(p.xp), 'prestige', coalesce(p.prestige, 0), 'xp_boost', 1 + 0.15 * coalesce(p.prestige, 0),
    'coins', p.coins, 'streak', p.streak, 'title', p.title, 'name_style', p.name_style, 'frame', p.frame,
    'today', game_today(p.id),
    'tokens', token_balance(p.id),
    'weeks_enrolled', greatest(0, (today_local() - (p.created_at at time zone 'Indian/Mauritius')::date) / 7),
    'scholar', coalesce((scholar_status(p.id)->>'scholar')::boolean, false));
end $$;

-- game_record (from 0036): the same, except a match no longer pays coins (wins pay study tokens through mini-games).
-- Every right answer still earns 5 XP and a win +20 XP, times the prestige boost, under the tutor's daily XP cap.
create or replace function game_record(p_roblox bigint, p_match text, p_mode text, p_won boolean, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  p profiles%rowtype; a jsonb; qid uuid; ch int; ok boolean; v_key int;
  n_right int := 0; n_wrong int := 0; base_xp int; mult numeric; today jsonb; xp_left int; res jsonb;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_match is null or char_length(p_match) not between 4 and 80 then raise exception 'bad match id'; end if;
  if p_mode is null or char_length(p_mode) not between 1 and 30 then raise exception 'bad mode'; end if;
  if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) > 30 then raise exception 'bad answers'; end if;
  insert into game_matches(user_id, match_id, mode, won) values (p.id, p_match, p_mode, p_won) on conflict do nothing;
  if not found then return jsonb_build_object('linked', true, 'duplicate', true); end if;

  for a in select * from jsonb_array_elements(p_answers) loop
    begin qid := (a->>'question_id')::uuid; exception when others then continue; end;
    ch := nullif(a->>'choice', '')::int;
    select k.correct into v_key from question_keys k where k.question_id = qid;
    if not found then continue; end if;
    ok := ch is not null and ch = v_key;
    insert into game_answers(user_id, question_id, match_id, mode, choice, correct, ms)
    values (p.id, qid, p_match, p_mode, ch, ok, least(greatest(nullif(a->>'ms', '')::int, 0), 600000))
    on conflict do nothing;
    if not found then continue; end if;
    if ok then n_right := n_right + 1;
    elsif ch is not null then n_wrong := n_wrong + 1; perform deck_add_mistake(p.id, qid);
    end if;
  end loop;

  base_xp := n_right * 5 + case when p_won then 20 else 0 end;
  mult := 1 + 0.15 * coalesce(p.prestige, 0);
  today := game_today(p.id);
  xp_left := greatest(0, (today->>'xp_cap')::int - (today->>'xp_used')::int);
  base_xp := least(base_xp, floor(xp_left / mult)::int);   -- after the prestige boost it still fits under the cap
  res := award_xp(p.id, base_xp, 'game', p_mode || ':' || p_match, null, 0, false);
  update game_matches gm set xp = coalesce((res->>'xp')::int, 0), coins = 0 where gm.user_id = p.id and gm.match_id = p_match;
  return jsonb_build_object('linked', true, 'right', n_right, 'wrong', n_wrong, 'xp', coalesce((res->>'xp')::int, 0), 'coins', 0,
                            'leveled_up', coalesce((res->>'leveled_up')::boolean, false), 'capped', xp_left <= 0,
                            'today', game_today(p.id));
end $$;

-- which version of the game API the database is ready for (the API's "ping" reports it)
create or replace function game_api_version() returns int language sql immutable as $$ select 2 $$;

-- ================================================================ only the game server (service_role) may call these
do $$ declare f text; begin
  foreach f in array array['minigame_won_today(uuid)', 'minigame_state(text)', 'minigame_close(text,text)', 'minigame_expire()',
                           'minigame_start(text,text,jsonb)', 'minigame_finish(text,jsonb)', 'minigame_cancel(text)',
                           'game_wallet(bigint)', 'game_profile(bigint)', 'game_record(bigint,text,text,boolean,jsonb)',
                           'game_api_version()'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
