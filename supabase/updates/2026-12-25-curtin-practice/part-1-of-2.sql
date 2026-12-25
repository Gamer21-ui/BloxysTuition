-- curtin-practice (2026-12-25). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 1 of 2: run the parts in order.

-- 0052: Curtin practice: mock assignments, exam question banks and the Red Hat (RHCSA-style) lab track.
-- Needs 0051_curtin.sql first. Same rules as 0051: tutor only, XP only through these functions, once per thing.
--
-- One catalogue table for all three tracks (curtin_practice) and one progress table (curtin_practice_progress).
--   assignment: start it (the server stamps the time), then submit no sooner than min_hours later with a link to your
--     work, a reflection and a self-mark for each rubric criterion. XP = xp x your rubric score. You can resubmit
--     24 hours later and get paid only the improvement. One submission a day.
--   exam (check):   a calculation with one right answer, checked here like the notes' problems. Revealing the model
--     answer before you get it right gives up that question's XP.
--   exam (written): type your attempt first (30+ characters), then reveal the model answer and mark yourself:
--     full, part or none. Your attempt is kept next to the mark. 150 exam XP a day at most.
--   lab: a hands-on Linux admin task in a VM; hand in the self-check output and a note. 3 a day.
-- What can't be checked: your own rubric marks, your written self-marks and lab output are your word. The friction
-- (timers, cooldowns, written evidence kept forever, daily caps) makes honesty the easy path; nothing can prove it.
-- Safe to run twice.

-- XP rows from the new tracks
alter table curtin_xp_events drop constraint if exists curtin_xp_events_kind_check;

alter table curtin_xp_events add constraint curtin_xp_events_kind_check
  check (kind in ('session', 'problem', 'milestone', 'assignment', 'exam', 'lab'));

create table if not exists curtin_practice (
  key text primary key,
  track text not null check (track in ('assignment', 'exam', 'lab')),
  kind text not null check (kind in ('assignment', 'check', 'written', 'lab')),
  unit_code text references curtin_units(code),           -- null for the Red Hat labs
  xp int not null check (xp > 0),
  min_hours numeric not null default 0 check (min_hours >= 0),   -- assignments: least time from start to submit
  weights int[] not null default '{}',                          -- assignments: rubric weights, adding up to 100
  check ((track = 'assignment') = (kind = 'assignment')),
  check ((track = 'lab') = (kind = 'lab'))
);

-- rubric weights adding up to 100 is checked by scripts/dev/curtin-check.ts

-- answers for "check" exam questions, normalised like curtin_problem_keys. Never readable through the API.
create table if not exists curtin_practice_keys (
  practice_key text primary key references curtin_practice(key) on delete cascade,
  answers text[] not null default '{}',
  num numeric,
  tol numeric not null default 0
);

create table if not exists curtin_practice_progress (
  user_id uuid not null references profiles(id) on delete cascade,
  practice_key text not null references curtin_practice(key) on delete cascade,
  started_at timestamptz,                 -- assignments: when you pressed Start
  submitted_at timestamptz,               -- last submission / when solved
  attempts int not null default 0,        -- assignment submissions, or wrong exam tries
  tries_day date,
  tries_today int not null default 0,
  best_pct int not null default 0,        -- assignments: best rubric score so far
  scores int[],                           -- assignments: your last self-marks, 0-4 per criterion
  url text check (char_length(url) <= 300),
  attempt text check (char_length(attempt) <= 4000),   -- exam written attempt, assignment reflection, lab output
  revealed_at timestamptz,                -- exam: when the model answer was opened
  self_mark text check (self_mark in ('full', 'part', 'none')),
  solved boolean not null default false,
  xp int not null default 0,
  primary key (user_id, practice_key)
);

alter table curtin_practice enable row level security;

alter table curtin_practice_keys enable row level security;

alter table curtin_practice_progress enable row level security;

drop policy if exists curtin_practice_read on curtin_practice;

