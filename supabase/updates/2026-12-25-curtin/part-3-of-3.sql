-- curtin (2026-12-25). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 3 of 3: run the parts in order.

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

revoke execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() from public, anon;

grant execute on function curtin_init(), curtin_set_start(date), curtin_complete_session(text, text),
  curtin_reveal_hint(text, int), curtin_check_answer(text, text), curtin_submit_build(text, text),
  curtin_complete_milestone(text, text, text), curtin_stats() to authenticated;
