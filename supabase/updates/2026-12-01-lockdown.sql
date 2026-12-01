-- Security hardening (1 Dec 2026): signed-out visitors can no longer call any database function. Nothing changes for signed-in students, the tutor or the server. Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Defence in depth: signed-out visitors (the "anon" role) can't call any of our database functions.
-- Every function already checks the login itself, so nothing changes for students; this just removes
-- a whole category of things an attacker could even try. is_approved / is_tutor / is_live stay callable
-- because the row-level security rules use them.
do $$
declare f record;
begin
  for f in
    select p.oid::regprocedure as sig, has_function_privilege('authenticated', p.oid, 'execute') as auth_ok,
           has_function_privilege('service_role', p.oid, 'execute') as svc_ok
    from pg_proc p join pg_namespace n on n.oid = p.pronamespace
    where n.nspname = 'public' and p.prokind = 'f'
      and p.proname not in ('is_approved', 'is_tutor', 'is_live')
  loop
    execute format('revoke execute on function %s from anon, public', f.sig);
    -- signed-in users keep exactly the access they had before
    if f.auth_ok then execute format('grant execute on function %s to authenticated', f.sig); end if;
    -- and the server (service role) keeps everything it could call
    if f.svc_ok then execute format('grant execute on function %s to service_role', f.sig); end if;
  end loop;
end $$;
-- functions created later don't get anon access by default either
alter default privileges in schema public revoke execute on functions from anon, public;