create policy curtin_practice_read on curtin_practice for select using (is_tutor());

drop policy if exists curtin_practice_progress_own on curtin_practice_progress;

create policy curtin_practice_progress_own on curtin_practice_progress for select using (user_id = auth.uid() and is_tutor());

revoke all on curtin_practice, curtin_practice_keys, curtin_practice_progress from anon, authenticated;

grant select on curtin_practice, curtin_practice_progress to authenticated;

-- ---------------------------------------------------------------- helpers
-- exam XP already earned today (Mauritius day)
create or replace function curtin_exam_xp_today(p_user uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce(sum(amount), 0)::int from curtin_xp_events
  where user_id = p_user and kind = 'exam' and (created_at at time zone 'Indian/Mauritius')::date = today_local();
$$;

revoke execute on function curtin_exam_xp_today(uuid) from public, anon, authenticated;

-- ---------------------------------------------------------------- assignments
create or replace function curtin_assignment_start(p_key text) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  t timestamptz;
begin
  if not exists(select 1 from curtin_practice where key = p_key and track = 'assignment') then
    raise exception 'curtin: unknown assignment';
  end if;
  insert into curtin_practice_progress(user_id, practice_key, started_at) values (uid, p_key, now())
  on conflict (user_id, practice_key) do update set started_at = coalesce(curtin_practice_progress.started_at, now());
  select started_at into t from curtin_practice_progress where user_id = uid and practice_key = p_key;
  return t;
end $$;

-- p_scores: your self-mark for each rubric criterion, 0 (missing) to 4 (excellent), in rubric order
create or replace function curtin_assignment_submit(p_key text, p_url text, p_reflection text, p_scores int[]) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  a curtin_practice%rowtype;
  pr curtin_practice_progress%rowtype;
  u text := btrim(coalesce(p_url, ''));
  r text := btrim(coalesce(p_reflection, ''));
  pct int;
  target int;
  paid int;
  gained int;
  i int;
begin
  select * into a from curtin_practice where key = p_key and track = 'assignment';
  if not found then raise exception 'curtin: unknown assignment'; end if;
  if u !~ '^https://[^[:space:]/]+\.[^[:space:]]+$' or char_length(u) > 300 then raise exception 'curtin: link your work with an https:// link'; end if;
  if char_length(r) < 150 or char_length(r) > 4000 then raise exception 'curtin: write at least 150 characters of reflection'; end if;
  if p_scores is null or coalesce(array_length(p_scores, 1), 0) <> coalesce(array_length(a.weights, 1), 0) then
    raise exception 'curtin: mark yourself on every rubric criterion';
  end if;
  for i in 1 .. array_length(p_scores, 1) loop
    if p_scores[i] is null or p_scores[i] < 0 or p_scores[i] > 4 then raise exception 'curtin: each mark is 0 to 4'; end if;
  end loop;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if not found or pr.started_at is null then raise exception 'curtin: press Start first, so the time you spend is recorded'; end if;
  if now() < pr.started_at + make_interval(secs => (a.min_hours * 3600)::int) then
    raise exception 'curtin: this one needs at least % hours of work. You can submit from %', a.min_hours,
      to_char((pr.started_at + make_interval(secs => (a.min_hours * 3600)::int)) at time zone 'Indian/Mauritius', 'DD Mon HH24:MI');
  end if;
  if pr.submitted_at is not null and now() < pr.submitted_at + interval '24 hours' then
    raise exception 'curtin: you can resubmit 24 hours after your last submission';
  end if;
  if exists(select 1 from curtin_practice_progress p join curtin_practice c on c.key = p.practice_key
            where p.user_id = uid and c.track = 'assignment' and p.practice_key <> p_key
              and (p.submitted_at at time zone 'Indian/Mauritius')::date = today_local()) then
    raise exception 'curtin: one assignment submission a day';
  end if;
  select round(sum(a.weights[k] * p_scores[k] / 4.0))::int into pct from generate_subscripts(p_scores, 1) k;
  target := round(a.xp * pct / 100.0)::int;
  paid := coalesce((select sum(amount) from curtin_xp_events where user_id = uid and kind = 'assignment' and ref like p_key || ':%'), 0);
  gained := 0;
  if target > paid then
    gained := curtin_award(uid, target - paid, 'assignment', p_key || ':' || (pr.attempts + 1), a.unit_code);
  end if;
  update curtin_practice_progress set submitted_at = now(), attempts = attempts + 1, best_pct = greatest(best_pct, pct),
    scores = p_scores, url = u, attempt = r, solved = true, xp = xp + gained
  where user_id = uid and practice_key = p_key;
  return jsonb_build_object('xp', gained, 'pct', pct, 'best_pct', greatest(pr.best_pct, pct));
end $$;

-- ---------------------------------------------------------------- exam questions
create or replace function curtin_exam_check(p_key text, p_answer text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  q curtin_practice%rowtype;
  k curtin_practice_keys%rowtype;
  pr curtin_practice_progress%rowtype;
  a text := curtin_norm(p_answer);
  m text[];
  ok boolean;
  base int;
  gained int := 0;
begin
  select * into q from curtin_practice where key = p_key and kind = 'check';
  if not found then raise exception 'curtin: unknown exam question'; end if;
  if a = '' or char_length(a) > 120 then raise exception 'curtin: type an answer (up to 120 characters)'; end if;
  select * into k from curtin_practice_keys where practice_key = p_key;
  if not found then raise exception 'curtin: this question has no answer key yet'; end if;
  insert into curtin_practice_progress(user_id, practice_key) values (uid, p_key) on conflict do nothing;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if pr.solved then return jsonb_build_object('correct', true, 'xp', 0, 'already', true); end if;
  if pr.tries_day = today_local() and pr.tries_today >= 6 then
    raise exception 'curtin: 6 tries today on this one. Try again tomorrow';
  end if;
  ok := a = any(k.answers);
  if not ok and k.num is not null then
    m := regexp_match(a, '^(-?[0-9]*\.?[0-9]+)\.?([a-z%/]*)$');
    ok := m is not null and abs(m[1]::numeric - k.num) <= k.tol;
  end if;
  update curtin_practice_progress set
    tries_today = case when tries_day = today_local() then tries_today + 1 else 1 end,
    tries_day = today_local(),
    attempts = attempts + case when ok then 0 else 1 end
  where user_id = uid and practice_key = p_key;
  if not ok then
    return jsonb_build_object('correct', false, 'tries_left', 6 - case when pr.tries_day = today_local() then pr.tries_today + 1 else 1 end);
  end if;
  -- no XP once the model answer was seen; -25% per wrong try (never below 25%); daily exam cap
  if pr.revealed_at is null then
    base := greatest(round(q.xp * 0.25), round(q.xp * (1 - 0.25 * pr.attempts)))::int;
    base := least(base, greatest(0, 150 - curtin_exam_xp_today(uid)));
    gained := curtin_award(uid, base, 'exam', p_key, q.unit_code);
  end if;
  update curtin_practice_progress set solved = true, submitted_at = now(), xp = gained where user_id = uid and practice_key = p_key;
  return jsonb_build_object('correct', true, 'xp', gained, 'revealed', pr.revealed_at is not null);
end $$;

-- written questions: save your attempt first (it can't be changed after the reveal)
create or replace function curtin_exam_attempt(p_key text, p_attempt text) returns boolean
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  t text := btrim(coalesce(p_attempt, ''));
  pr curtin_practice_progress%rowtype;
begin
  if not exists(select 1 from curtin_practice where key = p_key and kind = 'written') then raise exception 'curtin: unknown written question'; end if;
  if char_length(t) < 30 or char_length(t) > 4000 then raise exception 'curtin: write at least 30 characters before you look'; end if;
  insert into curtin_practice_progress(user_id, practice_key) values (uid, p_key) on conflict do nothing;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if pr.revealed_at is not null then raise exception 'curtin: the model answer is already open, so the attempt is locked'; end if;
  update curtin_practice_progress set attempt = t where user_id = uid and practice_key = p_key;
  return true;
end $$;

-- open the model answer. Written: only after an attempt. Check: allowed anytime, but an unsolved question then pays nothing.
create or replace function curtin_exam_reveal(p_key text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  q curtin_practice%rowtype;
  pr curtin_practice_progress%rowtype;
begin
  select * into q from curtin_practice where key = p_key and track = 'exam';
  if not found then raise exception 'curtin: unknown exam question'; end if;
  insert into curtin_practice_progress(user_id, practice_key) values (uid, p_key) on conflict do nothing;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if q.kind = 'written' and coalesce(char_length(pr.attempt), 0) < 30 then
    raise exception 'curtin: write your attempt first, then look';
  end if;
  update curtin_practice_progress set revealed_at = coalesce(revealed_at, now()) where user_id = uid and practice_key = p_key;
  return jsonb_build_object('revealed', true, 'forfeit', q.kind = 'check' and not pr.solved);
end $$;

-- written questions: mark yourself against the model answer, once
create or replace function curtin_exam_selfmark(p_key text, p_mark text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  q curtin_practice%rowtype;
  pr curtin_practice_progress%rowtype;
  base int;
  gained int;
begin
  select * into q from curtin_practice where key = p_key and kind = 'written';
  if not found then raise exception 'curtin: unknown written question'; end if;
  if p_mark is null or p_mark not in ('full', 'part', 'none') then raise exception 'curtin: mark is full, part or none'; end if;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if not found or pr.revealed_at is null then raise exception 'curtin: open the model answer first'; end if;
  if pr.self_mark is not null then return jsonb_build_object('xp', 0, 'already', true); end if;
  base := case p_mark when 'full' then q.xp when 'part' then q.xp / 2 else 0 end;
  base := least(base, greatest(0, 150 - curtin_exam_xp_today(uid)));
  gained := curtin_award(uid, base, 'exam', p_key, q.unit_code);
  update curtin_practice_progress set self_mark = p_mark, solved = true, submitted_at = now(), xp = gained
  where user_id = uid and practice_key = p_key;
  return jsonb_build_object('xp', gained, 'already', false);
end $$;

-- ---------------------------------------------------------------- Red Hat labs
create or replace function curtin_lab_submit(p_key text, p_output text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  uid uuid := curtin_guard();
  l curtin_practice%rowtype;
  t text := btrim(coalesce(p_output, ''));
  pr curtin_practice_progress%rowtype;
  gained int;
begin
  select * into l from curtin_practice where key = p_key and track = 'lab';
  if not found then raise exception 'curtin: unknown lab'; end if;
  if char_length(t) < 60 or char_length(t) > 4000 then
    raise exception 'curtin: paste the self-check output and a line on what you did (60+ characters)';
  end if;
  insert into curtin_practice_progress(user_id, practice_key) values (uid, p_key) on conflict do nothing;
  select * into pr from curtin_practice_progress where user_id = uid and practice_key = p_key for update;
  if pr.solved then return jsonb_build_object('xp', 0, 'already', true); end if;
  if (select count(*) from curtin_practice_progress p join curtin_practice c on c.key = p.practice_key
      where p.user_id = uid and c.track = 'lab' and p.solved
        and (p.submitted_at at time zone 'Indian/Mauritius')::date = today_local()) >= 3 then
    raise exception 'curtin: 3 labs today already. Keep the next one for tomorrow';
  end if;
  gained := curtin_award(uid, l.xp, 'lab', p_key, null);
  update curtin_practice_progress set solved = true, submitted_at = now(), attempt = t, xp = gained
  where user_id = uid and practice_key = p_key;
  return jsonb_build_object('xp', gained, 'already', false);
end $$;
