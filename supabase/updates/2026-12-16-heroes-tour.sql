-- heroes-tour (2026-12-16). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0046: the Doomsday Heroes pack and the update tour.
--  * a new avatar slot, "suit", and 20 hero items (8 original heroes: masks, suits, and capes for the top four),
--    priced by how strong the hero is, inside the shop's price bands (0038)
--  * the update tour students see once: their progress (update_tours), 14 starter tokens paid once after they link
--    the Roblox game (token source 'starter', economy rule starter_tokens), and the game link the tour opens
--    (site_settings.roblox_game_url, set on Tutor HQ)
-- Safe to run twice.

-- ================================================================ the suit slot
alter table shop_items drop constraint if exists shop_items_kind_check;
alter table shop_items add constraint shop_items_kind_check
  check (kind in ('title', 'name_style', 'frame', 'hat', 'pattern', 'streak_freeze', 'face_acc', 'back', 'powerup', 'suit'));

-- same as 0008, plus 'suit' (like hats and face items, it lives in profiles.blocky)
create or replace function equip_item(p_kind text, p_code text) returns void
language plpgsql security definer set search_path = public as $$
declare it shop_items%rowtype;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  if p_kind not in ('title', 'name_style', 'frame', 'hat', 'pattern', 'face_acc', 'back', 'suit') then raise exception 'bad kind'; end if;
  if p_code is not null then
    select s.* into it from shop_items s
    where s.code = p_code and s.kind = p_kind
      and ((s.tutor_only and is_tutor())
           or exists (select 1 from user_items u where u.item_id = s.id and u.user_id = auth.uid()));
    if not found then raise exception 'you do not own this'; end if;
  end if;
  if p_kind = 'title' then update profiles set title = it.data->>'text' where id = auth.uid();
  elsif p_kind = 'name_style' then update profiles set name_style = p_code where id = auth.uid();
  elsif p_kind = 'frame' then update profiles set frame = p_code where id = auth.uid();
  else update profiles set blocky = blocky || jsonb_build_object(p_kind, coalesce(p_code, 'none')) where id = auth.uid();
  end if;
end $$;

