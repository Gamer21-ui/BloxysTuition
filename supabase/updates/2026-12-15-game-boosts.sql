-- game-boosts (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Bloxy's Academy x Roblox, phase 6: tycoon and pet boosts on XP and coins. Safe to run twice.
-- Needs 0036-0040 first (branch claude/wizardly-cray-ucxf86). NOT run yet: Fun runs it by hand in Supabase.
--
-- The game server tells the website, through the API action "boost" (see the end of this file), how many tycoon
-- stages the student has fully built (0-7) and the best pet they own. The website works the boost out itself:
--   XP boost    = stage curve + pet bonus, at most 3.0x
--                 stages 0 -> 1.00, 1 -> 1.05, 2 -> 1.25 (~week 2), 3 -> 1.50 (~wk 6), 4 -> 1.75 (~wk 12),
--                 5 -> 2.00 (~wk 20), 6 -> 2.25 (~wk 30), 7 (complete) -> 2.50
--                 pets: bookworm +0.05, owl +0.10, robocat +0.20, phoenix +0.35, dragon +0.50 (best one only)
--   coins boost = a quarter of the XP bonus (2.5x XP -> 1.375x coins), at most 1.5x
-- award_xp multiplies by it for study rewards, BEFORE the caps (the 175-a-week coin cap still holds).
-- Not boosted: mini-game prizes (tokens, never touch award_xp), 'game' XP (game_record already fits it under the
-- daily game XP cap), conversions, tutor bonuses, achievements, bounties, challenges, seasons, and tokens
-- (token_earn's "phase 6" line is left at 1: the plan only boosts XP and coins).
-- Keep the numbers in step with roblox/src/shared/Config.luau (Boosts) and roblox/src/shared/PetCatalog.luau.

-- ================================================================ what the game reported
create table if not exists game_boosts (
  user_id uuid primary key references profiles(id) on delete cascade,
  stages int not null default 0 check (stages between 0 and 7),
  pet text,
  updated_at timestamptz not null default now()
);
alter table game_boosts enable row level security;
drop policy if exists game_boosts_select on game_boosts;
create policy game_boosts_select on game_boosts for select using (user_id = auth.uid() or is_tutor());
revoke all on game_boosts from anon, authenticated;
grant select on game_boosts to authenticated;
grant all on game_boosts to service_role;

-- ================================================================ the numbers
create or replace function game_stage_xp(p_stages int) returns numeric language sql immutable as $$
  select case greatest(0, least(7, coalesce(p_stages, 0)))
    when 0 then 1.00 when 1 then 1.05 when 2 then 1.25 when 3 then 1.50
    when 4 then 1.75 when 5 then 2.00 when 6 then 2.25 else 2.50 end::numeric;
$$;

create or replace function game_pet_xp_bonus(p_pet text) returns numeric language sql immutable as $$
  select case p_pet
    when 'bookworm' then 0.05 when 'owl' then 0.10 when 'robocat' then 0.20
    when 'phoenix' then 0.35 when 'dragon' then 0.50 else 0 end::numeric;
$$;

-- which award_xp reasons the boost applies to (study rewards)
create or replace function game_boost_reason(p_reason text) returns boolean language sql immutable as $$
  select coalesce(p_reason in ('quiz', 'homework', 'attendance', 'arcade', 'battle', 'duel', 'race', 'live', 'present', 'heist'), false);
$$;

-- xp and coin multipliers for a student (1, 1 when the game never reported anything)
create or replace function game_boost(p_user uuid, out xp_mult numeric, out coin_mult numeric)
language plpgsql stable security definer set search_path = public as $$
declare g game_boosts%rowtype;
begin
  select * into g from game_boosts where user_id = p_user;
  if not found then xp_mult := 1; coin_mult := 1; return; end if;
  xp_mult := least(3.0, game_stage_xp(g.stages) + game_pet_xp_bonus(g.pet));
  coin_mult := least(1.5, 1 + (xp_mult - 1) * 0.25);
end $$;

-- ================================================================ the game server reports stages and pet
create or replace function game_set_boost(p_roblox bigint, p_stages int, p_pet text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare uid uuid; b record; v_pet text := nullif(p_pet, '');
begin
  select id into uid from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_stages is null or p_stages not between 0 and 7 then raise exception 'bad stages'; end if;
  if v_pet is not null and game_pet_xp_bonus(v_pet) = 0 then raise exception 'unknown pet'; end if;
  insert into game_boosts(user_id, stages, pet) values (uid, p_stages, v_pet)
  on conflict (user_id) do update set stages = excluded.stages, pet = excluded.pet, updated_at = now()
  where game_boosts.user_id = uid;
  select * into b from game_boost(uid);
  return jsonb_build_object('linked', true, 'stages', p_stages, 'pet', v_pet, 'xp_mult', b.xp_mult, 'coin_mult', b.coin_mult);
end $$;

-- ================================================================ award_xp
-- award_xp (last changed in 0037) with one addition, marked "0041": the game boost multiplies XP and coins for
-- study rewards, before the weekly coin cap. Everything else is unchanged.
create or replace function award_xp(
  p_user uuid, p_base int, p_reason text, p_ref text default null,
  p_content_tier tier default null, p_coins int default 0, p_counts_study boolean default true
) returns jsonb language plpgsql security definer set search_path = public as $$
declare
  prof profiles%rowtype;
  mult numeric := 1;
  gained int;
  v_coins int := coalesce(p_coins, 0);
  lvl_before int;
  lvl_after int;
  today date := today_local();
  new_day boolean := false;
  missed int;
  keeps boolean;
  boost record;
begin
  select * into prof from profiles where id = p_user for update;
  if not found or (p_base <= 0 and p_coins <= 0 and not p_counts_study) then
    return jsonb_build_object('xp', 0, 'coins', 0, 'leveled_up', false);
  end if;
  if p_content_tier is not null then
    mult := 1 + 0.25 * greatest(0, tier_rank(p_content_tier) - tier_rank(prof.tier));
  end if;
  mult := mult * (1 + 0.15 * coalesce(prof.prestige, 0));   -- prestige boost: +0.15x per prestige
  -- 0041: tycoon + pet boost from the game, on study rewards only, before any cap
  if game_boost_reason(p_reason) then
    select * into boost from game_boost(p_user);
    mult := mult * boost.xp_mult;
    if v_coins > 0 then v_coins := round(v_coins * boost.coin_mult); end if;
  end if;
  gained := round(greatest(p_base, 0) * mult);
  lvl_before := level_from_xp(prof.xp);

  -- 0037: quizzes, the arcade, battles and conversions share one coin allowance a week
  if v_coins > 0 and coin_capped_reason(p_reason) then
    v_coins := least(v_coins, greatest(0, econ_int('cap_coins_weekly') - weekly_capped_coins(p_user)));
  end if;

  if gained > 0 or v_coins > 0 then
    insert into xp_events(user_id, amount, coins, multiplier, reason, ref)
    values (p_user, gained, v_coins, mult, p_reason, p_ref);
    update profiles set xp = xp + gained, coins = coins + v_coins where id = p_user;
  end if;

  if p_counts_study and (prof.last_study_date is null or prof.last_study_date < today) then
    new_day := true;
    missed := case when prof.last_study_date is null then 999 else today - prof.last_study_date - 1 end;
    -- streak continues if no day was missed, or if streak freezes cover every missed day
    keeps := missed = 0 or (missed between 1 and prof.streak_freezes and prof.streak > 0);
    update profiles set
      streak = case when keeps then prof.streak + 1 else 1 end,
      best_streak = greatest(prof.best_streak, case when keeps then prof.streak + 1 else 1 end),
      streak_freezes = case when keeps and missed > 0 then prof.streak_freezes - missed else prof.streak_freezes end,
      last_study_date = today
    where id = p_user;
    if keeps and missed > 0 then
      perform notify(p_user, '🧊 Streak freeze used', 'You missed ' || missed || ' day' || case when missed > 1 then 's' else '' end
        || ', but your ' || (prof.streak + 1) || '-day streak survived.', '/shop');
    end if;
    -- 0037: today is a real study day (frozen days never get a row), and the first activity of the day pays tokens
    insert into study_days(user_id, day) values (p_user, today) on conflict do nothing;
    perform token_earn(p_user, 'streak', econ_int('tokens_streak_day'), today::text, 'streak:' || today::text);
  end if;

  lvl_after := level_from_xp(prof.xp + gained);
  if lvl_after > lvl_before then
    perform notify(p_user, 'Level up! You reached Lv ' || lvl_after, null, '/dashboard');
  end if;

  if p_reason <> 'challenge' and gained > 0 then
    perform bump_challenge(p_user, 'xp_earned', gained, null);
  end if;
  if new_day then
    perform bump_challenge(p_user, 'study_days', 1, null);
  end if;

  return jsonb_build_object('xp', gained, 'coins', v_coins, 'multiplier', mult, 'level_before', lvl_before,
                            'level_after', lvl_after, 'leveled_up', lvl_after > lvl_before);
end $$;

-- ================================================================ only the game server (service_role) may call these
do $$ declare f text; begin
  foreach f in array array['game_set_boost(bigint,integer,text)', 'game_boost(uuid)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;

-- API (to add on the website side, next to the other /api/game actions):
--   { "action": "boost", "roblox_id": 123, "stages": 0-7, "pet": "owl" or "" }
--   -> rpc game_set_boost(roblox_id, stages, pet) -> { linked, stages, pet, xp_mult, coin_mult }
-- The game sends it whenever a stage finishes, a pet is bought, and on join. Optional: show xp_mult in game_profile.
