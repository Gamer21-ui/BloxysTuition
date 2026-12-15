-- shop-rules (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Website shop fixes (phase 2): the shop follows the decided rules. Safe to run twice.
--   Cosmetics only: nothing sold gives a boost (the only non-cosmetics are the Streak Freeze and the Homework Extension).
--   Price tiers by rarity: common 120-250, rare 250-450, epic 450-800, legendary 1,000-1,300 with a level lock (10+).
--   Streak Freeze: 69 coins, hold up to 2 (the limit already exists).
--   Homework Extension: 250 coins, usable once every 30 days (counted in Mauritius days from the last use; the error
--   gives the next date). Homework handed in with an extension gets its normal XP but no on-time bonus: no "on time"
--   quest progress here, and no on-time tokens (0037).

-- ================================================================ price tiers
-- prices outside their tier move to the nearest end of it; anything already inside stays exactly as you set it
update shop_items set price = case rarity
    when 'common' then greatest(120, least(250, price))
    when 'rare' then greatest(250, least(450, price))
    when 'epic' then greatest(450, least(800, price))
    else greatest(1000, least(1300, price)) end
where not tutor_only and not reward_only and kind not in ('streak_freeze', 'powerup')
  and ((rarity = 'common' and price not between 120 and 250) or (rarity = 'rare' and price not between 250 and 450)
    or (rarity = 'epic' and price not between 450 and 800) or (rarity = 'legendary' and price not between 1000 and 1300));
update shop_items set min_level = 10
where not tutor_only and not reward_only and kind not in ('streak_freeze', 'powerup') and rarity = 'legendary' and min_level < 10;

-- and they stay there (owner exclusives, season/comeback rewards and the two power-ups are outside the tiers)
alter table shop_items drop constraint if exists shop_items_price_tier;
alter table shop_items add constraint shop_items_price_tier check (
  tutor_only or reward_only or kind in ('streak_freeze', 'powerup')
  or (rarity = 'common' and price between 120 and 250)
  or (rarity = 'rare' and price between 250 and 450)
  or (rarity = 'epic' and price between 450 and 800)
  or (rarity = 'legendary' and price between 1000 and 1300 and min_level >= 10));

-- ================================================================ Streak Freeze and Homework Extension
update shop_items set price = 69 where kind = 'streak_freeze' and code = 'streak-freeze' and price <> 69;
update shop_items set price = 250,
  description = '+48 hours on one homework deadline. Usable once every 30 days, and that homework gets no on-time bonus. Hold up to 2.'
where kind = 'powerup' and code = 'extension'
  and (price <> 250 or description is distinct from '+48 hours on one homework deadline. Usable once every 30 days, and that homework gets no on-time bonus. Hold up to 2.');

-- when a student used an extension (so "once every 30 days" can be checked). Only use_extension sets extra_hours.
alter table assignment_overrides add column if not exists extended_at timestamptz;
update assignment_overrides set extended_at = created_at where extra_hours > 0 and extended_at is null;

-- use_extension (last changed in 0017) with the once-every-30-days limit; everything else is unchanged
create or replace function use_extension(p_assignment uuid) returns timestamptz
language plpgsql security definer set search_path = public as $$
declare a assignments%rowtype; ov assignment_overrides%rowtype; next_day date;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  select * into a from assignments where id = p_assignment;
  if not found or a.due_at is null then raise exception 'this homework has no deadline'; end if;
  if exists (select 1 from submissions where assignment_id = a.id and user_id = auth.uid()) then raise exception 'already handed in'; end if;
  select * into ov from assignment_overrides where assignment_id = a.id and user_id = auth.uid();
  if found and ov.extra_hours > 0 then raise exception 'you already extended this one'; end if;
  if now() > a.due_at + interval '24 hours' then raise exception 'too late to extend this one'; end if;
  perform 1 from profiles where id = auth.uid() for update;            -- two clicks at once can't both pass the check
  -- once every 30 days: used on 1 Dec (any time, Mauritius date), the next one works from 31 Dec
  select (max(extended_at) at time zone 'Indian/Mauritius')::date + 30 into next_day
  from assignment_overrides where user_id = auth.uid() and extended_at is not null;
  if next_day is not null and today_local() < next_day then
    raise exception 'one Homework Extension every 30 days: you can use your next one on %', to_char(next_day, 'FMDD Mon');
  end if;
  update user_powerups set qty = qty - 1 where user_id = auth.uid() and code = 'extension' and qty > 0;
  if not found then raise exception 'you have no extensions: buy one in the shop'; end if;
  insert into assignment_overrides(assignment_id, user_id, extra_hours, extended_at) values (a.id, auth.uid(), 48, now())
  on conflict (assignment_id, user_id) do update set extra_hours = 48, extended_at = now();
  return a.due_at + interval '48 hours';
end $$;
revoke all on function use_extension(uuid) from public, anon;
grant execute on function use_extension(uuid) to authenticated;

-- grade_submission (last changed in 0017): homework handed in with an extension no longer counts for the
-- "on time" quest. Everything else is unchanged.
create or replace function grade_submission(p_submission uuid, p_score int, p_feedback text)
returns void language plpgsql security definer set search_path = public as $$
declare s submissions%rowtype; a assignments%rowtype; c courses%rowtype; first_grade boolean; extra int;
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  select * into s from submissions where id = p_submission for update;
  select * into a from assignments where id = s.assignment_id;
  select * into c from courses where id = a.course_id;
  select coalesce(extra_hours, 0) into extra from assignment_overrides where assignment_id = a.id and user_id = s.user_id;
  first_grade := s.graded_at is null;
  update submissions set score = p_score, feedback = p_feedback, graded_at = now() where id = s.id;
  if first_grade then
    perform award_xp(s.user_id, round(a.xp_reward * least(1, greatest(0, p_score::numeric / a.max_score)))::int
                     + 20, 'homework', a.id::text, c.tier, 10, true);
    if coalesce(extra, 0) = 0 and (a.due_at is null or s.submitted_at <= a.due_at) then
      perform bump_challenge(s.user_id, 'homework_on_time', 1, null);
    end if;
    perform check_achievements(s.user_id);
  end if;
  perform notify(s.user_id, 'Marked: ' || a.title, p_score || ' / ' || a.max_score, '/homework');
end $$;
revoke all on function grade_submission(uuid, int, text) from public, anon;
grant execute on function grade_submission(uuid, int, text) to authenticated;
