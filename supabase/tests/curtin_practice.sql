-- 0052: Curtin practice tracks. Runs after curtin.sql. Every easy cheat must fail; XP only through the functions.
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
create or replace function pg_temp.kxp(u uuid, k text) returns int language sql as $$
  select coalesce(sum(amount), 0)::int from curtin_xp_events where user_id = u and kind = k $$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set stu '00000000-0000-0000-0000-00000000cc01'
\set reflect 'I built the simulator over three evenings. The hardest part was agreeing on the simulated clock between the loader and CPU threads; a barrier fixed it. Valgrind was clean after fixing one leak in the job list.'

\i supabase/migrations/0052_curtin_practice.sql
select pg_temp.check((select count(*) from curtin_practice where track = 'assignment') >= 10, 'practice: assignments seeded');
select pg_temp.check(not exists(select 1 from curtin_practice where track = 'assignment'
  and (select sum(w) from unnest(weights) w) <> 100), 'practice: every rubric adds up to 100');
select pg_temp.check(not exists(select 1 from curtin_practice p where kind = 'check'
  and not exists(select 1 from curtin_practice_keys k where k.practice_key = p.key)), 'practice: every check question has a key');

-- students are locked out
set role authenticated; select pg_temp.as_user(:'stu');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_start('os-a1')$$, 'owner only'), 'practice: a student cannot start an assignment');
select pg_temp.check((select count(*) from curtin_practice) = 0, 'practice: a student sees no practice items');
reset role;

-- ---------------------------------------------------------------- assignments
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', '$$ || :'reflect' || $$', '{4,4,4,4,4}')$$, 'press Start'),
  'practice: submitting without Start is refused');
select curtin_assignment_start('os-a1');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', '$$ || :'reflect' || $$', '{4,4,4,4,4}')$$, 'at least 8 hours'),
  'practice: submitting right after Start is refused (min hours)');
select pg_temp.check(pg_temp.fails('select * from curtin_practice_keys', 'permission denied'), 'practice: answer keys hidden from the API');
select pg_temp.check(pg_temp.fails($$update curtin_practice_progress set started_at = now() - interval '9 hours'$$, 'permission denied'),
  'practice: the start time cannot be moved back from the browser');
reset role;
update curtin_practice_progress set started_at = now() - interval '9 hours' where user_id = :'tutor' and practice_key = 'os-a1';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', 'too short', '{4,4,4,4,4}')$$, '150 characters'),
  'practice: a real reflection is needed');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', '$$ || :'reflect' || $$', '{4,4,4}')$$, 'every rubric'),
  'practice: every criterion must be marked');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', '$$ || :'reflect' || $$', '{4,4,4,4,9}')$$, '0 to 4'),
  'practice: marks stay 0-4');
-- weights 30,25,15,10,20 with marks 2,2,2,2,2 = 50% of 300 = 150
select pg_temp.check((curtin_assignment_submit('os-a1', 'https://github.com/x/y', :'reflect', '{2,2,2,2,2}') ->> 'xp')::int = 150,
  'practice: XP follows the rubric score (50% of 300)');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a1', 'https://github.com/x/y', '$$ || :'reflect' || $$', '{4,4,4,4,4}')$$, '24 hours'),
  'practice: resubmitting needs 24 hours');
reset role;
update curtin_practice_progress set submitted_at = now() - interval '25 hours' where user_id = :'tutor' and practice_key = 'os-a1';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_assignment_submit('os-a1', 'https://github.com/x/y', :'reflect', '{4,4,4,4,4}') ->> 'xp')::int = 150,
  'practice: a better resubmission pays only the improvement');
reset role;
update curtin_practice_progress set submitted_at = now() - interval '25 hours' where user_id = :'tutor' and practice_key = 'os-a1';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_assignment_submit('os-a1', 'https://github.com/x/y', :'reflect', '{1,1,1,1,1}') ->> 'xp')::int = 0,
  'practice: a worse resubmission pays nothing and takes nothing back');
select pg_temp.check(pg_temp.kxp(:'tutor', 'assignment') = 300, 'practice: assignment XP never passes its maximum');
-- one assignment submission a day
select curtin_assignment_start('os-a2');
reset role;
update curtin_practice_progress set started_at = now() - interval '7 hours' where user_id = :'tutor' and practice_key = 'os-a2';
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails($$select curtin_assignment_submit('os-a2', 'https://github.com/x/z', '$$ || :'reflect' || $$', '{4,4,4,4,4}')$$, 'one assignment submission a day'),
  'practice: one assignment submission a day');

