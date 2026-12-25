-- The Christmas present (supabase/updates/2026-12-25-christmas-present.sql): 20 tokens per approved student, once.
-- Runs last, with two fresh students.
\set ON_ERROR_STOP 1
reset role;
select set_config('request.jwt.claim.sub', '', false);
create or replace function pg_temp.check(ok boolean, msg text) returns void language plpgsql as $f$
begin if not coalesce(ok, false) then raise exception 'FAILED: %', msg; end if; raise notice 'ok: %', msg; end $f$;

\set tutor '00000000-0000-0000-0000-000000000001'
\set holly '00000000-0000-0000-0000-0000000000f4'
\set late '00000000-0000-0000-0000-0000000000f5'
insert into auth.users values (:'holly', '{"full_name":"Holly","provider_id":"f4"}'), (:'late', '{"full_name":"Noel","provider_id":"f5"}');
update profiles set status = 'approved' where id = :'holly';   -- Noel is still waiting for approval
select token_balance(:'holly') as holly_before, token_balance(:'tutor') as tutor_before \gset

\i supabase/updates/2026-12-25-christmas-present.sql
\i supabase/updates/2026-12-25-christmas-present.sql
select pg_temp.check(token_balance(:'holly') = :holly_before + 20
  and (select count(*) from notifications where user_id = :'holly' and title = '🎁 Merry Christmas! +20 tokens' and link = '/shop') = 1
  and (select created_by = :'tutor' and source = 'tutor_grant' and note like 'Merry Christmas%' from token_ledger
       where user_id = :'holly' and request_id = 'tutor-grant:christmas-present-2026'),
  'run twice: 20 tokens and one notification, once, as a grant from the tutor');
select pg_temp.check(not exists (select 1 from profiles p where p.role = 'student' and p.status = 'approved'
    and (select count(*) from token_ledger t where t.user_id = p.id and t.request_id = 'tutor-grant:christmas-present-2026') <> 1),
  'every approved student has it exactly once');
select pg_temp.check(token_balance(:'late') = 0 and token_balance(:'tutor') = :tutor_before
  and not exists (select 1 from token_ledger t join profiles p on p.id = t.user_id
                  where t.request_id = 'tutor-grant:christmas-present-2026' and (p.role <> 'student' or p.status <> 'approved')),
  'not for the tutor or students still waiting for approval');
update profiles set status = 'approved' where id = :'late';
\i supabase/updates/2026-12-25-christmas-present.sql
select pg_temp.check(token_balance(:'late') = 20 and token_balance(:'holly') = :holly_before + 20,
  'approved later: theirs on the next run, and nobody gets it twice');