-- ================================================================ the Doomsday Heroes pack
-- Price per item by hero: the Doomsday hero 500, the legendary heroes 470-490 (450 for Tidebreaker), the rest 180-300.
-- The shop's own "legendary" band is 1000-1300 coins and level 10, so the legendary heroes' items are shop-rarity epic;
-- the pack shows each hero's rank (Doomsday / Legendary / Hero) itself.
insert into shop_items(code, kind, name, description, price, rarity, min_level, data, sort, active)
values
  ('warden_helm',       'face_acc', 'Warden Helm',       'Doomsday Heroes: obsidian helm with an ember visor.',             500, 'epic',   1, '{"pack":"doomsday","hero":"warden"}',      300, true),
  ('warden_armour',     'suit',     'Warden Armour',     'Doomsday Heroes: ember-cracked armour with the last hourglass.', 500, 'epic',   1, '{"pack":"doomsday","hero":"warden"}',      301, true),
  ('warden_cloak',      'back',     'Warden Cloak',      'Doomsday Heroes: high-collared cloak with a burning hem.',        500, 'epic',   1, '{"pack":"doomsday","hero":"warden"}',      302, true),
  ('anvilstar_visor',   'face_acc', 'Anvilstar Visor',   'Doomsday Heroes: star-crowned helm with a molten visor.',        490, 'epic',   1, '{"pack":"doomsday","hero":"anvilstar"}',   303, true),
  ('anvilstar_suit',    'suit',     'Anvilstar Suit',    'Doomsday Heroes: navy armour with glowing seams.',               490, 'epic',   1, '{"pack":"doomsday","hero":"anvilstar"}',   304, true),
  ('anvilstar_mantle',  'back',     'Anvilstar Mantle',  'Doomsday Heroes: a starlit mantle trimmed in gold.',             490, 'epic',   1, '{"pack":"doomsday","hero":"anvilstar"}',   305, true),
  ('riftwalker_cowl',   'face_acc', 'Riftwalker Cowl',   'Doomsday Heroes: violet hood split by a rift.',                  470, 'epic',   1, '{"pack":"doomsday","hero":"riftwalker"}',  306, true),
  ('riftwalker_suit',   'suit',     'Riftwalker Suit',   'Doomsday Heroes: violet suit with a teal rift across it.',       470, 'epic',   1, '{"pack":"doomsday","hero":"riftwalker"}',  307, true),
  ('riftwalker_portal', 'back',     'Rift Portal',       'Doomsday Heroes: an open rift behind you.',                      470, 'epic',   1, '{"pack":"doomsday","hero":"riftwalker"}',  308, true),
  ('tidebreaker_mask',  'face_acc', 'Tidebreaker Mask',  'Doomsday Heroes: reef mask with coral fins.',                    450, 'epic',   1, '{"pack":"doomsday","hero":"tidebreaker"}', 309, true),
  ('tidebreaker_suit',  'suit',     'Tidebreaker Suit',  'Doomsday Heroes: teal suit with a breaking wave.',               450, 'epic',   1, '{"pack":"doomsday","hero":"tidebreaker"}', 310, true),
  ('tidebreaker_cape',  'back',     'Wave Cape',         'Doomsday Heroes: a cape that ends in sea foam.',                 450, 'epic',   1, '{"pack":"doomsday","hero":"tidebreaker"}', 311, true),
  ('voltfox_mask',      'face_acc', 'Voltfox Mask',      'Doomsday Heroes: charcoal fox mask with charged ears.',          300, 'rare',   1, '{"pack":"doomsday","hero":"voltfox"}',     312, true),
  ('voltfox_suit',      'suit',     'Voltfox Suit',      'Doomsday Heroes: charcoal suit with a mint bolt.',               300, 'rare',   1, '{"pack":"doomsday","hero":"voltfox"}',     313, true),
  ('bytefire_visor',    'face_acc', 'Bytefire Visor',    'Doomsday Heroes: a visor with pixel eyes.',                      260, 'rare',   1, '{"pack":"doomsday","hero":"bytefire"}',    314, true),
  ('bytefire_suit',     'suit',     'Bytefire Suit',     'Doomsday Heroes: circuit suit with pixel flames.',               260, 'rare',   1, '{"pack":"doomsday","hero":"bytefire"}',    315, true),
  ('gearjack_goggles',  'face_acc', 'Gearjack Goggles',  'Doomsday Heroes: brass goggles for close work.',                 220, 'common', 1, '{"pack":"doomsday","hero":"gearjack"}',    316, true),
  ('gearjack_suit',     'suit',     'Gearjack Suit',     'Doomsday Heroes: workshop suit with a brass cog.',               220, 'common', 1, '{"pack":"doomsday","hero":"gearjack"}',    317, true),
  ('paperstorm_mask',   'face_acc', 'Paperstorm Mask',   'Doomsday Heroes: a folded paper mask.',                          180, 'common', 1, '{"pack":"doomsday","hero":"paperstorm"}',  318, true),
  ('paperstorm_suit',   'suit',     'Paperstorm Suit',   'Doomsday Heroes: indigo suit with a paper crane.',               180, 'common', 1, '{"pack":"doomsday","hero":"paperstorm"}',  319, true)
on conflict (kind, code) do nothing;

-- ================================================================ starter tokens (paid once, in the update tour, after linking the game)
insert into economy_rules(key, value, note)
values ('starter_tokens', 14, 'Study tokens a student gets once, in the update tour, after linking the Roblox game. 0 = off.')
on conflict (key) do nothing;

-- 0039's sources, plus 'starter'
alter table token_ledger drop constraint if exists token_ledger_source_check;
alter table token_ledger add constraint token_ledger_source_check check (
  (source in ('homework', 'class', 'quiz', 'streak', 'battle') and amount >= 0)
  or (source in ('tutor_grant', 'minigame_win', 'minigame_refund', 'starter') and amount > 0)
  or (source in ('tutor_remove', 'convert', 'minigame_entry') and amount < 0));

