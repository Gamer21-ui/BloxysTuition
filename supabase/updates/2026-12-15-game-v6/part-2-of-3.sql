-- game-v6 (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 3: run the parts in order.

-- ================================================================ quiz_answers
-- p_answers = [{"question_id": "...", "choice": 2, "ms": 3100}, ...] (choice null = no answer in time). p_game names
-- the mini-game for the mistakes page ("quiz_battle" -> "Roblox Quiz battle"); optional.
create or replace function game_quiz_answers(p_roblox bigint, p_match text, p_answers jsonb, p_game text default null) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  p profiles%rowtype; a jsonb; qid uuid; ch int; v_ms int; key_correct int; ok boolean; v_mode text;
  n_right int := 0; n_wrong int := 0; n_ignored int := 0; n_new int := 0; want int; base_xp int; mult numeric;
  today jsonb; xp_left int; res jsonb;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_match is null or char_length(p_match) not between 4 and 80 then raise exception 'bad match id'; end if;
  if p_game is not null and p_game !~ '^[a-z0-9_]{1,30}$' then raise exception 'bad game name'; end if;
  if jsonb_typeof(coalesce(p_answers, '[]')) <> 'array' or jsonb_array_length(coalesce(p_answers, '[]')) > 60 then
    raise exception 'answers must be a list of at most 60';
  end if;
  v_mode := replace(coalesce(p_game, 'mini_game'), '_', '-');
  perform 1 from profiles where id = p.id for update;          -- one call at a time per student (the daily cap)
  insert into game_matches(user_id, match_id, mode, won) values (p.id, p_match, v_mode, null) on conflict do nothing;
  for a in select * from jsonb_array_elements(coalesce(p_answers, '[]')) loop
    begin
      qid := (a ->> 'question_id')::uuid;
      ch := round((a ->> 'choice')::numeric)::int;
      v_ms := case when a ->> 'ms' is null then null else least(greatest(round((a ->> 'ms')::numeric), 0), 600000)::int end;
    exception when others then raise exception 'bad answer: %', a;
    end;
    -- the tutor's own revision question for this student, still open: answered now (no answer in time = it comes again)
    select r.correct into key_correct from revision_questions r where r.id = qid and r.student_id = p.id and r.answered_at is null;
    if found then
      if ch is null then n_ignored := n_ignored + 1; continue; end if;
      ok := ch = key_correct;
      update revision_questions set answered_at = now(), choice = ch, is_right = ok where id = qid and answered_at is null;
      n_new := n_new + 1;
      if ok then n_right := n_right + 1; else n_wrong := n_wrong + 1; end if;
      continue;
    end if;
    -- a question from the bank: counts once per match
    select k.correct into key_correct from question_keys k where k.question_id = qid;
    if not found then n_ignored := n_ignored + 1; continue; end if;
    ok := ch is not null and ch = key_correct;
    insert into game_answers(user_id, question_id, match_id, mode, choice, correct, ms)
    values (p.id, qid, p_match, v_mode, ch, ok, v_ms) on conflict do nothing;
    if not found then n_ignored := n_ignored + 1; continue; end if;
    n_new := n_new + 1;
    if ok then n_right := n_right + 1;
    elsif ch is not null then n_wrong := n_wrong + 1; perform deck_add_mistake(p.id, qid);
    end if;
  end loop;
  -- XP for right answers, times the prestige boost, under the tutor's daily game XP cap (like game_record)
  want := n_right * greatest(0, econ_int('game_quiz_xp_per_right'));
  mult := 1 + 0.15 * coalesce(p.prestige, 0);
  today := game_today(p.id);
  xp_left := greatest(0, (today ->> 'xp_cap')::int - (today ->> 'xp_used')::int);
  base_xp := least(want, floor(xp_left / mult)::int);
  res := award_xp(p.id, base_xp, 'game', v_mode || ':' || p_match, null, 0, false);
  update game_matches gm set xp = gm.xp + coalesce((res ->> 'xp')::int, 0) where gm.user_id = p.id and gm.match_id = p_match;
  return jsonb_build_object('ok', true, 'linked', true, 'match_id', p_match, 'right', n_right, 'wrong', n_wrong, 'ignored', n_ignored,
    'duplicate', n_new = 0 and jsonb_array_length(coalesce(p_answers, '[]')) > 0,
    'xp', coalesce((res ->> 'xp')::int, 0), 'capped', base_xp < want, 'today', game_today(p.id));
end $$;

-- ================================================================ duel_result
create table if not exists game_duels (
  match_id text primary key check (char_length(match_id) between 4 and 80),
  winner_roblox bigint,                                          -- null: a draw
  created_at timestamptz not null default now()
);

create table if not exists game_duel_players (
  match_id text not null references game_duels(match_id) on delete cascade,
  roblox_id bigint not null,
  user_id uuid references profiles(id) on delete set null,      -- null: not linked to a student
  opponent_roblox bigint not null,
  right_answers int not null default 0 check (right_answers between 0 and 100),
  health_left numeric check (health_left >= 0),
  result text not null check (result in ('win', 'loss', 'draw')),
  counted boolean not null default false,                       -- within the daily limits: XP and the battle-wins board
  xp int not null default 0,
  created_at timestamptz not null default now(),
  primary key (match_id, roblox_id)
);

create index if not exists game_duel_players_user on game_duel_players(user_id, created_at desc);

alter table game_duels enable row level security;

alter table game_duel_players enable row level security;

drop policy if exists game_duels_select on game_duels;

create policy game_duels_select on game_duels for select using (is_tutor());

drop policy if exists game_duel_players_select on game_duel_players;

create policy game_duel_players_select on game_duel_players for select using (user_id = auth.uid() or is_tutor());

revoke all on game_duels, game_duel_players from anon, authenticated;

grant select on game_duels, game_duel_players to authenticated;

grant all on game_duels, game_duel_players to service_role;

-- p_players = [{"roblox_id": 1, "right": 4, "health_left": 60, "won": true}, {"roblox_id": 2, ...}] (won false for both = draw)
create or replace function game_duel_result(p_match text, p_players jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  ids bigint[] := '{}'; rights int[] := '{}'; healths numeric[] := '{}'; wins boolean[] := '{}'; e jsonb; i int; v_winner bigint;
  pr profiles%rowtype; v_user uuid; v_result text; v_counted boolean; v_xp int; base int; mult numeric; today jsonb; xp_left int;
  res jsonb; v_out jsonb := '[]'::jsonb;
begin
  if p_match is null or char_length(p_match) not between 4 and 80 then raise exception 'bad match id'; end if;
  if jsonb_typeof(p_players) <> 'array' or jsonb_array_length(p_players) <> 2 then raise exception 'a duel has exactly 2 players'; end if;
  for e in select * from jsonb_array_elements(p_players) loop
    begin
      ids := ids || (e ->> 'roblox_id')::bigint;
      rights := rights || least(greatest(coalesce(round((e ->> 'right')::numeric), 0), 0), 100)::int;
      healths := healths || case when e ->> 'health_left' is null then null else greatest((e ->> 'health_left')::numeric, 0) end;
      wins := wins || coalesce((e ->> 'won')::boolean, false);
    exception when others then raise exception 'bad player: %', e;
    end;
  end loop;
  if ids[1] is null or ids[2] is null or ids[1] <= 0 or ids[2] <= 0 then raise exception 'each player needs a roblox_id'; end if;
  if ids[1] = ids[2] then raise exception 'a duel needs two different players'; end if;
  if wins[1] and wins[2] then raise exception 'only one player can win a duel'; end if;

  -- the same match twice: what was recorded the first time
  if exists (select 1 from game_duels where match_id = p_match) then
    return jsonb_build_object('ok', true, 'duplicate', true, 'match_id', p_match, 'players',
      (select jsonb_agg(jsonb_build_object('roblox_id', g.roblox_id, 'linked', g.user_id is not null, 'result', g.result,
                                           'counted', g.counted, 'xp', g.xp) order by array_position(ids, g.roblox_id))
       from game_duel_players g where g.match_id = p_match));
  end if;
  -- nobody linked: nothing to record
  if not exists (select 1 from profiles where game_roblox_id = any(ids) and status = 'approved') then
    return jsonb_build_object('ok', true, 'duplicate', false, 'match_id', p_match, 'players', jsonb_build_array(
      jsonb_build_object('roblox_id', ids[1], 'linked', false, 'result', case when wins[1] then 'win' when wins[2] then 'loss' else 'draw' end, 'counted', false, 'xp', 0),
      jsonb_build_object('roblox_id', ids[2], 'linked', false, 'result', case when wins[2] then 'win' when wins[1] then 'loss' else 'draw' end, 'counted', false, 'xp', 0)));
  end if;
  v_winner := case when wins[1] then ids[1] when wins[2] then ids[2] end;
  insert into game_duels(match_id, winner_roblox) values (p_match, v_winner) on conflict do nothing;
  if not found then return game_duel_result(p_match, p_players); end if;   -- recorded a moment ago by a retry

  for i in 1..2 loop
    v_result := case when v_winner is null then 'draw' when v_winner = ids[i] then 'win' else 'loss' end;
    v_user := null; v_counted := false; v_xp := 0;
    select * into pr from profiles where game_roblox_id = ids[i] and status = 'approved';
    if found then
      v_user := pr.id;
      perform 1 from profiles where id = pr.id for update;
      v_counted := (select count(*) from game_duel_players g
                    where g.user_id = pr.id and g.counted and g.created_at >= local_day_start()) < econ_int('game_duel_daily')
               and (select count(*) from game_duel_players g
                    where g.user_id = pr.id and g.counted and g.opponent_roblox = ids[3 - i] and g.created_at >= local_day_start())
                   < econ_int('game_duel_per_opponent');
      if v_counted then
        base := greatest(0, case v_result when 'win' then econ_int('game_duel_win_xp') when 'draw' then econ_int('game_duel_draw_xp') else 0 end);
        mult := 1 + 0.15 * coalesce(pr.prestige, 0);
        today := game_today(pr.id);
        xp_left := greatest(0, (today ->> 'xp_cap')::int - (today ->> 'xp_used')::int);
        res := award_xp(pr.id, least(base, floor(xp_left / mult)::int), 'game', 'duel:' || p_match, null, 0, false);
        v_xp := coalesce((res ->> 'xp')::int, 0);
      end if;
    end if;
    insert into game_duel_players(match_id, roblox_id, user_id, opponent_roblox, right_answers, health_left, result, counted, xp)
    values (p_match, ids[i], v_user, ids[3 - i], rights[i], healths[i], v_result, v_counted, v_xp);
    v_out := v_out || jsonb_build_object('roblox_id', ids[i], 'linked', v_user is not null, 'result', v_result, 'counted', v_counted, 'xp', v_xp);
  end loop;
  return jsonb_build_object('ok', true, 'duplicate', false, 'match_id', p_match, 'players', v_out);
end $$;

-- get_leaderboard (0044) with counted Roblox Duel Arena wins on the battle-wins board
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
                             + (select count(*) from game_duel_players g where g.user_id = p.id and g.counted and g.result = 'win')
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

-- ================================================================ notes for the game's book
create table if not exists study_notes (
  id uuid primary key default gen_random_uuid(),
  student_id uuid references profiles(id) on delete cascade,    -- whose book; null = shared with everyone taking course_id
  course_id uuid references courses(id) on delete cascade,
  topic text check (topic is null or char_length(topic) between 1 and 40),
  body text not null check (char_length(body) between 1 and 140),
  from_tutor boolean not null default false,
  created_by uuid references profiles(id) on delete set null,
  created_at timestamptz not null default now(),
  check (student_id is not null or (from_tutor and course_id is not null))
);

create index if not exists study_notes_student on study_notes(student_id, created_at desc);

create index if not exists study_notes_course on study_notes(course_id) where student_id is null;

alter table study_notes enable row level security;

drop policy if exists study_notes_select on study_notes;

create policy study_notes_select on study_notes for select using (student_id = auth.uid() or is_tutor());

revoke all on study_notes from anon, authenticated;

grant select on study_notes to authenticated;

grant all on study_notes to service_role;

-- a note's text: one line, trimmed, at most p_max characters, no links or @names (it shows in the Roblox game)
create or replace function note_text(p text, p_max int default 140) returns text language plpgsql immutable as $$
declare t text := btrim(regexp_replace(coalesce(p, ''), '\s+', ' ', 'g'));
begin
  if t = '' then raise exception 'write the note first'; end if;
  if char_length(t) > p_max then raise exception 'keep it to % characters', p_max; end if;
  if t ~* '(https?:|www\.|@[a-z0-9_]|\m[a-z0-9-]+\.(com|net|org|io|gg|me|ly|co|app|dev|xyz|info|tv|link|site|online|top|ru|uk|mu|be|to)\M)' then
    raise exception 'no links or @names in notes: they show in the Roblox game';
  end if;
  return t;
end $$;

-- the notes in a student's book: their own, the tutor's for them, and the tutor's for courses they take
create or replace function notes_for(p_user uuid) returns table(id uuid, topic text, body text, from_tutor boolean, course_id uuid,
  course text, shared boolean, created_at timestamptz)
language sql stable security definer set search_path = public as $$
  select n.id, n.topic, n.body, n.from_tutor, n.course_id, c.title, n.student_id is null, n.created_at
  from study_notes n left join courses c on c.id = n.course_id
  where n.student_id = p_user
     or (n.student_id is null and c.active and exists (
           select 1 from profiles p where p.id = p_user and p.role = 'student' and c.tier = p.tier
             and (p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects))))
  order by n.created_at desc;
$$;

-- the signed-in student's book (/me)
create or replace function my_notes() returns table(id uuid, topic text, body text, from_tutor boolean, course_id uuid,
  course text, shared boolean, created_at timestamptz)
language sql stable security definer set search_path = public as $$
  select * from notes_for(auth.uid()) n where is_approved() order by n.created_at desc limit 200;
$$;
