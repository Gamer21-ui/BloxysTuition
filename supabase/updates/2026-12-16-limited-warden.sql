-- limited-warden (2026-12-16). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0047: the Doomsday Warden set becomes limited time.
-- One setting ends every limited-time shop item: site_settings.limited_ends_at. Items with data.limited = true
-- (the Warden Helm, Armour and Cloak) stop selling then; anyone who already owns one keeps it and can still wear it.
-- Default: the end of 30 Dec 2026 in Mauritius, i.e. 00:00 on 31 Dec Mauritius time (UTC+4) = 20:00 UTC on 30 Dec.
--   Move the end:  update site_settings set limited_ends_at = '2027-01-06 00:00+04' where id = 1;
--   No end:        update site_settings set limited_ends_at = null where id = 1;
-- Safe to run twice: an end date you've changed is kept.

alter table site_settings add column if not exists limited_ends_at timestamptz default '2026-12-31 00:00:00+04';

-- the limited-time items: the Doomsday Warden's helm, armour and cloak
update shop_items set data = data || '{"limited": true}'::jsonb
where data ->> 'pack' = 'doomsday' and data ->> 'hero' = 'warden' and data ->> 'limited' is distinct from 'true';

-- buy_item (0017's version) + limited-time items stop selling at site_settings.limited_ends_at
create or replace function buy_item(p_item uuid) returns jsonb
language plpgsql security definer set search_path = public as $$
declare it shop_items%rowtype; prof profiles%rowtype; held int;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  select * into it from shop_items where id = p_item and active and not tutor_only and not reward_only;
  if not found then raise exception 'item not available'; end if;
  -- null end date: no end
  if it.data ->> 'limited' = 'true' and now() >= (select limited_ends_at from site_settings where id = 1) then
    raise exception 'this limited-time item is no longer for sale';
  end if;
  select * into prof from profiles where id = auth.uid() for update;
  if unlock_level(prof.xp, prof.prestige) < it.min_level then raise exception 'reach level % to unlock this', it.min_level; end if;
  if prof.coins < it.price then raise exception 'not enough coins'; end if;
  if it.kind = 'streak_freeze' then
    if prof.streak_freezes >= 2 then raise exception 'you can only hold 2 streak freezes'; end if;
    update profiles set coins = coins - it.price, streak_freezes = streak_freezes + 1 where id = prof.id;
  elsif it.kind = 'powerup' then
    select coalesce(qty, 0) into held from user_powerups where user_id = prof.id and code = it.code;
    if coalesce(held, 0) >= 2 then raise exception 'you can only hold 2 of these'; end if;
    insert into user_powerups(user_id, code, qty) values (prof.id, it.code, 1)
    on conflict (user_id, code) do update set qty = user_powerups.qty + 1;
    update profiles set coins = coins - it.price where id = prof.id;
  else
    if exists (select 1 from user_items where user_id = prof.id and item_id = it.id) then raise exception 'you already own this'; end if;
    insert into user_items(user_id, item_id) values (prof.id, it.id);
    update profiles set coins = coins - it.price where id = prof.id;
  end if;
  insert into xp_events(user_id, amount, coins, reason, ref) values (prof.id, 0, -it.price, 'shop', it.code);
  return jsonb_build_object('coins', prof.coins - it.price, 'kind', it.kind, 'code', it.code);
end $$;

-- ================================================================ check: the last result should read installed = true
select exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'limited_ends_at')
  and (select count(*) from shop_items where data ->> 'limited' = 'true') = 3
  and pg_get_functiondef('buy_item(uuid)'::regprocedure) like '%limited_ends_at%' as installed,
  (select limited_ends_at at time zone 'Indian/Mauritius' from site_settings where id = 1) as ends_mauritius_time;
