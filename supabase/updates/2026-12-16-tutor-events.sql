-- tutor-events (2026-12-16). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0048: tutor events from Tutor HQ, sent to the Roblox game through the API (action "events").
--
-- Exam week double XP (site_settings.double_xp, a switch in Tutor HQ). While it's on:
--   * study rewards on the website (quizzes, homework, attendance, arcade, battles, duels, races, live lessons,
--     presentations, heists: the rewards the tycoon/pet boost covers) give double XP;
--   * XP from the game (result, quiz_answers, duel_result) is doubled too, still under the tutor's daily game
--     XP cap (award_xp trims game XP to what's left of it);
--   * coins and tokens are never doubled, nor tutor bonuses, achievements, challenges, milestones, bounties,
--     seasons and streak bonuses;
--   * it stacks with the game boost: the 2.75x cap is for the tycoon/pet boost alone and the 2x comes on top
--     (so up to 5.5x, then prestige and harder-content bonuses as before);
--   * the weekly board counts XP before multipliers, so it isn't doubled.
-- Live quiz (site_settings.live_quiz_at): when the tutor pressed Start live quiz. The game sees it for
-- economy rule live_quiz_minutes (10) minutes, then null again. Start while one is running changes nothing;
-- Stop clears it.
-- The game reads both with the API action "events" (game_events): {"ok": true, "events": {"double_xp": false,
-- "live_quiz_at": null}}. Added without a version bump: the API and database stay at 6.
-- Safe to run twice: the switch and a running quiz are kept.

alter table site_settings add column if not exists double_xp boolean not null default false;
alter table site_settings add column if not exists live_quiz_at timestamptz;

insert into economy_rules(key, value, note) values
  ('live_quiz_minutes', 10, 'Live quiz: minutes after the tutor presses Start that the game sees it (live_quiz_at), then it is over')
on conflict (key) do nothing;

-- 2 for the rewards exam week doubles while the switch is on, else 1
create or replace function xp_event_mult(p_reason text) returns numeric
language sql stable security definer set search_path = public as $$
  select case when (game_boost_reason(p_reason) or p_reason = 'game')
               and coalesce((select double_xp from site_settings where id = 1), false)
              then 2 else 1 end::numeric;
$$;

-- award_xp (0041's version) + the exam week 2x after the game boost, and game XP trimmed to the daily cap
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
  cap jsonb;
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
  -- 0048: exam week double XP (Tutor HQ), on top of the boosts above; coins are never doubled
  mult := mult * xp_event_mult(p_reason);
  gained := round(greatest(p_base, 0) * mult);
  -- 0048: game XP stays under the tutor's daily game XP cap, the 2x included (the game functions fit it without)
  if p_reason = 'game' and gained > 0 then
    cap := game_today(p_user);
    gained := least(gained, greatest(0, (cap ->> 'xp_cap')::int - (cap ->> 'xp_used')::int));
  end if;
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

-- ================================================================ the live quiz
-- when the running live quiz started, or null: never started, stopped, or more than live_quiz_minutes ago
create or replace function live_quiz_running() returns timestamptz
language sql stable security definer set search_path = public as $$
  select live_quiz_at from site_settings
  where id = 1 and live_quiz_at > now() - make_interval(mins => econ_int('live_quiz_minutes'));
$$;

-- ================================================================ Tutor HQ
create or replace function tutor_set_double_xp(p_on boolean) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  update site_settings set double_xp = coalesce(p_on, false) where id = 1;
  return coalesce(p_on, false);
end $$;

-- p_start true: start a live quiz now (one already running is kept, so a second press starts nothing new);
-- false: stop it. Returns the running quiz's start, or null.
create or replace function tutor_live_quiz(p_start boolean) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare cur timestamptz;
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  perform 1 from site_settings where id = 1 for update;
  if not coalesce(p_start, false) then
    update site_settings set live_quiz_at = null where id = 1;
    return null;
  end if;
  cur := live_quiz_running();
  if cur is not null then return cur; end if;
  update site_settings set live_quiz_at = date_trunc('second', now()) where id = 1;
  return date_trunc('second', now());
end $$;

-- ================================================================ the game API: action "events"
create or replace function game_events() returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object('ok', true, 'events', jsonb_build_object(
    'double_xp', coalesce((select double_xp from site_settings where id = 1), false),
    'live_quiz_at', live_quiz_running()));
$$;

-- ================================================================ who may call what
do $$ declare f text; begin
  foreach f in array array['xp_event_mult(text)', 'live_quiz_running()'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
  end loop;
  foreach f in array array['tutor_set_double_xp(boolean)', 'tutor_live_quiz(boolean)'] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated', f);
  end loop;
  execute 'revoke all on function game_events() from public, anon, authenticated';
  execute 'grant execute on function game_events() to service_role';
end $$;

-- ================================================================ check: the last result should read installed = true
select exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'double_xp')
  and exists (select 1 from information_schema.columns where table_name = 'site_settings' and column_name = 'live_quiz_at')
  and exists (select 1 from economy_rules where key = 'live_quiz_minutes')
  and to_regprocedure('game_events()') is not null and to_regprocedure('tutor_live_quiz(boolean)') is not null
  and pg_get_functiondef('award_xp(uuid,integer,text,text,tier,integer,boolean)'::regprocedure) like '%xp_event_mult%' as installed,
  (select double_xp from site_settings where id = 1) as double_xp_on,
  (select value from economy_rules where key = 'live_quiz_minutes') as live_quiz_minutes;
