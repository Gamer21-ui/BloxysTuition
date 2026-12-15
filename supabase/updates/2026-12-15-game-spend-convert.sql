-- game-spend-convert (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Bloxy's Academy x Roblox: game API v3 (spend, convert, boost). Safe to run twice.
-- Needs 0041_game_boosts.sql first (and 0036-0040 before it). NOT run yet: Fun runs it by hand in Supabase.
--
-- 1. The game boost (tycoon stages + best pet) now tops out at 2.75x XP, pets included (0041 said 3.0x).
--    Coins stay at most 1.5x. Both ceilings are economy rules. award_xp (0041) is unchanged: the boost only
--    touches study rewards and comes before the caps (the 175-a-week coin cap still holds).
-- 2. game_convert: the game turns a student's tokens into coins with the shop page's rules (steps, rate,
--    weekly coin cap, one conversion per request id). Conversions are never boosted.
-- 3. game_spend: the game spends a student's coins on tycoon upgrades and pets. Coins only: tokens are only
--    spent as a mini-game entry (minigame_start). One charge per request id.
-- 4. game_wallet also says how many tokens the student can convert now ("convert": step, rate, max).
-- 5. game_api_version() -> 3.

do $$ begin
  if to_regprocedure('public.game_set_boost(bigint,integer,text)') is null then
    raise exception 'Run the game-boosts update (2026-12-15) first, then this one.';
  end if;
end $$;

insert into economy_rules(key, value, note) values
  ('game_boost_xp_max', 2.75, 'Highest XP boost from the Roblox game: tycoon stages + best pet'),
  ('game_boost_coin_max', 1.5, 'Highest coin boost from the Roblox game'),
  ('game_spend_max_coins', 5000, 'Most coins the game can spend in one go (one tycoon upgrade or pet)')
on conflict (key) do nothing;

-- ================================================================ the boost, with the new ceiling
create or replace function game_boost(p_user uuid, out xp_mult numeric, out coin_mult numeric)
language plpgsql stable security definer set search_path = public as $$
declare g game_boosts%rowtype;
begin
  select * into g from game_boosts where user_id = p_user;
  if not found then xp_mult := 1; coin_mult := 1; return; end if;
  xp_mult := greatest(1, least(econ('game_boost_xp_max'), game_stage_xp(g.stages) + game_pet_xp_bonus(g.pet)));
  coin_mult := greatest(1, least(econ('game_boost_coin_max'), 1 + (xp_mult - 1) * 0.25));
end $$;

-- ================================================================ tokens -> coins, for any student
-- convert_tokens (0037) moved here unchanged, with the student passed in. The shop page still calls
-- convert_tokens; the game calls game_convert. Both write the same rows, so the rules can't drift apart.
create or replace function convert_tokens_for(p_user uuid, p_tokens int, p_request_id text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare rid text; prev token_ledger%rowtype; step int; rate numeric; v_coins int; room int; bal int;
begin
  if p_request_id is null or p_request_id !~ '^[A-Za-z0-9_-]{8,64}$' then raise exception 'bad request id'; end if;
  rid := 'convert:' || p_request_id;
  perform 1 from profiles where id = p_user for update;
  select * into prev from token_ledger where user_id = p_user and request_id = rid;
  if found then
    return jsonb_build_object('tokens', -prev.amount, 'coins', prev.coins, 'balance', token_balance(p_user), 'duplicate', true);
  end if;
  step := greatest(1, econ_int('convert_step_tokens'));
  rate := econ('convert_coins_per_token');
  if rate <= 0 then raise exception 'converting tokens is switched off'; end if;
  if p_tokens is null or p_tokens < step or p_tokens % step <> 0 then
    raise exception 'convert tokens in steps of %', step;
  end if;
  bal := token_balance(p_user);
  if bal < p_tokens then raise exception 'not enough tokens (you have %)', bal; end if;
  v_coins := floor(p_tokens * rate)::int;
  room := greatest(0, econ_int('cap_coins_weekly') - weekly_capped_coins(p_user));
  if v_coins > room then
    raise exception 'weekly coin limit: you can convert % more tokens this week', floor(room / (step * rate))::int * step;
  end if;
  insert into token_ledger(user_id, request_id, source, amount, requested, base, coins, ref)
  values (p_user, rid, 'convert', -p_tokens, -p_tokens, -p_tokens, v_coins, p_request_id);
  insert into xp_events(user_id, amount, coins, reason, ref) values (p_user, 0, v_coins, 'convert', p_request_id);
  update profiles set coins = coins + v_coins where id = p_user;
  return jsonb_build_object('tokens', p_tokens, 'coins', v_coins, 'balance', bal - p_tokens, 'duplicate', false);
end $$;

create or replace function convert_tokens(p_tokens int, p_request_id text) returns jsonb
language plpgsql security definer set search_path = public as $$
begin
  if not is_approved() then raise exception 'not approved'; end if;
  return convert_tokens_for(auth.uid(), p_tokens, p_request_id);
end $$;

-- ================================================================ what the game shows after a spend or a conversion
create or replace function game_balance(p_user uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare bal int := token_balance(p_user); week int := weekly_capped_coins(p_user); cap int := econ_int('cap_coins_weekly');
  step int := greatest(1, econ_int('convert_step_tokens')); rate numeric := econ('convert_coins_per_token');
begin
  return jsonb_build_object(
    'linked', true, 'coins', (select coins from profiles where id = p_user), 'tokens', bal,
    'week', jsonb_build_object('coins', week, 'cap', cap),
    'convert', jsonb_build_object('step', step, 'rate', rate, 'max',
      case when rate > 0 then greatest(0, least((bal / step) * step, floor(greatest(0, cap - week) / (step * rate))::int * step)) else 0 end));
end $$;

-- game_wallet (0039) plus "convert". Everything else is unchanged.
create or replace function game_wallet(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object(
    'linked', true, 'tokens', token_balance(p.id), 'coins', p.coins,
    'today', jsonb_build_object(
      'tokens', (select coalesce(sum(amount), 0) from token_ledger
                 where user_id = p.id and source in ('quiz', 'streak', 'battle') and created_at >= local_day_start()),
      'cap', econ_int('cap_tokens_daily')),
    'week', jsonb_build_object('coins', weekly_capped_coins(p.id), 'cap', econ_int('cap_coins_weekly')),
    'minigames', jsonb_build_object(
      'entry', econ_int('minigame_entry'), 'won_today', minigame_won_today(p.id), 'daily_cap', econ_int('minigame_cap_daily'),
      'max_per_game', jsonb_build_object('1v1', econ_int('minigame_cap_1v1'), 'team', econ_int('minigame_cap_team'),
                                         'ffa', econ_int('minigame_cap_ffa')),
      'repeat_limit', econ_int('minigame_repeat_limit')),
    'convert', game_balance(p.id) -> 'convert');
end $$;

-- ================================================================ the game converts tokens
create or replace function game_convert(p_roblox bigint, p_tokens int, p_request_id text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare uid uuid; r jsonb;
begin
  select id into uid from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  r := convert_tokens_for(uid, p_tokens, p_request_id);
  return game_balance(uid) || jsonb_build_object('ok', true, 'duplicate', r -> 'duplicate',
    'converted', jsonb_build_object('tokens', r -> 'tokens', 'coins', r -> 'coins'));
end $$;

-- ================================================================ the game spends coins (tycoon upgrades, pets)
create table if not exists game_spends (
  id bigserial primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  request_id text not null,
  item text not null,
  coins int not null check (coins > 0),
  created_at timestamptz not null default now(),
  unique (user_id, request_id)
);
alter table game_spends enable row level security;
drop policy if exists game_spends_select on game_spends;
create policy game_spends_select on game_spends for select using (user_id = auth.uid() or is_tutor());
revoke all on game_spends from anon, authenticated;
grant select on game_spends to authenticated;
grant all on game_spends to service_role;
grant usage, select on sequence game_spends_id_seq to service_role;

create or replace function game_spend(p_roblox bigint, p_coins int, p_item text, p_request_id text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare uid uuid; have int; most int := econ_int('game_spend_max_coins'); prev game_spends%rowtype;
begin
  select id into uid from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_request_id is null or p_request_id !~ '^[A-Za-z0-9_.:-]{4,100}$' then raise exception 'bad request id'; end if;
  if p_item is null or p_item !~ '^[A-Za-z0-9_.:-]{1,60}$' then raise exception 'bad item'; end if;
  select coins into have from profiles where id = uid for update;
  select * into prev from game_spends where user_id = uid and request_id = p_request_id;
  if found then
    return game_balance(uid) || jsonb_build_object('ok', true, 'duplicate', true,
      'spent', jsonb_build_object('coins', prev.coins, 'item', prev.item));
  end if;
  if p_coins is null or p_coins < 1 then raise exception 'spend at least 1 coin'; end if;
  if p_coins > most then raise exception 'the game can spend at most % coins at a time', most; end if;
  if have < p_coins then raise exception 'not enough coins (you have %)', have; end if;
  update profiles set coins = coins - p_coins where id = uid;
  insert into game_spends(user_id, request_id, item, coins) values (uid, p_request_id, p_item, p_coins);
  return game_balance(uid) || jsonb_build_object('ok', true, 'duplicate', false,
    'spent', jsonb_build_object('coins', p_coins, 'item', p_item));
end $$;

create or replace function game_api_version() returns int language sql immutable as $$ select 3 $$;

-- ================================================================ only the game server (service_role) may call these
do $$ declare f text; begin
  foreach f in array array['convert_tokens_for(uuid,integer,text)', 'game_balance(uuid)',
                           'game_convert(bigint,integer,text)', 'game_spend(bigint,integer,text,text)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