-- ================================================================ update tours: how far each student got
create table if not exists update_tours (
  user_id uuid not null references profiles(id) on delete cascade,
  tour text not null check (tour ~ '^[a-z0-9-]{3,40}$'),
  step int not null default 1 check (step between 1 and 20),
  done_at timestamptz,                       -- finished or skipped: never shown again
  skipped boolean not null default false,
  updated_at timestamptz not null default now(),
  primary key (user_id, tour)
);
alter table update_tours enable row level security;
drop policy if exists update_tours_select on update_tours;
create policy update_tours_select on update_tours for select using (user_id = auth.uid() or is_tutor());
revoke all on update_tours from anon, authenticated;
grant select on update_tours to authenticated;        -- writes only through tour_save
grant all on update_tours to service_role;

-- save the step a student is on; once finished or skipped the row never changes again
create or replace function tour_save(p_tour text, p_step int, p_done boolean default false, p_skipped boolean default false) returns jsonb
language plpgsql security definer set search_path = public as $$
declare r update_tours%rowtype; fin boolean := coalesce(p_done, false) or coalesce(p_skipped, false);
begin
  if not is_approved() then raise exception 'not approved'; end if;
  if p_tour is null or p_tour !~ '^[a-z0-9-]{3,40}$' then raise exception 'bad tour'; end if;
  if p_step is null or p_step not between 1 and 20 then raise exception 'bad step'; end if;
  insert into update_tours(user_id, tour, step, done_at, skipped)
  values (auth.uid(), p_tour, p_step, case when fin then now() end, coalesce(p_skipped, false))
  on conflict (user_id, tour) do update
    set step = excluded.step, done_at = excluded.done_at, skipped = excluded.skipped, updated_at = now()
    where update_tours.done_at is null;
  select * into r from update_tours where user_id = auth.uid() and tour = p_tour;
  return jsonb_build_object('step', r.step, 'done', r.done_at is not null, 'skipped', r.skipped);
end $$;
revoke execute on function tour_save(text, int, boolean, boolean) from public, anon;
grant execute on function tour_save(text, int, boolean, boolean) to authenticated;

-- the tour's 14 starter tokens: students only, once ever, and only once the Roblox game is linked
create or replace function claim_starter_tokens() returns jsonb
language plpgsql security definer set search_path = public as $$
declare me profiles%rowtype; amt int; paid int;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  select * into me from profiles where id = auth.uid() for update;
  if me.role <> 'student' then raise exception 'starter tokens are for students'; end if;
  if me.game_roblox_id is null then raise exception 'link your Roblox account first'; end if;
  amt := econ_int('starter_tokens');
  if amt <= 0 then raise exception 'starter tokens are switched off'; end if;
  insert into token_ledger(user_id, request_id, source, amount, requested, base, note)
  values (me.id, 'starter', 'starter', amt, amt, amt, 'Starter tokens for linking the Roblox game')
  on conflict (user_id, request_id) do nothing;
  get diagnostics paid = row_count;
  return jsonb_build_object('tokens', case when paid > 0 then amt else 0 end, 'already', paid = 0, 'balance', token_balance(me.id));
end $$;
revoke execute on function claim_starter_tokens() from public, anon;
grant execute on function claim_starter_tokens() to authenticated;

-- ================================================================ the Roblox game link (Tutor HQ), opened from the tour's step 2
alter table site_settings add column if not exists roblox_game_url text;

create or replace function tutor_set_game_url(p_url text) returns text
language plpgsql security definer set search_path = public as $$
declare v text := nullif(btrim(coalesce(p_url, '')), '');
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  if v is not null and (char_length(v) > 300
      or (v !~* '^https://(www\.)?roblox\.com/[^[:space:]]*$' and v !~* '^https://ro\.blox\.com/[^[:space:]]*$')) then
    raise exception 'paste the game''s link from Roblox (https://www.roblox.com/games/...)';
  end if;
  update site_settings set roblox_game_url = v where id = 1;
  return v;
end $$;
revoke execute on function tutor_set_game_url(text) from public, anon;
grant execute on function tutor_set_game_url(text) to authenticated;

-- ================================================================ check: the last result should read installed = true
select exists (select 1 from pg_class where relname = 'update_tours')
  and to_regprocedure('claim_starter_tokens()') is not null
  and (select count(*) from shop_items where data->>'pack' = 'doomsday') = 20
  and exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'roblox_game_url') as installed;
