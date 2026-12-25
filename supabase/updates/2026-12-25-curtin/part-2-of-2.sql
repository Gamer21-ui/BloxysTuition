-- curtin (2026-12-25). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 2: run the parts in order.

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
  ('COMP2006', 'Operating Systems', 2, 1, 'planned', null, 'deep', 9),
  ('COMP2002', 'Unix Systems Programming', 2, 1, 'planned', null, 'deep', 10),
  ('CMPE2000', 'Data Communications and Network Management', 2, 1, 'planned', null, 'deep', 11),
  ('ICTE3002', 'Human Computer Interface', 2, 1, 'planned', null, 'deep', 12),
  ('COMP2000', 'Computer Systems', 2, 2, 'planned', null, 'overview', 13),
  ('ISYS2014', 'Database Systems', 2, 2, 'planned', null, 'overview', 14),
  ('COMP2005', 'Computing Topics', 2, 2, 'planned', null, 'overview', 15),
  ('CNCO3001', 'Network Systems Design', 2, 2, 'planned', null, 'overview', 16),
  ('CNCO3003', 'Cloud Computing', 3, 1, 'planned', null, 'overview', 17),
  ('CNCO3000', 'Distributed Networks', 3, 1, 'planned', null, 'overview', 18),
  ('ISAD3000', 'Capstone Computing Project 1', 3, 1, 'planned', null, 'overview', 19),
  ('COMP3010', 'Machine Learning', 3, 1, 'planned', null, 'overview', 20),
  ('ISAD3001', 'Capstone Computing Project 2', 3, 2, 'planned', null, 'overview', 21),
  ('MGMT3000', 'Engineering Management and Professional Practice', 3, 2, 'planned', null, 'overview', 22),
  ('COMM3003', 'Business Internship', 3, 2, 'planned', null, 'overview', 23),
  ('ELEC1', 'Elective (to choose)', 3, 2, 'planned', null, 'overview', 24)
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

-- week 8 days 5-6 are an HCI preview
update curtin_plan_sessions set unit_code = 'ICTE3002' where key in ('w8d5', 'w8d6');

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

revoke execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() from public, anon;

grant execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() to authenticated;
