-- 0053: break plan week 1 problems. Each answer key accepts the right answer typed the usual ways, XP goes through
-- the normal problem rules, students can't use them, and the update runs twice. Runs after curtin_practice.sql.
\set ON_ERROR_STOP 1
reset role;
create or replace function pg_temp.as_user(u text) returns void language sql as $$ select set_config('request.jwt.claim.sub', u, false); $$;
create or replace function pg_temp.check(ok boolean, msg text) returns void language plpgsql as $f$
begin if not coalesce(ok, false) then raise exception 'FAILED: %', msg; end if; raise notice 'ok: %', msg; end $f$;
create or replace function pg_temp.fails(q text, expect text) returns boolean language plpgsql as $f$
begin
  execute q;
  return false;
exception when others then
  if sqlerrm ilike '%' || expect || '%' then return true; end if;
  raise notice 'unexpected error from %: %', q, sqlerrm;
  return false;
end $f$;
\set tutor '00000000-0000-0000-0000-000000000001'
\set stu '00000000-0000-0000-0000-00000000cc01'

\i supabase/migrations/0053_curtin_week1.sql
\i supabase/migrations/0053_curtin_week1.sql
select pg_temp.check((select count(*) from curtin_problems where key like 'c1-%' or key like 'm1-%') = 19, 'week1: 19 problems after running the update twice');
select pg_temp.check(not exists(select 1 from curtin_problems p where (p.key like 'c1-%' or p.key like 'm1-%') and p.kind = 'answer'
  and not exists(select 1 from curtin_problem_keys k where k.problem_key = p.key)), 'week1: every answer problem has a key');

set role authenticated;
select pg_temp.as_user(:'stu');
select pg_temp.check(pg_temp.fails($$select curtin_check_answer('c1-decl', '7')$$, 'curtin'), 'week1: a student cannot answer');

select pg_temp.as_user(:'tutor');
-- wrong answers first: the usual traps
select pg_temp.check(not (curtin_check_answer('c1-intdiv', '7.0') ->> 'correct')::boolean, 'week1: 7.0 (no integer division) is wrong');
select pg_temp.check(not (curtin_check_answer('c1-ptr-diff', '20') ->> 'correct')::boolean, 'week1: 20 (bytes, not elements) is wrong');
select pg_temp.check(not (curtin_check_answer('c1-leak', '80') ->> 'correct')::boolean, 'week1: 80 (counting the freed block) is wrong');
select pg_temp.check(not (curtin_check_answer('m1-bsearch', '19') ->> 'correct')::boolean, 'week1: 19 binary search steps is wrong');
select pg_temp.check(not (curtin_check_answer('m1-cob', '6.6') ->> 'correct')::boolean, 'week1: 6.6 is not 2 decimal places of 6.64');

-- right answers, typed the ways people type them
select pg_temp.check((curtin_check_answer('c1-decl', 'line 7') ->> 'correct')::boolean, 'week1: "line 7" accepted');
select pg_temp.check((curtin_check_answer('c1-intdiv', '6.0') ->> 'correct')::boolean, 'week1: 6.0 accepted');
select pg_temp.check((curtin_check_answer('c1-trace', '22') ->> 'correct')::boolean, 'week1: trace 22 accepted');
select pg_temp.check((curtin_check_answer('c1-ptr-diff', '5') ->> 'correct')::boolean, 'week1: pointer difference 5 accepted');
select pg_temp.check((curtin_check_answer('c1-strbuf', '25') ->> 'correct')::boolean, 'week1: 25 accepted');
select pg_temp.check((curtin_check_answer('c1-leak', '64 bytes') ->> 'correct')::boolean, 'week1: "64 bytes" accepted');
select pg_temp.check((curtin_check_answer('c1-uaf', '14') ->> 'correct')::boolean, 'week1: line 14 accepted');
select pg_temp.check((curtin_check_answer('m1-index', '2^4') ->> 'correct')::boolean, 'week1: 2^4 accepted');
select pg_temp.check((curtin_check_answer('m1-frac', '4') ->> 'correct')::boolean, 'week1: 4 accepted');
select pg_temp.check((curtin_check_answer('m1-log2', '10') ->> 'correct')::boolean, 'week1: 10 accepted');
select pg_temp.check((curtin_check_answer('m1-loglaw', '2') ->> 'correct')::boolean, 'week1: 2 accepted');
select pg_temp.check((curtin_check_answer('m1-logpow', '15') ->> 'correct')::boolean, 'week1: 15 accepted');
select pg_temp.check((curtin_check_answer('m1-cob', '6.64') ->> 'correct')::boolean, 'week1: 6.64 accepted');
select pg_temp.check((curtin_check_answer('m1-bsearch', '20') ->> 'correct')::boolean, 'week1: 20 accepted');
select pg_temp.check((curtin_check_answer('m1-solve', 'x = 8') ->> 'correct')::boolean, 'week1: "x = 8" accepted');

