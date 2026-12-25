-- 0051: the Curtin study section. Only the tutor (Fun) can see or earn anything; XP comes only through the
-- functions, once per thing, never early. Runs after tutor_events.sql.
\set ON_ERROR_STOP 1
reset role;
select set_config('request.jwt.claim.sub', '', false);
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
create or replace function pg_temp.cxp(u uuid) returns int language sql as $$
  select coalesce(sum(amount), 0)::int from curtin_xp_events where user_id = u $$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set stu '00000000-0000-0000-0000-00000000cc01'
insert into auth.users values (:'stu', '{"full_name":"Cleo","provider_id":"c1"}');
update profiles set status = 'approved', tier = 'O' where id = :'stu';

-- ---------------------------------------------------------------- the update runs twice and keeps progress
\i supabase/migrations/0051_curtin.sql
select pg_temp.check((select count(*) from curtin_units) = 24, 'curtin: 24 units in the catalogue');
select pg_temp.check((select count(*) from curtin_plan_sessions) = 48, 'curtin: 48 plan sessions (8 weeks x 6 days)');
select pg_temp.check(not exists(select 1 from curtin_problems p where p.kind = 'answer'
  and not exists(select 1 from curtin_problem_keys k where k.problem_key = p.key)), 'curtin: every answer problem has a key');

-- ---------------------------------------------------------------- students are locked out completely
set role authenticated; select pg_temp.as_user(:'stu');
select pg_temp.check(pg_temp.fails('select curtin_init()', 'owner only'), 'curtin: a student cannot start the section');
select pg_temp.check(pg_temp.fails('select curtin_stats()', 'owner only'), 'curtin: a student cannot read stats');
select pg_temp.check(pg_temp.fails($$select curtin_complete_session('w1d1', 'main')$$, 'owner only'), 'curtin: a student cannot tick a session');
select pg_temp.check((select count(*) from curtin_units) = 0, 'curtin: a student sees no units (RLS)');
select pg_temp.check((select count(*) from curtin_problems) = 0, 'curtin: a student sees no problems (RLS)');
reset role;

-- ---------------------------------------------------------------- first visit
set role authenticated; select pg_temp.as_user(:'tutor');
select curtin_init();
select curtin_init();
select pg_temp.check((select count(*) from curtin_unit_state) = 24, 'curtin: init makes one course map row per unit, once');
select pg_temp.check((select mark from curtin_unit_state where code = 'COMP1005') = 99, 'curtin: Year 1 marks start filled in');
select pg_temp.check(pg_temp.fails('select * from curtin_problem_keys', 'permission denied'), 'curtin: the answer keys are hidden even from the owner through the API');
select pg_temp.check(pg_temp.fails($$insert into curtin_xp_events(user_id, amount, kind, ref) values ('00000000-0000-0000-0000-000000000001', 9999, 'session', 'x')$$, 'permission denied'),
  'curtin: the owner cannot insert XP directly');
select pg_temp.check(pg_temp.fails($$update curtin_xp_events set amount = 9999 where user_id = '00000000-0000-0000-0000-000000000001'$$, 'permission denied'),
  'curtin: the owner cannot edit XP rows');
select pg_temp.check(pg_temp.fails($$insert into curtin_session_done(user_id, session_key, part, done_on) values ('00000000-0000-0000-0000-000000000001', 'w1d1', 'main', current_date)$$, 'permission denied'),
  'curtin: the owner cannot mark sessions done directly');
select pg_temp.check(pg_temp.fails($$select curtin_award('00000000-0000-0000-0000-000000000001', 500, 'session', 'free', null)$$, 'permission denied'),
  'curtin: the award function cannot be called from the API');
-- course map edits: allowed columns only, with checks
update curtin_unit_state set year = 2, sem = 2, status = 'enrolled' where code = 'COMP2006';
select pg_temp.check((select sem from curtin_unit_state where code = 'COMP2006') = 2, 'curtin: a unit can be moved to another semester');
select pg_temp.check(pg_temp.fails($$update curtin_unit_state set mark = 140 where code = 'COMP2006'$$, 'check'), 'curtin: marks stay 0-100');
select pg_temp.check(pg_temp.fails($$update curtin_unit_state set user_id = '00000000-0000-0000-0000-00000000cc01' where code = 'COMP2006'$$, 'permission denied'),
  'curtin: a course map row cannot be handed to someone else');
update curtin_unit_state set year = 2, sem = 1, status = 'planned' where code = 'COMP2006';
reset role;

