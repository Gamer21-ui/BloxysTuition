-- 0047: the Doomsday Warden set is limited time: one end date (site_settings.limited_ends_at) for every limited item.
-- Runs after heroes_tour.sql, with fresh students.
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
-- the column's default, worked out (the row itself may have been changed by an earlier test)
create or replace function pg_temp.default_end() returns timestamptz language plpgsql as $f$
declare e text; v timestamptz;
begin
  select pg_get_expr(d.adbin, d.adrelid) into e from pg_attrdef d
    join pg_attribute a on a.attrelid = d.adrelid and a.attnum = d.adnum
  where d.adrelid = 'site_settings'::regclass and a.attname = 'limited_ends_at';
  execute 'select ' || e into v;
  return v;
end $f$;

-- applied twice, as Fun might; an end date that was changed survives a re-run
update site_settings set limited_ends_at = '2027-01-06 00:00+04' where id = 1;
\i supabase/migrations/0047_limited_warden.sql
\i supabase/migrations/0047_limited_warden.sql
select pg_temp.check((select limited_ends_at from site_settings where id = 1) = '2027-01-06 00:00+04', 'limited: running the update again keeps a changed end date');
select pg_temp.check(pg_temp.default_end() = '2026-12-31 00:00+04', 'limited: by default it ends at midnight after 30 Dec, Mauritius time');
select pg_temp.check(pg_temp.default_end() = '2026-12-30 20:00+00', 'limited: which is 20:00 UTC on 30 Dec');
select pg_temp.check((select array_agg(code order by code) from shop_items where data ->> 'limited' = 'true')
  = array['warden_armour', 'warden_cloak', 'warden_helm'], 'limited: just the Warden''s helm, armour and cloak');

\set pia '00000000-0000-0000-0000-0000000000d1'
\set raj '00000000-0000-0000-0000-0000000000d2'
insert into auth.users values (:'pia', '{"full_name":"Pia","provider_id":"d1"}'), (:'raj', '{"full_name":"Raj","provider_id":"d2"}');
update profiles set status = 'approved', tier = 'O', coins = 3000 where id in (:'pia', :'raj');

-- on sale until the end
update site_settings set limited_ends_at = now() + interval '1 day' where id = 1;
set role authenticated; select pg_temp.as_user(:'pia');
select buy_item(id) from shop_items where code = 'warden_helm';
reset role;
select pg_temp.check(exists (select 1 from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'pia' and s.code = 'warden_helm'),
  'limited: sells before the end');

-- after the end
update site_settings set limited_ends_at = now() - interval '1 minute' where id = 1;
set role authenticated; select pg_temp.as_user(:'raj');
select pg_temp.check(pg_temp.fails($q$select buy_item(id) from shop_items where code = 'warden_helm'$q$, 'no longer for sale'), 'limited: stops selling at the end');
select pg_temp.check(pg_temp.fails($q$select buy_item(id) from shop_items where code = 'warden_cloak'$q$, 'no longer for sale'), 'limited: the whole Warden set');
select buy_item(id) from shop_items where code = 'voltfox_mask';
reset role;
select pg_temp.check((select coins from profiles where id = :'raj') = 3000 - 300, 'limited: the other heroes still sell, and a refused buy costs nothing');
set role authenticated; select pg_temp.as_user(:'pia');
select equip_item('face_acc', 'warden_helm');
reset role;
select pg_temp.check((select blocky ->> 'face_acc' from profiles where id = :'pia') = 'warden_helm'
  and exists (select 1 from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'pia' and s.code = 'warden_helm'),
  'limited: owners keep it and can still wear it');

-- no end date: on sale again
update site_settings set limited_ends_at = null where id = 1;
set role authenticated; select pg_temp.as_user(:'raj');
select buy_item(id) from shop_items where code = 'warden_cloak';
reset role;
select pg_temp.check(exists (select 1 from user_items u join shop_items s on s.id = u.item_id where u.user_id = :'raj' and s.code = 'warden_cloak'),
  'limited: no end date means it sells');

-- back to the default; students can read it (the shop shows the countdown from it)
update site_settings set limited_ends_at = '2026-12-31 00:00+04' where id = 1;
set role authenticated; select pg_temp.as_user(:'pia');
select pg_temp.check((select limited_ends_at from site_settings) = '2026-12-31 00:00+04', 'limited: students can read the end date');
reset role;