-- ---------------------------------------------------------------- exam check questions
select pg_temp.check(not (curtin_exam_check('osx-srtf', '4') ->> 'correct')::boolean, 'exam: a wrong answer is wrong');
select pg_temp.check((curtin_exam_check('osx-srtf', '3') ->> 'xp')::int = 19, 'exam: right after one wrong try pays 75% (19 of 25)');
select pg_temp.check((curtin_exam_check('osx-srtf', '3') ->> 'xp')::int = 0, 'exam: pays once');
select curtin_exam_reveal('osx-opt');
select pg_temp.check((curtin_exam_check('osx-opt', '7') ->> 'xp')::int = 0, 'exam: no XP after looking at the model answer');
select pg_temp.check((curtin_exam_check('netx-crc', '1110') ->> 'correct')::boolean, 'exam: bit strings checked');
select pg_temp.check((curtin_exam_check('netx-mask21', '255.255.248.0') ->> 'correct')::boolean, 'exam: dotted masks checked');
select pg_temp.check((curtin_exam_check('osx-need', '(7, 4, 3)') ->> 'correct')::boolean, 'exam: tuples checked without brackets and commas');

-- ---------------------------------------------------------------- exam written questions
select pg_temp.check(pg_temp.fails($$select curtin_exam_reveal('osx-thread')$$, 'attempt first'), 'exam: no peeking before an attempt');
select pg_temp.check(pg_temp.fails($$select curtin_exam_attempt('osx-thread', 'idk')$$, '30 characters'), 'exam: a real attempt is needed');
select curtin_exam_attempt('osx-thread', 'A process has its own memory; threads share the memory of their process.');
select curtin_exam_reveal('osx-thread');
select pg_temp.check(pg_temp.fails($$select curtin_exam_attempt('osx-thread', 'A better answer written after reading the model answer.')$$, 'locked'),
  'exam: the attempt is locked after the reveal');
select pg_temp.check((curtin_exam_selfmark('osx-thread', 'part') ->> 'xp')::int = 10, 'exam: part marks pay half (10 of 20)');
select pg_temp.check((curtin_exam_selfmark('osx-thread', 'full') ->> 'xp')::int = 0, 'exam: a self-mark is final');
select pg_temp.check(pg_temp.fails($$select curtin_exam_selfmark('osx-coffman', 'full')$$, 'model answer first'), 'exam: no self-mark without the reveal');
reset role;
-- daily cap: top today's exam XP up to 145
insert into curtin_xp_events(user_id, amount, kind, ref)
select :'tutor', 145 - curtin_exam_xp_today(:'tutor'), 'exam', 'filler-cap-test' where curtin_exam_xp_today(:'tutor') < 145;
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_exam_check('osx-eat', '120') ->> 'xp')::int = 5, 'exam: 150 exam XP a day at most');
reset role;
delete from curtin_xp_events where user_id = :'tutor' and ref = 'filler-cap-test';

-- ---------------------------------------------------------------- Red Hat labs
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check(pg_temp.fails($$select curtin_lab_submit('rh-tools', 'done')$$, '60+ characters'), 'lab: real output is needed');
select pg_temp.check((curtin_lab_submit('rh-setup', 'NAME="AlmaLinux" VERSION="10.0" ... lsblk shows sda, sdb, sdc; 2 CPUs') ->> 'xp')::int = 40, 'lab: a lab pays its XP');
select pg_temp.check((curtin_lab_submit('rh-setup', 'NAME="AlmaLinux" VERSION="10.0" ... lsblk shows sda, sdb, sdc; 2 CPUs') ->> 'xp')::int = 0, 'lab: pays once');
select curtin_lab_submit('rh-tools', 'big-etc.txt 41 lines, shell-users.txt 3 lines, hard link survives delete, soft link broken');
select curtin_lab_submit('rh-software', 'repolist shows the local ISO repo; httpd and tmux installed; history undo worked; flathub added');
select pg_temp.check(pg_temp.fails($$select curtin_lab_submit('rh-scripts', 'usage printed and exit 1; root and nobody found, nosuchuser missing, exit 2')$$, '3 labs'),
  'lab: 3 labs a day at most');
select pg_temp.check((select unit_code from curtin_xp_events where kind = 'lab' limit 1) is null, 'lab: lab XP belongs to no unit');
reset role;

-- ---------------------------------------------------------------- the update again keeps progress
select coalesce(sum(amount), 0) as xp_before from curtin_xp_events where user_id = :'tutor' \gset
\i supabase/migrations/0052_curtin_practice.sql
select pg_temp.check((select coalesce(sum(amount), 0) from curtin_xp_events where user_id = :'tutor') = :xp_before, 'practice: running the update again keeps XP');
set role authenticated; select pg_temp.as_user(:'tutor');
select pg_temp.check((curtin_stats() -> 'unit_max' ->> 'COMP2006')::int > 1000, 'practice: assignments count in a unit''s XP available');
reset role;