-- ---------------------------------------------------------------- sessions: today ok, future blocked, once only
-- move the plan so w1d3 is today: w1d1 two days ago, w1d4 tomorrow
update curtin_settings set plan_start = today_local() - 2 where user_id = :'tutor';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_complete_session('w1d3', 'main') ->> 'xp')::int = 40, 'curtin: today''s session pays 40 XP');
select pg_temp.check((curtin_complete_session('w1d3', 'main') ->> 'already')::boolean, 'curtin: ticking it again pays nothing');
select pg_temp.check((curtin_complete_session('w1d3', 'maths') ->> 'xp')::int = 15, 'curtin: the maths part pays 15 XP');
select pg_temp.check(pg_temp.fails($$select curtin_complete_session('w1d4', 'main')$$, 'not yet'), 'curtin: tomorrow''s session is blocked');
select pg_temp.check(pg_temp.fails($$select curtin_complete_session('w8d6', 'main')$$, 'not yet'), 'curtin: a session weeks away is blocked');
select pg_temp.check(pg_temp.fails($$select curtin_complete_session('w99d1', 'main')$$, 'unknown session'), 'curtin: made-up sessions are rejected');
select pg_temp.check(pg_temp.fails($$select curtin_complete_session('w1d1', 'bonus')$$, 'main or maths'), 'curtin: made-up parts are rejected');
select pg_temp.check((curtin_complete_session('w1d1', 'main') ->> 'xp')::int = 40, 'curtin: 2 days late still pays full XP');
select pg_temp.check(pg_temp.fails($$select curtin_set_start('2027-01-10')$$, 'locked'), 'curtin: the start date locks after the first tick');
select pg_temp.check(pg_temp.cxp(:'tutor') = 95, 'curtin: XP so far is 40 + 15 + 40');
reset role;
update curtin_settings set plan_start = today_local() - 12 where user_id = :'tutor';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_complete_session('w1d2', 'main') ->> 'xp')::int = 20, 'curtin: more than 2 days late pays half');
reset role;
update curtin_settings set plan_start = today_local() - 2 where user_id = :'tutor';

-- ---------------------------------------------------------------- answer problems
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(not (curtin_check_answer('os-fcfs', '9') ->> 'correct')::boolean, 'curtin: a wrong answer is wrong');
select pg_temp.check((curtin_check_answer('os-fcfs', ' 8.75 ms ') ->> 'xp')::int = 27, 'curtin: right answer after 1 wrong try pays 90% (27 of 30)');
select pg_temp.check((curtin_check_answer('os-fcfs', '8.75') ->> 'xp')::int = 0, 'curtin: a solved problem pays once');
select pg_temp.check(curtin_reveal_hint('net-hosts', 1) = 1, 'curtin: hint 1 opens');
select pg_temp.check(pg_temp.fails($$select curtin_reveal_hint('net-hosts', 3)$$, 'open hint 2 first'), 'curtin: hints open in order');
select pg_temp.check(curtin_reveal_hint('net-hosts', 1) = 1, 'curtin: re-reading hint 1 costs nothing more');
select pg_temp.check((curtin_check_answer('net-hosts', '62') ->> 'xp')::int = 16, 'curtin: one hint costs 20% (16 of 20)');
select pg_temp.check((curtin_check_answer('net-handshake', 'SYN, SYN-ACK, ACK') ->> 'correct')::boolean, 'curtin: answers are compared without case, spaces or hyphens');
select pg_temp.check((curtin_check_answer('os-page-table', '2^20') ->> 'correct')::boolean, 'curtin: a written-out power is accepted');
select pg_temp.check((curtin_check_answer('net-nyquist', '12000bps') ->> 'correct')::boolean, 'curtin: a number with a unit is accepted');
select pg_temp.check((curtin_check_answer('net-shannon', '29900') ->> 'correct')::boolean, 'curtin: a rounded answer inside the tolerance is accepted');
select pg_temp.check((curtin_check_answer('hci-contrast', '4.5:1') ->> 'correct')::boolean, 'curtin: a ratio answer is accepted');
-- every answer form the notes suggest is accepted (later units)
select pg_temp.check((curtin_check_answer('cs-twos', '1111 1011') ->> 'correct')::boolean, 'curtin: bits with a space are accepted');
select pg_temp.check((curtin_check_answer('cs-float', '0x40B80000') ->> 'correct')::boolean, 'curtin: hex answers ignore case');
select pg_temp.check((curtin_check_answer('db-nf', '2NF') ->> 'correct')::boolean, 'curtin: 2NF accepted');
select pg_temp.check((curtin_check_answer('nd-series', '99.0025%') ->> 'correct')::boolean, 'curtin: a percentage with % is accepted');
select pg_temp.check((curtin_check_answer('nd-summary', '10.4.4.0/22') ->> 'correct')::boolean, 'curtin: a summary route is accepted');
select pg_temp.check((curtin_check_answer('nd-acl', 'Denied.') ->> 'correct')::boolean, 'curtin: a full stop at the end is ignored');