-- XP: the normal rules (one wrong try = 90%), and once only
select pg_temp.check((select xp from curtin_problem_progress where user_id = :'tutor' and problem_key = 'c1-trace') = 20, 'week1: first-try answer pays full XP');
select pg_temp.check((select xp from curtin_problem_progress where user_id = :'tutor' and problem_key = 'c1-ptr-diff') = 14, 'week1: one wrong try pays 90% (14 of 15, rounded)');
select pg_temp.check((curtin_check_answer('c1-trace', '22') ->> 'xp')::int = 0, 'week1: a solved problem pays once');

reset role;
\i supabase/migrations/0053_curtin_week1.sql
select pg_temp.check((select solved_at is not null from curtin_problem_progress where user_id = :'tutor' and problem_key = 'm1-solve'), 'week1: running the update again keeps progress');

-- ---------------------------------------------------------------- 0054: the official study plan
reset role;
-- pretend the course map was made before the plan changed: COMP2005 planned, server hardening XP on ELEC1
update curtin_unit_state set status = 'planned', year = 2, sem = 1 where user_id = :'tutor' and code in ('COMP2005', 'CNCO3003');
update curtin_unit_state set status = 'passed' where user_id = :'tutor' and code = 'ICTE3002';
insert into curtin_xp_events(user_id, kind, ref, amount, unit_code) values (:'tutor', 'problem', 'zz-old-elec', 5, 'ELEC1');
\i supabase/migrations/0054_curtin_official_plan.sql
\i supabase/migrations/0054_curtin_official_plan.sql
select pg_temp.check((select status from curtin_unit_state where user_id = :'tutor' and code = 'COMP2005') = 'not_on_plan', 'plan: COMP2005 is marked not on the plan, not deleted');
select pg_temp.check((select (year, sem) = (2, 1) from curtin_unit_state where user_id = :'tutor' and code = 'CNCO3003'), 'plan: Cloud Computing is in S1 2027');
select pg_temp.check((select status from curtin_unit_state where user_id = :'tutor' and code = 'ICTE3002') = 'passed', 'plan: a unit you changed yourself is left alone');
select pg_temp.check(exists(select 1 from curtin_unit_state where user_id = :'tutor' and code = 'ISEC2002' and year = 2 and sem = 2), 'plan: Server Hardening (ISEC2002) is on the map in S2 2027');
select pg_temp.check(exists(select 1 from curtin_unit_state where user_id = :'tutor' and code = 'ELEC2'), 'plan: the second elective is on the map');
select pg_temp.check(not exists(select 1 from curtin_xp_events where unit_code = 'ELEC1') and not exists(select 1 from curtin_problems where unit_code = 'ELEC1'), 'plan: server hardening XP and problems moved to ISEC2002');
select pg_temp.check((select unit_code from curtin_plan_sessions where key = 'w8d5') = 'CNCO3003', 'plan: week 8 ends with Cloud Computing prep');
