-- curtin (2026-12-28). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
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