-- brute force: 6 tries a day
select curtin_check_answer('os-lru', '1'); select curtin_check_answer('os-lru', '2'); select curtin_check_answer('os-lru', '3');
select curtin_check_answer('os-lru', '4'); select curtin_check_answer('os-lru', '5'); select curtin_check_answer('os-lru', '6');
select pg_temp.check(pg_temp.fails($$select curtin_check_answer('os-lru', '9')$$, '6 tries today'), 'curtin: guessing stops after 6 tries a day');
select pg_temp.check(pg_temp.fails($$select curtin_check_answer('c-build-list', 'x')$$, 'unknown answer problem'), 'curtin: build problems cannot be answered as text');
reset role;
-- next day: the floor of 30% after many wrong tries
update curtin_problem_progress set tries_day = today_local() - 1 where user_id = :'tutor' and problem_key = 'os-lru';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_check_answer('os-lru', '9') ->> 'xp')::int = 14, 'curtin: 6 wrong tries leave 40% (14 of 35)');

-- ---------------------------------------------------------------- build problems
select pg_temp.check(pg_temp.fails($$select curtin_submit_build('c-build-list', 'done')$$, 'at least 40'), 'curtin: a build needs a real note');
select pg_temp.check((curtin_submit_build('c-build-list', 'Wrote list.c with push, pop and free; valgrind shows 0 leaks.') ->> 'xp')::int = 60, 'curtin: a build pays its XP');
select pg_temp.check((curtin_submit_build('c-build-list', 'Wrote list.c with push, pop and free; valgrind shows 0 leaks.') ->> 'xp')::int = 0, 'curtin: a build pays once');
select curtin_submit_build('c-build-marks', 'Marks program reads the CSV with fgets and sscanf, sorts with qsort.');
select curtin_submit_build('c-build-make', 'Makefile with clean target, found the off-by-one with gdb watch.');
select curtin_submit_build('usp-build-runner', 'Runner forks, execvp, waits and prints WEXITSTATUS for each command.');
select pg_temp.check(pg_temp.fails($$select curtin_submit_build('usp-build-pipe', 'Pipe between ls and wc with dup2 in both children, closed all ends.')$$, '4 builds'),
  'curtin: at most 4 builds a day');

-- ---------------------------------------------------------------- milestones
select pg_temp.check(pg_temp.fails($$select curtin_complete_milestone('shell-2', 'https://github.com/x/y/commit/1', 'Fork exec wait works with exit codes shown.')$$, 'earlier milestones'),
  'curtin: milestones go in order');
select pg_temp.check(pg_temp.fails($$select curtin_complete_milestone('shell-1', 'javascript:alert(1)', 'Read loop and cd, exit builtins working well.')$$, 'https'),
  'curtin: proof must be an https link');
select pg_temp.check((curtin_complete_milestone('shell-1', 'https://github.com/x/y/commit/1', 'Read loop and cd, exit builtins working well.') ->> 'xp')::int = 80, 'curtin: milestone 1 pays 80');
select pg_temp.check((curtin_complete_milestone('shell-2', 'https://github.com/x/y/commit/2', 'Fork exec wait works with exit codes shown.') ->> 'xp')::int = 100, 'curtin: milestone 2 pays 100');
select pg_temp.check(pg_temp.fails($$select curtin_complete_milestone('lab-1', 'https://example.com/diagram.png', 'Drew the home network with every IP address.')$$, '2 milestones'),
  'curtin: at most 2 milestones a day');

-- ---------------------------------------------------------------- stats
select pg_temp.check((curtin_stats() ->> 'streak')::int = 1, 'curtin: a streak of 1 after today');
select pg_temp.check((curtin_stats() ->> 'xp')::int = pg_temp.cxp(:'tutor'), 'curtin: stats XP matches the XP rows');
select pg_temp.check((curtin_stats() -> 'unit_max' ->> 'COMP2006')::int > 0, 'curtin: each deep unit has XP available');
reset role;
-- streak across a rest Sunday: fill the 6 days before today except the last Sunday
delete from curtin_days where user_id = :'tutor';
insert into curtin_days(user_id, day)
select :'tutor', d::date from generate_series(today_local() - 8, today_local(), interval '1 day') d
where extract(isodow from d) <> 7;
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_stats() ->> 'streak')::int = (select count(*) from generate_series(today_local() - 8, today_local(), interval '1 day') d
  where extract(isodow from d) <> 7), 'curtin: a skipped Sunday does not break the streak');
select pg_temp.check((curtin_stats() ->> 'best_streak')::int >= (curtin_stats() ->> 'streak')::int, 'curtin: best streak is at least the current one');
reset role;
delete from curtin_days where user_id = :'tutor' and day = today_local() - 1 and extract(isodow from today_local() - 1) <> 7;
delete from curtin_days where user_id = :'tutor' and day = today_local() - 2 and extract(isodow from today_local() - 1) = 7;
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_stats() ->> 'streak')::int = 1, 'curtin: a missed weekday breaks the streak');
reset role;

-- ---------------------------------------------------------------- the update again keeps everything
select pg_temp.cxp(:'tutor') as xp_before \gset
\i supabase/migrations/0051_curtin.sql
select pg_temp.check(pg_temp.cxp(:'tutor') = :xp_before, 'curtin: running the update again keeps XP');
select pg_temp.check((select count(*) from curtin_unit_state where user_id = :'tutor') = 24, 'curtin: running the update again keeps the course map');
