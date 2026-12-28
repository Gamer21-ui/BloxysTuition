-- 0051: Curtin study section (Fun's own BSc IT, Years 1 to 3). Private: only the tutor account (Fun) can
-- read or write any curtin_ row, and tuition students never see the pages.
--
-- Tables
--   catalogue (same for everyone, seeded here): curtin_units, curtin_requisites, curtin_plan_sessions,
--     curtin_problems, curtin_problem_keys (answers, nobody can read them through the API), curtin_milestones
--   per user (keyed by user_id): curtin_settings, curtin_unit_state, curtin_session_done,
--     curtin_problem_progress, curtin_milestone_done, curtin_xp_events, curtin_days
--
-- Anti-cheat (the browser is never trusted):
--   * curtin XP lives only in curtin_xp_events, which nobody can write through the API. Every row comes from
--     curtin_award(), called inside the SECURITY DEFINER functions below, never from the browser.
--   * unique (user_id, kind, ref) on curtin_xp_events: the same session, problem or milestone pays once.
--   * sessions can't be ticked before their day; the plan start date locks once a session is ticked.
--   * answers are checked in the database against curtin_problem_keys (no select grant, RLS with no policy).
--     Wrong tries and hints lower the XP, at most 6 tries per problem a day.
--   * hints are recorded before they are shown (the page asks the database first), so "no hints" XP is real.
--   * build problems (write a program) need a written note; at most 4 a day. Milestones need a link and a note,
--     go in order, at most 2 a day.
-- Separate from the tuition XP in profiles: nothing here touches profiles, leaderboards or seasons.
-- Safe to run twice: catalogue rows are upserted, nobody's progress is touched.

-- ================================================================ catalogue
create table if not exists curtin_units (
  code text primary key check (code ~ '^[A-Z]{4}[0-9]{1,4}$'),
  title text not null,
  credits int not null default 25,
  year int not null check (year between 1 and 3),          -- where the default plan puts it
  sem int not null check (sem between 1 and 2),
  start_status text not null default 'planned',
  start_mark int,
  depth text not null default 'overview' check (depth in ('deep', 'overview')),
  sort int not null default 0
);

-- a unit needs every group (grp); inside a group, any one unit is enough
create table if not exists curtin_requisites (
  unit_code text not null references curtin_units(code) on delete cascade,
  needs_code text not null references curtin_units(code) on delete cascade,
  grp int not null default 1,
  primary key (unit_code, needs_code)
);

-- the break plan: week 1..8, day 1..6 (Sunday is rest). The date is curtin_settings.plan_start + offset.
create table if not exists curtin_plan_sessions (
  key text primary key,
  week int not null check (week between 1 and 12),
  day int not null check (day between 1 and 7),
  unit_code text references curtin_units(code),
  maths_unit text references curtin_units(code),
  xp_main int not null check (xp_main >= 0),
  xp_maths int not null check (xp_maths >= 0),
  unique (week, day)
);

create table if not exists curtin_problems (
  key text primary key,
  unit_code text not null references curtin_units(code),
  kind text not null check (kind in ('answer', 'build')),
  xp int not null check (xp > 0),
  hints int not null default 3 check (hints between 0 and 5)
);

-- accepted answers, normalised by curtin_norm(); or a number with a tolerance. Never readable through the API.
create table if not exists curtin_problem_keys (
  problem_key text primary key references curtin_problems(key) on delete cascade,
  answers text[] not null default '{}',
  num numeric,
  tol numeric not null default 0
);

create table if not exists curtin_milestones (
  key text primary key,
  project_key text not null,
  sort int not null,
  unit_code text references curtin_units(code),
  xp int not null check (xp > 0),
  unique (project_key, sort)
);

-- ================================================================ per user
create table if not exists curtin_settings (
  user_id uuid primary key references profiles(id) on delete cascade,
  plan_start date not null default '2026-12-28' check (plan_start between '2026-01-01' and '2030-12-31'),
  created_at timestamptz not null default now()
);

create table if not exists curtin_unit_state (
  user_id uuid not null references profiles(id) on delete cascade,
  code text not null references curtin_units(code) on delete cascade,
  year int not null check (year between 1 and 4),
  sem int not null check (sem between 1 and 2),
  status text not null default 'planned' check (status in ('planned', 'enrolled', 'passed', 'failed', 'exempt', 'not_on_plan')),
  mark int check (mark between 0 and 100),
  custom_title text check (char_length(custom_title) <= 80),
  updated_at timestamptz not null default now(),
  primary key (user_id, code)
);

create table if not exists curtin_session_done (
  user_id uuid not null references profiles(id) on delete cascade,
  session_key text not null references curtin_plan_sessions(key) on delete cascade,
  part text not null check (part in ('main', 'maths')),
  done_on date not null,            -- the Mauritius day it was ticked
  days_late int not null default 0,
  primary key (user_id, session_key, part)
);

create table if not exists curtin_problem_progress (
  user_id uuid not null references profiles(id) on delete cascade,
  problem_key text not null references curtin_problems(key) on delete cascade,
  hints_used int not null default 0,
  wrong int not null default 0,
  tries_day date,
  tries_today int not null default 0,
  solved_at timestamptz,
  xp int not null default 0,
  note text check (char_length(note) <= 2000),
  primary key (user_id, problem_key)
);

create table if not exists curtin_milestone_done (
  user_id uuid not null references profiles(id) on delete cascade,
  milestone_key text not null references curtin_milestones(key) on delete cascade,
  url text not null check (char_length(url) <= 300),
  note text not null check (char_length(note) <= 2000),
  done_at timestamptz not null default now(),
  primary key (user_id, milestone_key)
);

create table if not exists curtin_xp_events (
  id bigserial primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  amount int not null check (amount > 0),
  kind text not null check (kind in ('session', 'problem', 'milestone')),
  ref text not null,
  unit_code text references curtin_units(code),
  created_at timestamptz not null default now(),
  unique (user_id, kind, ref)
);
create index if not exists curtin_xp_events_user on curtin_xp_events(user_id, created_at);

-- every Mauritius day with at least one XP action (the streak is worked out from these)
create table if not exists curtin_days (
  user_id uuid not null references profiles(id) on delete cascade,
  day date not null,
  primary key (user_id, day)
);

-- ================================================================ security: RLS + grants
alter table curtin_units enable row level security;
alter table curtin_requisites enable row level security;
alter table curtin_plan_sessions enable row level security;
alter table curtin_problems enable row level security;
alter table curtin_problem_keys enable row level security;
alter table curtin_milestones enable row level security;
alter table curtin_settings enable row level security;
alter table curtin_unit_state enable row level security;
alter table curtin_session_done enable row level security;
alter table curtin_problem_progress enable row level security;
alter table curtin_milestone_done enable row level security;
alter table curtin_xp_events enable row level security;
alter table curtin_days enable row level security;

-- the catalogue: only the tutor reads it (so students can't even see the unit list)
drop policy if exists curtin_units_read on curtin_units;
create policy curtin_units_read on curtin_units for select using (is_tutor());
drop policy if exists curtin_requisites_read on curtin_requisites;
create policy curtin_requisites_read on curtin_requisites for select using (is_tutor());
drop policy if exists curtin_plan_read on curtin_plan_sessions;
create policy curtin_plan_read on curtin_plan_sessions for select using (is_tutor());
drop policy if exists curtin_problems_read on curtin_problems;
create policy curtin_problems_read on curtin_problems for select using (is_tutor());
drop policy if exists curtin_milestones_read on curtin_milestones;
create policy curtin_milestones_read on curtin_milestones for select using (is_tutor());
-- curtin_problem_keys: RLS on and no policy at all = nobody reads it through the API

-- per-user rows: your own rows, and only while you are the tutor
drop policy if exists curtin_settings_own on curtin_settings;
create policy curtin_settings_own on curtin_settings for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_unit_state_own on curtin_unit_state;
create policy curtin_unit_state_own on curtin_unit_state for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_unit_state_edit on curtin_unit_state;
create policy curtin_unit_state_edit on curtin_unit_state for update
  using (user_id = auth.uid() and is_tutor()) with check (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_session_done_own on curtin_session_done;
create policy curtin_session_done_own on curtin_session_done for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_progress_own on curtin_problem_progress;
create policy curtin_progress_own on curtin_problem_progress for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_milestone_done_own on curtin_milestone_done;
create policy curtin_milestone_done_own on curtin_milestone_done for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_xp_own on curtin_xp_events;
create policy curtin_xp_own on curtin_xp_events for select using (user_id = auth.uid() and is_tutor());
drop policy if exists curtin_days_own on curtin_days;
create policy curtin_days_own on curtin_days for select using (user_id = auth.uid() and is_tutor());

-- grants: read-only, plus a short list of columns you may edit on your own course map rows
revoke all on curtin_units, curtin_requisites, curtin_plan_sessions, curtin_problems, curtin_problem_keys, curtin_milestones,
  curtin_settings, curtin_unit_state, curtin_session_done, curtin_problem_progress, curtin_milestone_done,
  curtin_xp_events, curtin_days from anon, authenticated;
grant select on curtin_units, curtin_requisites, curtin_plan_sessions, curtin_problems, curtin_milestones,
  curtin_settings, curtin_unit_state, curtin_session_done, curtin_problem_progress, curtin_milestone_done,
  curtin_xp_events, curtin_days to authenticated;
grant update (year, sem, status, mark, custom_title, updated_at) on curtin_unit_state to authenticated;
revoke usage, select on sequence curtin_xp_events_id_seq from anon, authenticated;

-- ================================================================ helpers
create or replace function curtin_guard() returns uuid
language plpgsql stable security definer set search_path = public as $$
begin
  if auth.uid() is null or not is_tutor() then raise exception 'curtin: owner only'; end if;
  return auth.uid();
end $$;

-- lower case, no spaces, commas, quotes, brackets, hyphens or full stop at the end: "SYN, SYN-ACK, ACK." -> "synsynackack"
create or replace function curtin_norm(p text) returns text language sql immutable as $$
  select regexp_replace(regexp_replace(lower(coalesce(p, '')), '[[:space:],;"''`()\[\]{}-]', '', 'g'), '\.+$', '');
$$;

-- XP after hints (-20% each) and wrong tries (-10% each), never below 30% of the base
create or replace function curtin_problem_xp(p_base int, p_hints int, p_wrong int) returns int language sql immutable as $$
  select greatest(round(p_base * 0.3), round(p_base * (1 - 0.2 * p_hints - 0.1 * p_wrong)))::int;
$$;

-- the one door XP comes through. Pays once per (kind, ref); returns what it paid.
create or replace function curtin_award(p_user uuid, p_amount int, p_kind text, p_ref text, p_unit text) returns int
language plpgsql security definer set search_path = public as $$
begin
  if coalesce(p_amount, 0) <= 0 then return 0; end if;
  insert into curtin_xp_events(user_id, amount, kind, ref, unit_code)
  values (p_user, p_amount, p_kind, p_ref, p_unit)
  on conflict (user_id, kind, ref) do nothing;
  if not found then return 0; end if;
  insert into curtin_days(user_id, day) values (p_user, today_local()) on conflict do nothing;
  return p_amount;
end $$;
revoke execute on function curtin_award(uuid, int, text, text, text) from public, anon, authenticated;

-- first visit: your settings row and one course map row per unit, from the catalogue defaults
create or replace function curtin_init() returns void
language plpgsql security definer set search_path = public as $$
declare uid uuid := curtin_guard();
begin
  insert into curtin_settings(user_id) values (uid) on conflict do nothing;
  insert into curtin_unit_state(user_id, code, year, sem, status, mark)
  select uid, u.code, u.year, u.sem, u.start_status, u.start_mark from curtin_units u
  on conflict do nothing;
end $$;

-- the date of a plan session for this user
create or replace function curtin_session_date(p_user uuid, p_key text) returns date
language sql stable security definer set search_path = public as $$
  select st.plan_start + (s.week - 1) * 7 + (s.day - 1)
  from curtin_plan_sessions s, curtin_settings st where s.key = p_key and st.user_id = p_user;
$$;
revoke execute on function curtin_session_date(uuid, text) from public, anon, authenticated;

-- ================================================================ actions
-- move the plan's start (only before the first tick, so it can't be used to unlock days early)
create or replace function curtin_set_start(p_date date) returns date
language plpgsql security definer set search_path = public as $$
declare uid uuid := curtin_guard();
begin
  perform curtin_init();
  if exists(select 1 from curtin_session_done where user_id = uid) then
    raise exception 'curtin: the start date is locked once a session is ticked';
  end if;
  if p_date is null or p_date < date '2026-12-14' or p_date > date '2027-03-31' then
    raise exception 'curtin: pick a start between 14 Dec 2026 and 31 Mar 2027';
  end if;
  update curtin_settings set plan_start = p_date where user_id = uid;
  return p_date;
end $$;

-- tick a session's main block or its maths. Not before its day; full XP up to 2 days late, half after.
create or replace function curtin_complete_session(p_key text, p_part text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  s curtin_plan_sessions%rowtype;
  d date;
  late int;
  base int;
  gained int;
begin
  perform curtin_init();
  select * into s from curtin_plan_sessions where key = p_key;
  if not found then raise exception 'curtin: unknown session'; end if;
  if p_part is null or p_part not in ('main', 'maths') then raise exception 'curtin: part must be main or maths'; end if;
  d := curtin_session_date(uid, p_key);
  if d > today_local() then raise exception 'curtin: that session is on %, not yet', to_char(d, 'DD Mon'); end if;
  late := today_local() - d;
  insert into curtin_session_done(user_id, session_key, part, done_on, days_late)
  values (uid, p_key, p_part, today_local(), late)
  on conflict do nothing;
  if not found then return jsonb_build_object('xp', 0, 'already', true); end if;
  base := case when p_part = 'main' then s.xp_main else s.xp_maths end;
  if late > 2 then base := base / 2; end if;
  gained := curtin_award(uid, base, 'session', p_key || ':' || p_part, case when p_part = 'main' then s.unit_code else s.maths_unit end);
  return jsonb_build_object('xp', gained, 'already', false, 'late', late);
end $$;

-- record that hint n is being opened (in order). Free to re-read hints you opened, or any hint once solved.
create or replace function curtin_reveal_hint(p_problem text, p_n int) returns int
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  h int;
  pr curtin_problem_progress%rowtype;
begin
  select hints into h from curtin_problems where key = p_problem;
  if not found then raise exception 'curtin: unknown problem'; end if;
  if p_n is null or p_n < 1 or p_n > h then raise exception 'curtin: no hint %', p_n; end if;
  insert into curtin_problem_progress(user_id, problem_key) values (uid, p_problem) on conflict do nothing;
  select * into pr from curtin_problem_progress where user_id = uid and problem_key = p_problem for update;
  if pr.solved_at is not null then return h; end if;
  if p_n <= pr.hints_used then return pr.hints_used; end if;
  if p_n > pr.hints_used + 1 then raise exception 'curtin: open hint % first', pr.hints_used + 1; end if;
  update curtin_problem_progress set hints_used = p_n where user_id = uid and problem_key = p_problem;
  return p_n;
end $$;

-- check an answer problem. Wrong tries cost XP; 6 tries per problem per day.
create or replace function curtin_check_answer(p_problem text, p_answer text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  p curtin_problems%rowtype;
  k curtin_problem_keys%rowtype;
  pr curtin_problem_progress%rowtype;
  a text := curtin_norm(p_answer);
  m text[];
  ok boolean := false;
  gained int;
begin
  select * into p from curtin_problems where key = p_problem and kind = 'answer';
  if not found then raise exception 'curtin: unknown answer problem'; end if;
  if a = '' or char_length(a) > 120 then raise exception 'curtin: type an answer (up to 120 characters)'; end if;
  select * into k from curtin_problem_keys where problem_key = p_problem;
  if not found then raise exception 'curtin: this problem has no answer key yet'; end if;
  insert into curtin_problem_progress(user_id, problem_key) values (uid, p_problem) on conflict do nothing;
  select * into pr from curtin_problem_progress where user_id = uid and problem_key = p_problem for update;
  if pr.solved_at is not null then return jsonb_build_object('correct', true, 'xp', 0, 'already', true); end if;
  if pr.tries_day = today_local() and pr.tries_today >= 6 then
    raise exception 'curtin: 6 tries today on this one. Sleep on it and try again tomorrow';
  end if;

  ok := a = any(k.answers);
  if not ok and k.num is not null then
    m := regexp_match(a, '^([0-9]*\.?[0-9]+)\.?([a-z%/]*)$');   -- a number, maybe with a unit after it ("12000bps")
    ok := m is not null and abs(m[1]::numeric - k.num) <= k.tol;
  end if;

  update curtin_problem_progress set
    tries_today = case when tries_day = today_local() then tries_today + 1 else 1 end,
    tries_day = today_local(),
    wrong = wrong + case when ok then 0 else 1 end
  where user_id = uid and problem_key = p_problem;
  if not ok then
    return jsonb_build_object('correct', false, 'wrong', pr.wrong + 1,
      'tries_left', 6 - case when pr.tries_day = today_local() then pr.tries_today + 1 else 1 end);
  end if;
  gained := curtin_award(uid, curtin_problem_xp(p.xp, pr.hints_used, pr.wrong), 'problem', p_problem, p.unit_code);
  update curtin_problem_progress set solved_at = now(), xp = gained where user_id = uid and problem_key = p_problem;
  return jsonb_build_object('correct', true, 'xp', gained, 'already', false);
end $$;

-- hand in a build problem (a program you wrote) with a note on how you tested it. 4 a day.
create or replace function curtin_submit_build(p_problem text, p_note text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  p curtin_problems%rowtype;
  pr curtin_problem_progress%rowtype;
  n text := btrim(coalesce(p_note, ''));
  gained int;
begin
  select * into p from curtin_problems where key = p_problem and kind = 'build';
  if not found then raise exception 'curtin: unknown build problem'; end if;
  if char_length(n) < 40 or char_length(n) > 2000 then
    raise exception 'curtin: write at least 40 characters on how you built and tested it';
  end if;
  insert into curtin_problem_progress(user_id, problem_key) values (uid, p_problem) on conflict do nothing;
  select * into pr from curtin_problem_progress where user_id = uid and problem_key = p_problem for update;
  if pr.solved_at is not null then return jsonb_build_object('xp', 0, 'already', true); end if;
  if (select count(*) from curtin_problem_progress pp join curtin_problems q on q.key = pp.problem_key
      where pp.user_id = uid and q.kind = 'build' and (pp.solved_at at time zone 'Indian/Mauritius')::date = today_local()) >= 4 then
    raise exception 'curtin: 4 builds handed in today already. Keep the rest for tomorrow';
  end if;
  gained := curtin_award(uid, curtin_problem_xp(p.xp, pr.hints_used, 0), 'problem', p_problem, p.unit_code);
  update curtin_problem_progress set solved_at = now(), xp = gained, note = n where user_id = uid and problem_key = p_problem;
  return jsonb_build_object('xp', gained, 'already', false);
end $$;

-- finish a project milestone: a link to the proof (a commit, a doc, a screenshot) and a note. In order, 2 a day.
create or replace function curtin_complete_milestone(p_key text, p_url text, p_note text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  ms curtin_milestones%rowtype;
  u text := btrim(coalesce(p_url, ''));
  n text := btrim(coalesce(p_note, ''));
  gained int;
begin
  select * into ms from curtin_milestones where key = p_key;
  if not found then raise exception 'curtin: unknown milestone'; end if;
  if u !~ '^https://[^[:space:]/]+\.[^[:space:]]+$' or char_length(u) > 300 then raise exception 'curtin: the proof must be an https:// link'; end if;
  if char_length(n) < 30 or char_length(n) > 2000 then raise exception 'curtin: write at least 30 characters on what you did'; end if;
  perform 1 from curtin_settings where user_id = uid for update;   -- one milestone at a time (the daily count below)
  if exists(select 1 from curtin_milestone_done where user_id = uid and milestone_key = p_key) then
    return jsonb_build_object('xp', 0, 'already', true);
  end if;
  if exists(select 1 from curtin_milestones m where m.project_key = ms.project_key and m.sort < ms.sort
            and not exists(select 1 from curtin_milestone_done d where d.user_id = uid and d.milestone_key = m.key)) then
    raise exception 'curtin: finish the earlier milestones of this project first';
  end if;
  if (select count(*) from curtin_milestone_done where user_id = uid
      and (done_at at time zone 'Indian/Mauritius')::date = today_local()) >= 2 then
    raise exception 'curtin: 2 milestones today already. The next one can wait for tomorrow';
  end if;
  insert into curtin_milestone_done(user_id, milestone_key, url, note) values (uid, p_key, u, n);
  gained := curtin_award(uid, ms.xp, 'milestone', p_key, ms.unit_code);
  return jsonb_build_object('xp', gained, 'already', false);
end $$;

-- everything the dashboard needs in one call: XP, streak, best streak, XP and XP available per unit
create or replace function curtin_stats() returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  t date := today_local();
  d date;
  streak int := 0;
  best int := 0;
  run int := 0;
  prev date;
  r record;
begin
  perform curtin_init();
  -- current streak: count back from today (or yesterday, if today has nothing yet). A Sunday with nothing
  -- doesn't break it (rest day) and doesn't add to it.
  d := case when exists(select 1 from curtin_days where user_id = uid and day = t) then t else t - 1 end;
  loop
    exit when d < date '2026-12-01';
    if exists(select 1 from curtin_days where user_id = uid and day = d) then streak := streak + 1;
    elsif extract(isodow from d) = 7 then null;
    else exit;
    end if;
    d := d - 1;
  end loop;
  -- best streak, same rule, walking forward through every study day
  for r in select day from curtin_days where user_id = uid order by day loop
    if prev is not null and (r.day - prev = 1 or (r.day - prev = 2 and extract(isodow from prev + 1) = 7)) then
      run := run + 1;
    else
      run := 1;
    end if;
    best := greatest(best, run);
    prev := r.day;
  end loop;
  return jsonb_build_object(
    'xp', coalesce((select sum(amount) from curtin_xp_events where user_id = uid), 0),
    'today_xp', coalesce((select sum(amount) from curtin_xp_events where user_id = uid
                          and (created_at at time zone 'Indian/Mauritius')::date = t), 0),
    'streak', streak,
    'best_streak', greatest(best, streak),
    'studied_today', exists(select 1 from curtin_days where user_id = uid and day = t),
    'today', t,
    'plan_start', (select plan_start from curtin_settings where user_id = uid),
    'start_locked', exists(select 1 from curtin_session_done where user_id = uid),
    'unit_xp', coalesce((select jsonb_object_agg(unit_code, xp) from (
        select unit_code, sum(amount) xp from curtin_xp_events where user_id = uid and unit_code is not null group by unit_code) x), '{}'),
    'unit_max', coalesce((select jsonb_object_agg(unit_code, xp) from (
        select unit_code, sum(xp) xp from (
          select unit_code, xp_main xp from curtin_plan_sessions where unit_code is not null
          union all select maths_unit, xp_maths from curtin_plan_sessions where maths_unit is not null
          union all select unit_code, xp from curtin_problems
          union all select unit_code, xp from curtin_milestones where unit_code is not null) a group by unit_code) x), '{}')
  );
end $$;

-- ================================================================ seed: the 24 units (Fun's eStudent plan)
insert into curtin_units(code, title, year, sem, start_status, start_mark, depth, sort) values
  ('COMP1005', 'Fundamentals of Programming', 1, 1, 'passed', 99, 'overview', 1),
  ('ISAD1000', 'Introduction to Software Engineering', 1, 1, 'passed', 80, 'overview', 2),
  ('ISEC2001', 'Fundamental Concepts of Data Security', 1, 1, 'passed', 78, 'overview', 3),
  ('COMP1000', 'Unix and C Programming', 1, 2, 'passed', null, 'overview', 4),
  ('COMP1002', 'Data Structures and Algorithms', 1, 2, 'passed', null, 'overview', 5),
  ('CMPE2002', 'Requirements Engineering', 1, 2, 'passed', null, 'overview', 6),
  ('MATH1019', 'Linear Algebra and Statistics', 1, 2, 'passed', null, 'overview', 7),
  ('NPSC1003', 'Integrating Indigenous Science and STEM', 1, 2, 'passed', null, 'overview', 8),
  -- official study plan from the registrar (Dec 2026); graduates S1 2029
  ('CMPE2000', 'Data Communications and Network Management', 2, 1, 'planned', null, 'deep', 9),
  ('COMP2002', 'Unix Systems Programming', 2, 1, 'planned', null, 'deep', 10),
  ('COMP2006', 'Operating Systems', 2, 1, 'planned', null, 'deep', 11),
  ('CNCO3003', 'Cloud Computing', 2, 1, 'planned', null, 'deep', 12),
  ('ISYS2014', 'Database Systems', 2, 2, 'planned', null, 'deep', 13),
  ('ISEC2002', 'Server Hardening', 2, 2, 'planned', null, 'deep', 14),
  ('MGMT3000', 'Engineering Management and Professional Practice', 2, 2, 'planned', null, 'deep', 15),
  ('COMP2000', 'Computer Systems', 2, 2, 'planned', null, 'deep', 16),
  ('ICTE3002', 'Human Computer Interface', 3, 1, 'planned', null, 'deep', 17),
  ('CNCO3000', 'Distributed Networks', 3, 1, 'planned', null, 'deep', 18),
  ('COMP3010', 'Machine Learning', 3, 1, 'planned', null, 'deep', 19),
  ('ISAD3000', 'Capstone Computing Project 1', 3, 1, 'planned', null, 'deep', 20),
  ('CNCO3001', 'Network Systems Design', 3, 2, 'planned', null, 'deep', 21),
  ('ISAD3001', 'Capstone Computing Project 2', 3, 2, 'planned', null, 'deep', 22),
  ('COMM3003', 'Business Internship', 3, 2, 'planned', null, 'deep', 23),
  ('ELEC1', 'Elective (to choose)', 3, 2, 'planned', null, 'overview', 24),
  ('ELEC2', 'Second elective (unconfirmed)', 3, 2, 'planned', null, 'overview', 25),
  -- not on the official plan: kept, not deleted, so its notes and any XP stay
  ('COMP2005', 'Computing Topics', 2, 2, 'not_on_plan', null, 'deep', 26)
on conflict (code) do update set title = excluded.title, year = excluded.year, sem = excluded.sem,
  start_status = excluded.start_status, start_mark = excluded.start_mark, depth = excluded.depth, sort = excluded.sort;

-- requisites from Curtin's 2020 archive handbook (confirm with student services)
insert into curtin_requisites(unit_code, needs_code, grp) values
  ('COMP2005', 'COMP2006', 1),
  ('CNCO3001', 'CMPE2000', 1), ('CNCO3001', 'COMP1002', 2), ('CNCO3001', 'COMP1000', 3),
  ('CNCO3000', 'CMPE2000', 1), ('CNCO3000', 'COMP2000', 1),
  ('ISAD3000', 'ISYS2014', 1), ('ISAD3000', 'ISAD1000', 2),
  ('ISAD3001', 'ISAD3000', 1)
on conflict (unit_code, needs_code) do update set grp = excluded.grp;

-- ================================================================ seed: the break plan (8 weeks x 6 days)
-- weeks 1-3 C deep dive (USP), 4-6 Operating Systems, 7-8 networking basics. Maths every day counts toward ML.
insert into curtin_plan_sessions(key, week, day, unit_code, maths_unit, xp_main, xp_maths)
select 'w' || w || 'd' || d, w, d,
  case when w <= 3 then 'COMP2002' when w <= 6 then 'COMP2006' else 'CMPE2000' end,
  'COMP3010', 40, 15
from generate_series(1, 8) w, generate_series(1, 6) d
on conflict (key) do update set unit_code = excluded.unit_code, maths_unit = excluded.maths_unit,
  xp_main = excluded.xp_main, xp_maths = excluded.xp_maths;
-- week 8 days 5-6 are Cloud Computing prep (CNCO3003 is in S1 2027 on the official plan)
update curtin_plan_sessions set unit_code = 'CNCO3003' where key in ('w8d5', 'w8d6');

-- ================================================================ seed: practice problems (text lives in src/lib/curtin)
insert into curtin_problems(key, unit_code, kind, xp, hints) values
  ('os-fcfs', 'COMP2006', 'answer', 30, 3), ('os-sjf', 'COMP2006', 'answer', 30, 3), ('os-rr', 'COMP2006', 'answer', 40, 3),
  ('os-fork-count', 'COMP2006', 'answer', 25, 3), ('os-fork-logic', 'COMP2006', 'answer', 35, 3),
  ('os-fifo', 'COMP2006', 'answer', 30, 3), ('os-lru', 'COMP2006', 'answer', 35, 3), ('os-page-table', 'COMP2006', 'answer', 30, 3),
  ('os-build-sched', 'COMP2006', 'build', 80, 3), ('os-build-prodcons', 'COMP2006', 'build', 80, 3),
  ('c-sizeof-ptr', 'COMP2002', 'answer', 20, 3), ('c-sizeof-arr', 'COMP2002', 'answer', 20, 3), ('c-ptr-arith', 'COMP2002', 'answer', 30, 3),
  ('c-build-list', 'COMP2002', 'build', 60, 3), ('c-build-marks', 'COMP2002', 'build', 60, 3), ('c-build-make', 'COMP2002', 'build', 40, 3),
  ('usp-dup2', 'COMP2002', 'answer', 30, 3), ('usp-pipe-end', 'COMP2002', 'answer', 20, 3), ('usp-signals', 'COMP2002', 'answer', 25, 3),
  ('usp-build-runner', 'COMP2002', 'build', 70, 3), ('usp-build-pipe', 'COMP2002', 'build', 80, 3),
  ('net-hosts', 'CMPE2000', 'answer', 20, 3), ('net-netaddr', 'CMPE2000', 'answer', 30, 3), ('net-bcast', 'CMPE2000', 'answer', 30, 3),
  ('net-nyquist', 'CMPE2000', 'answer', 30, 3), ('net-shannon', 'CMPE2000', 'answer', 35, 3), ('net-router-layer', 'CMPE2000', 'answer', 15, 3),
  ('net-parity', 'CMPE2000', 'answer', 15, 3), ('net-handshake', 'CMPE2000', 'answer', 20, 3), ('net-build-capture', 'CMPE2000', 'build', 70, 3),
  ('hci-fitts', 'ICTE3002', 'answer', 25, 3), ('hci-sus', 'ICTE3002', 'answer', 30, 3), ('hci-contrast', 'ICTE3002', 'answer', 15, 3),
  ('hci-build-heuristic', 'ICTE3002', 'build', 70, 3)
on conflict (key) do update set unit_code = excluded.unit_code, kind = excluded.kind, xp = excluded.xp, hints = excluded.hints;

insert into curtin_problem_keys(problem_key, answers, num, tol) values
  ('os-fcfs', '{}', 8.75, 0.001),
  ('os-sjf', '{}', 7.75, 0.001),
  ('os-rr', '{}', 11.75, 0.001),
  ('os-fork-count', '{}', 8, 0),
  ('os-fork-logic', '{}', 4, 0),
  ('os-fifo', '{}', 10, 0),
  ('os-lru', '{}', 9, 0),
  ('os-page-table', '{2^20}', 1048576, 0),
  ('c-sizeof-ptr', '{}', 8, 0),
  ('c-sizeof-arr', '{}', 6, 0),
  ('c-ptr-arith', '{}', 50, 0),
  ('usp-dup2', '{a,"a\\n"}', null, 0),
  ('usp-pipe-end', '{}', 0, 0),
  ('usp-signals', '{sigkillsigstop,sigstopsigkill,killstop,stopkill,sigkillandsigstop,sigstopandsigkill}', null, 0),
  ('net-hosts', '{}', 62, 0),
  ('net-netaddr', '{192.168.10.64,192.168.10.64/27}', null, 0),
  ('net-bcast', '{10.0.5.255}', null, 0),
  ('net-nyquist', '{12kbps,12kb/s}', 12000, 0),
  ('net-shannon', '{29.9kbps,30kbps}', 29902, 150),
  ('net-router-layer', '{network,layer3,networklayer,l3}', 3, 0),
  ('net-parity', '{}', 0, 0),
  ('net-handshake', '{synsynackack}', null, 0),
  ('hci-fitts', '{4bits}', 4, 0),
  ('hci-sus', '{}', 75, 0),
  ('hci-contrast', '{4.5:1}', 4.5, 0)
on conflict (problem_key) do update set answers = excluded.answers, num = excluded.num, tol = excluded.tol;

-- ================================================================ seed: personal projects (text lives in src/lib/curtin)
insert into curtin_milestones(key, project_key, sort, unit_code, xp) values
  ('shell-1', 'shell', 1, 'COMP2002', 80), ('shell-2', 'shell', 2, 'COMP2002', 100), ('shell-3', 'shell', 3, 'COMP2002', 100),
  ('shell-4', 'shell', 4, 'COMP2006', 120), ('shell-5', 'shell', 5, 'COMP2006', 120),
  ('lab-1', 'netlab', 1, 'CMPE2000', 80), ('lab-2', 'netlab', 2, 'CMPE2000', 100), ('lab-3', 'netlab', 3, 'CMPE2000', 100),
  ('lab-4', 'netlab', 4, 'CMPE2000', 120),
  ('db-1', 'studydb', 1, 'ISYS2014', 80), ('db-2', 'studydb', 2, 'ISYS2014', 100), ('db-3', 'studydb', 3, 'ISYS2014', 100),
  ('db-4', 'studydb', 4, 'ISYS2014', 120), ('db-5', 'studydb', 5, 'ISYS2014', 120),
  ('hci-1', 'hcitest', 1, 'ICTE3002', 80), ('hci-2', 'hcitest', 2, 'ICTE3002', 100), ('hci-3', 'hcitest', 3, 'ICTE3002', 100),
  ('hci-4', 'hcitest', 4, 'ICTE3002', 120)
on conflict (key) do update set project_key = excluded.project_key, sort = excluded.sort, unit_code = excluded.unit_code, xp = excluded.xp;

-- ================================================================ seed: Year 2 Semester 2 problems and projects
insert into curtin_problems(key, unit_code, kind, xp, hints) values
  ('cs-hex', 'COMP2000', 'answer', 15, 3), ('cs-twos', 'COMP2000', 'answer', 20, 3), ('cs-float', 'COMP2000', 'answer', 35, 3),
  ('cs-cache', 'COMP2000', 'answer', 30, 3), ('cs-amat', 'COMP2000', 'answer', 20, 3), ('cs-amdahl', 'COMP2000', 'answer', 25, 3),
  ('cs-build-bits', 'COMP2000', 'build', 50, 3), ('cs-build-asm', 'COMP2000', 'build', 50, 3),
  ('db-cross', 'ISYS2014', 'answer', 15, 3), ('db-leftjoin', 'ISYS2014', 'answer', 30, 3), ('db-avg-null', 'ISYS2014', 'answer', 20, 3),
  ('db-nf', 'ISYS2014', 'answer', 25, 3), ('db-acid', 'ISYS2014', 'answer', 15, 3),
  ('db-build-sql', 'ISYS2014', 'build', 60, 3), ('db-build-index', 'ISYS2014', 'build', 50, 3),
  ('ct-cgroups', 'COMP2005', 'answer', 15, 3), ('ct-build-container', 'COMP2005', 'build', 60, 3), ('ct-build-bench', 'COMP2005', 'build', 60, 3),
  ('nd-vlsm', 'CNCO3001', 'answer', 15, 3), ('nd-summary', 'CNCO3001', 'answer', 30, 3), ('nd-series', 'CNCO3001', 'answer', 20, 3),
  ('nd-parallel', 'CNCO3001', 'answer', 25, 3), ('nd-acl', 'CNCO3001', 'answer', 20, 3), ('nd-build-plan', 'CNCO3001', 'build', 70, 3)
on conflict (key) do update set unit_code = excluded.unit_code, kind = excluded.kind, xp = excluded.xp, hints = excluded.hints;

insert into curtin_problem_keys(problem_key, answers, num, tol) values
  ('cs-hex', '{}', 47, 0),
  ('cs-twos', '{11111011,fb,0xfb}', null, 0),
  ('cs-float', '{40b80000,0x40b80000}', null, 0),
  ('cs-cache', '{16bits}', 16, 0),
  ('cs-amat', '{}', 5.8, 0.001),
  ('cs-amdahl', '{}', 2.91, 0.006),
  ('db-cross', '{}', 42, 0),
  ('db-leftjoin', '{}', 12, 0),
  ('db-avg-null', '{}', 78.33, 0.006),
  ('db-nf', '{2nf,2,second,secondnormalform}', null, 0),
  ('db-acid', '{isolation,i}', null, 0),
  ('ct-cgroups', '{cgroups,cgroup,controlgroups,controlgroup,cgroupsv2}', null, 0),
  ('nd-vlsm', '{/26}', 26, 0),
  ('nd-summary', '{10.4.4.0/22}', null, 0),
  ('nd-series', '{0.990025}', 99.0025, 0.0051),
  ('nd-parallel', '{0.999875}', 99.9875, 0.0051),
  ('nd-acl', '{denied,deny,dropped,blocked,itsdenied}', null, 0)
on conflict (problem_key) do update set answers = excluded.answers, num = excluded.num, tol = excluded.tol;

insert into curtin_milestones(key, project_key, sort, unit_code, xp) values
  ('cpu-1', 'cpu', 1, 'COMP2000', 80), ('cpu-2', 'cpu', 2, 'COMP2000', 100), ('cpu-3', 'cpu', 3, 'COMP2000', 120),
  ('cpu-4', 'cpu', 4, 'COMP2000', 120), ('cpu-5', 'cpu', 5, 'COMP2000', 150),
  ('perf-1', 'perflab', 1, 'COMP2005', 80), ('perf-2', 'perflab', 2, 'COMP2005', 100), ('perf-3', 'perflab', 3, 'COMP2005', 120),
  ('perf-4', 'perflab', 4, 'COMP2005', 100),
  ('campus-1', 'campus', 1, 'CNCO3001', 80), ('campus-2', 'campus', 2, 'CNCO3001', 100), ('campus-3', 'campus', 3, 'CNCO3001', 120),
  ('campus-4', 'campus', 4, 'CNCO3001', 120), ('campus-5', 'campus', 5, 'CNCO3001', 120)
on conflict (key) do update set project_key = excluded.project_key, sort = excluded.sort, unit_code = excluded.unit_code, xp = excluded.xp;

-- ================================================================ seed: Year 3 problems and projects
insert into curtin_problems(key, unit_code, kind, xp, hints) values
  ('cl-model', 'CNCO3003', 'answer', 15, 3), ('cl-nines', 'CNCO3003', 'answer', 25, 3), ('cl-build-docker', 'CNCO3003', 'build', 70, 3),
  ('ds-lamport', 'CNCO3000', 'answer', 30, 3), ('ds-quorum', 'CNCO3000', 'answer', 25, 3), ('ds-raft', 'CNCO3000', 'answer', 15, 3),
  ('ds-build-echo', 'CNCO3000', 'build', 70, 3),
  ('cap-risk', 'ISAD3000', 'answer', 15, 3), ('cap-build-stories', 'ISAD3000', 'build', 50, 3),
  ('ml-mse', 'COMP3010', 'answer', 25, 3), ('ml-step', 'COMP3010', 'answer', 35, 3), ('ml-sigmoid', 'COMP3010', 'answer', 15, 3),
  ('ml-precision', 'COMP3010', 'answer', 25, 3), ('ml-recall', 'COMP3010', 'answer', 20, 3), ('ml-build-linreg', 'COMP3010', 'build', 70, 3),
  ('cap-boundary', 'ISAD3001', 'answer', 20, 3), ('cap-build-tests', 'ISAD3001', 'build', 60, 3),
  ('pm-pert', 'MGMT3000', 'answer', 20, 3), ('pm-critical', 'MGMT3000', 'answer', 30, 3), ('pm-float', 'MGMT3000', 'answer', 25, 3),
  ('pm-build-plan', 'MGMT3000', 'build', 60, 3),
  ('int-build-cv', 'COMM3003', 'build', 50, 3), ('int-build-star', 'COMM3003', 'build', 40, 3),
  ('sh-password', 'ISEC2002', 'answer', 15, 3), ('sh-root', 'ISEC2002', 'answer', 15, 3), ('sh-build-harden', 'ISEC2002', 'build', 70, 3)
on conflict (key) do update set unit_code = excluded.unit_code, kind = excluded.kind, xp = excluded.xp, hints = excluded.hints;

insert into curtin_problem_keys(problem_key, answers, num, tol) values
  ('cl-model', '{paas,platformasaservice,platform}', null, 0),
  ('cl-nines', '{}', 4.38, 0.006),
  ('ds-lamport', '{}', 11, 0),
  ('ds-quorum', '{}', 4, 0),
  ('ds-raft', '{}', 4, 0),
  ('cap-risk', '{}', 12, 0),
  ('ml-mse', '{}', 1.25, 0.001),
  ('ml-step', '{}', 3.8, 0.001),
  ('ml-sigmoid', '{1/2}', 0.5, 0.001),
  ('ml-precision', '{75%}', 0.75, 0.001),
  ('ml-recall', '{60%}', 0.6, 0.001),
  ('cap-boundary', '{}', 6, 0),
  ('pm-pert', '{}', 6, 0.001),
  ('pm-critical', '{}', 13, 0),
  ('pm-float', '{}', 1, 0),
  ('sh-password', '{passwordauthentication,passwordauthenticationno}', null, 0),
  ('sh-root', '{permitrootlogin,permitrootloginno}', null, 0)
on conflict (problem_key) do update set answers = excluded.answers, num = excluded.num, tol = excluded.tol;

insert into curtin_milestones(key, project_key, sort, unit_code, xp) values
  ('cloud-1', 'cloud', 1, 'CNCO3003', 80), ('cloud-2', 'cloud', 2, 'CNCO3003', 100), ('cloud-3', 'cloud', 3, 'CNCO3003', 120), ('cloud-4', 'cloud', 4, 'CNCO3003', 120),
  ('kv-1', 'kvstore', 1, 'CNCO3000', 100), ('kv-2', 'kvstore', 2, 'CNCO3000', 100), ('kv-3', 'kvstore', 3, 'CNCO3000', 120),
  ('kv-4', 'kvstore', 4, 'CNCO3000', 150), ('kv-5', 'kvstore', 5, 'CNCO3000', 150),
  ('sprint-1', 'sprint', 1, 'ISAD3000', 80), ('sprint-2', 'sprint', 2, 'ISAD3000', 80), ('sprint-3', 'sprint', 3, 'ISAD3000', 120), ('sprint-4', 'sprint', 4, 'ISAD3000', 100),
  ('ml-1', 'mlproj', 1, 'COMP3010', 80), ('ml-2', 'mlproj', 2, 'COMP3010', 120), ('ml-3', 'mlproj', 3, 'COMP3010', 120), ('ml-4', 'mlproj', 4, 'COMP3010', 120),
  ('ship-1', 'ship', 1, 'ISAD3001', 100), ('ship-2', 'ship', 2, 'ISAD3001', 100), ('ship-3', 'ship', 3, 'ISAD3001', 100), ('ship-4', 'ship', 4, 'ISAD3001', 100),
  ('rel-1', 'release', 1, 'MGMT3000', 80), ('rel-2', 'release', 2, 'MGMT3000', 100), ('rel-3', 'release', 3, 'MGMT3000', 100), ('rel-4', 'release', 4, 'MGMT3000', 120),
  ('int-1', 'intern', 1, 'COMM3003', 80), ('int-2', 'intern', 2, 'COMM3003', 80), ('int-3', 'intern', 3, 'COMM3003', 100), ('int-4', 'intern', 4, 'COMM3003', 100),
  ('hard-1', 'harden', 1, 'ISEC2002', 80), ('hard-2', 'harden', 2, 'ISEC2002', 100), ('hard-3', 'harden', 3, 'ISEC2002', 100), ('hard-4', 'harden', 4, 'ISEC2002', 120)
on conflict (key) do update set project_key = excluded.project_key, sort = excluded.sort, unit_code = excluded.unit_code, xp = excluded.xp;

revoke execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() from public, anon;
grant execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() to authenticated;
