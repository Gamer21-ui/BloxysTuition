-- curtin-week1 (2026-12-25). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0053_curtin_week1.sql: break plan week 1 (Mon 28 Dec 2026 to Sat 2 Jan 2027) made fully ready.
-- Adds 12 C problems and 8 maths problems. The text and hints live in src/lib/curtin/problems-week1.ts and
-- hints-week1.ts; this file holds only keys, XP and answers. XP goes through the same curtin_check_answer and
-- curtin_submit_build as every other problem (6 tries a day, hint and wrong-try costs, solved once).
-- Safe to run twice: every insert updates on conflict. Needs 0051_curtin.sql first.

insert into curtin_problems(key, unit_code, kind, xp, hints) values
  ('c1-decl', 'COMP2002', 'answer', 15, 3), ('c1-intdiv', 'COMP2002', 'answer', 15, 3), ('c1-build-warn', 'COMP2002', 'build', 40, 3),
  ('c1-trace', 'COMP2002', 'answer', 20, 3), ('c1-ptr-diff', 'COMP2002', 'answer', 15, 3), ('c1-build-ptrkit', 'COMP2002', 'build', 50, 3),
  ('c1-strbuf', 'COMP2002', 'answer', 20, 3), ('c1-build-strings', 'COMP2002', 'build', 60, 3),
  ('c1-leak', 'COMP2002', 'answer', 25, 3), ('c1-uaf', 'COMP2002', 'answer', 20, 3), ('c1-build-join', 'COMP2002', 'build', 60, 3),
  ('m1-index', 'COMP3010', 'answer', 10, 3), ('m1-frac', 'COMP3010', 'answer', 15, 3), ('m1-log2', 'COMP3010', 'answer', 10, 3),
  ('m1-loglaw', 'COMP3010', 'answer', 15, 3), ('m1-logpow', 'COMP3010', 'answer', 15, 3), ('m1-cob', 'COMP3010', 'answer', 15, 3),
  ('m1-bsearch', 'COMP3010', 'answer', 20, 3), ('m1-solve', 'COMP3010', 'answer', 15, 3)
on conflict (key) do update set unit_code = excluded.unit_code, kind = excluded.kind, xp = excluded.xp, hints = excluded.hints;

-- answers are stored already normalised (see curtin_norm); num + tol accept a number with an optional unit after it
insert into curtin_problem_keys(problem_key, answers, num, tol) values
  ('c1-decl', '{line7}', 7, 0),
  ('c1-intdiv', '{}', 6, 0),
  ('c1-trace', '{}', 22, 0),
  ('c1-ptr-diff', '{}', 5, 0),
  ('c1-strbuf', '{}', 25, 0),
  ('c1-leak', '{}', 64, 0),
  ('c1-uaf', '{line14}', 14, 0),
  ('m1-index', '{2^4}', 16, 0),
  ('m1-frac', '{}', 4, 0),
  ('m1-log2', '{}', 10, 0),
  ('m1-loglaw', '{}', 2, 0),
  ('m1-logpow', '{}', 15, 0),
  ('m1-cob', '{}', 6.64, 0.006),
  ('m1-bsearch', '{}', 20, 0),
  ('m1-solve', '{x=8}', 8, 0)
on conflict (problem_key) do update set answers = excluded.answers, num = excluded.num, tol = excluded.tol;
