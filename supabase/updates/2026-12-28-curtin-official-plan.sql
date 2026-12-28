-- curtin-official-plan (2026-12-28). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0054_curtin_official_plan.sql: match the course map to Fun's official study plan from the registrar (Dec 2026).
-- The catalogue itself (unit years, semesters, ISEC2002, ELEC2, week 8 cloud prep) is in 0051, which is safe to run
-- again. This file does what re-running 0051 can't:
--   1. allows the new 'not_on_plan' status on an existing course map table,
--   2. moves anything already earned on the old elective slot (ELEC1, which held the Server Hardening notes) to
--      ISEC2002,
--   3. moves units you haven't touched yet (still 'planned') to their official semester; anything you've marked
--      enrolled, passed, failed or exempt is left as you set it.
-- Run after 0051 (and 0052, 0053). Safe to run twice.

alter table curtin_unit_state drop constraint if exists curtin_unit_state_status_check;
alter table curtin_unit_state add constraint curtin_unit_state_status_check
  check (status in ('planned', 'enrolled', 'passed', 'failed', 'exempt', 'not_on_plan'));

-- server hardening content now lives under its real code
update curtin_problems set unit_code = 'ISEC2002' where unit_code = 'ELEC1';
update curtin_milestones set unit_code = 'ISEC2002' where unit_code = 'ELEC1';
update curtin_practice set unit_code = 'ISEC2002' where unit_code = 'ELEC1';
update curtin_xp_events set unit_code = 'ISEC2002' where unit_code = 'ELEC1';

-- every course map gets a row for the new units (curtin_init does this too on the next visit)
insert into curtin_unit_state(user_id, code, year, sem, status, mark)
select s.user_id, u.code, u.year, u.sem, u.start_status, u.start_mark
from curtin_settings s cross join curtin_units u
on conflict do nothing;

-- untouched units follow the official plan
update curtin_unit_state st set year = u.year, sem = u.sem, status = u.start_status, updated_at = now()
from curtin_units u
where st.code = u.code and st.status = 'planned'
  and (st.year, st.sem, st.status) is distinct from (u.year, u.sem, u.start_status);
