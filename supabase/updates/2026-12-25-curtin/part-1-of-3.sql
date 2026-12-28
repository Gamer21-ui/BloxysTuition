-- curtin (2026-12-28). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 1 of 3: run the parts in order.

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
