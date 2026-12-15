-- tokens-scholar (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 1 of 3: run the parts in order.

-- Bloxy's Academy x Roblox, phase 1 (database only): study tokens, caps, conversion, Scholar status, comebacks,
-- tutor grant/remove. No pages, API routes or Roblox work. Safe to run twice.
--
-- The plan's "profiles.roblox_user_id + roblox_link_codes" already exist from 0036 (step 1) as
-- profiles.game_roblox_id + game_link_codes: 6 characters, valid 10 minutes, deleted when used, server-only.
-- (profiles.roblox_user_id is still only the unverified profile-picture link and is never trusted.)
--
-- TOKENS are a second currency, earned by studying on the website. Every change is a row in token_ledger and the
-- balance is the sum of the rows. Each row has a request_id that is unique per student, so a retried request can
-- never pay or charge twice. The ledger is append-only: mistakes are fixed with a correcting row.
--
-- Earning (every number is a row in economy_rules, so it can be tuned without code):
--   homework handed in on time ......... 15, +5 if it scores 70%+   (nothing if late or if a Homework Extension was used)
--   class .............................. 10 present, 5 late         (late -> present tops up to 10)
--   quiz ............................... 5 the first time it's passed (50%+), 1 for a failed first try, then nothing
--   streak day ......................... 5 for the first study activity of the day
--   battle (any website battle) ........ 4 win, 2 draw, 1 loss; the 2nd and 3rd battle of the day against the same
--                                        opponent pay 1, later ones nothing; at most 12 a day
--   daily cap .......................... 50 a day on quiz + streak + battle tokens. Homework, class and tutor grants
--                                        are never capped. Phase 6 boosts multiply first, then the caps apply.
-- Coins: one weekly cap of 175 (Monday-Sunday, Mauritius time) on coins from quizzes, the arcade, battles and token
--   conversions combined. Homework, classes, quests and bonuses are not capped.
-- Conversion: 1 token = 2.5 coins, in steps of 2 tokens (2 tokens -> 5 coins), inside that weekly cap.
-- Scholar: studied on at least 20 of the last 30 days. Streak Freeze days are not study days, so they never count.
--   With under 30 days of history (new students, or after a comeback) the 20 is scaled to the days they've had.
-- Comeback: for a student who isn't a Scholar, once every 30 days. Their Scholar window restarts today and they get
--   the title "The Comeback Kid", which is no longer sold in the shop.

-- ================================================================ rules (one row per number)
create table if not exists economy_rules (
  key text primary key,
  value numeric not null check (value >= 0),
  note text not null default ''
);

alter table economy_rules enable row level security;

drop policy if exists economy_rules_select on economy_rules;

create policy economy_rules_select on economy_rules for select using (is_approved());

revoke all on economy_rules from anon, authenticated;

grant select on economy_rules to authenticated;

grant all on economy_rules to service_role;

-- "on conflict do nothing": running this again never overwrites a number that was changed later
insert into economy_rules(key, value, note) values
  ('tokens_homework_on_time', 15, 'Homework handed in on time, without a Homework Extension'),
  ('tokens_homework_70', 5, 'Extra when that on-time homework scores at least homework_good_percent'),
  ('homework_good_percent', 70, 'Score (percent of the maximum mark) for the homework extra'),
  ('tokens_class_present', 10, 'Class attended'),
  ('tokens_class_late', 5, 'Class attended, late'),
  ('tokens_quiz_pass', 5, 'First time a quiz is passed (50%+)'),
  ('tokens_quiz_first_fail', 1, 'A failed first try at a quiz'),
  ('tokens_streak_day', 5, 'First study activity of the day'),
  ('tokens_battle_win', 4, 'Battle won (first battle of the day against that opponent)'),
  ('tokens_battle_draw', 2, 'Battle drawn (first battle of the day against that opponent)'),
  ('tokens_battle_loss', 1, 'Battle lost (first battle of the day against that opponent)'),
  ('tokens_battle_repeat', 1, 'Later battles of the day against the same opponent, up to battle_paid_per_opponent'),
  ('battle_paid_per_opponent', 3, 'Battles a day against the same opponent that pay tokens'),
  ('cap_battle_tokens_daily', 12, 'Most battle tokens a day'),
  ('cap_tokens_daily', 50, 'Most quiz + streak + battle tokens a day (homework, class and tutor grants are not capped)'),
  ('cap_coins_weekly', 175, 'Most coins a week (Mon-Sun) from quizzes, the arcade, battles and token conversions combined'),
  ('convert_coins_per_token', 2.5, 'Coins for each token converted (0 switches converting off)'),
  ('convert_step_tokens', 2, 'Tokens are converted in steps of this many'),
  ('scholar_window_days', 30, 'Scholar is checked over this many days'),
  ('scholar_min_days', 20, 'Study days needed in the window to be a Scholar (20 of 30, confirmed by Fun)'),
  ('comeback_cooldown_days', 30, 'Days between two comebacks')
on conflict (key) do nothing;

create or replace function econ(p_key text) returns numeric
language plpgsql stable security definer set search_path = public as $$
declare v numeric;
begin
  select value into v from economy_rules where key = p_key;
  if v is null then raise exception 'economy rule "%" is missing', p_key; end if;
  return v;
end $$;

create or replace function econ_int(p_key text) returns int
language sql stable security definer set search_path = public as $$
  select floor(econ(p_key))::int;
$$;

-- Mauritius midnight today, and Monday midnight this week, as timestamps
create or replace function local_day_start() returns timestamptz language sql stable as $$
  select today_local()::timestamp at time zone 'Indian/Mauritius';
$$;

create or replace function local_week_start() returns timestamptz language sql stable as $$
  select date_trunc('week', today_local()::timestamp) at time zone 'Indian/Mauritius';
$$;

-- ================================================================ tables
create table if not exists token_ledger (
  id bigserial primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  request_id text not null check (char_length(request_id) between 1 and 120),
  source text not null,
  amount int not null,                       -- + earned, - spent. 0 = cut to nothing by a cap (kept so a retry can't pay later)
  requested int not null default 0,          -- what the rule paid before the caps
  base int not null default 0,               -- before any boost (boosts arrive in phase 6)
  multiplier numeric(4,2) not null default 1,
  coins int not null default 0,              -- conversions: the coins received
  ref text,                                  -- what it was for: quiz, assignment, class session or battle id
  note text check (note is null or char_length(note) <= 200),   -- the tutor's reason, shown to the student
  created_by uuid,                           -- the tutor who granted/removed (null = automatic)
  created_at timestamptz not null default now(),
  unique (user_id, request_id)
);

create index if not exists token_ledger_user on token_ledger(user_id, created_at desc);

-- added only when missing, so running this again never narrows what later updates allowed (0039 adds mini-games)
do $$ begin
  if not exists (select 1 from pg_constraint where conname = 'token_ledger_source_check') then
    alter table token_ledger add constraint token_ledger_source_check check (
      (source in ('homework', 'class', 'quiz', 'streak', 'battle') and amount >= 0)
      or (source = 'tutor_grant' and amount > 0)
      or (source in ('tutor_remove', 'convert') and amount < 0));
  end if;
end $$;

-- append-only: rows can't be changed or deleted (except when a student's whole account is deleted)
create or replace function token_ledger_append_only() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  if tg_op = 'DELETE' and not exists (select 1 from profiles where id = old.user_id) then return old; end if;
  raise exception 'token_ledger is append-only: add a correcting row (tutor_grant_tokens / tutor_remove_tokens) instead';
end $$;

drop trigger if exists token_ledger_append_only on token_ledger;

create trigger token_ledger_append_only before update or delete on token_ledger
  for each row execute function token_ledger_append_only();

-- one row per day a student really studied (a Streak Freeze never adds one). Scholar counts these.
create table if not exists study_days (
  user_id uuid not null references profiles(id) on delete cascade,
  day date not null,
  primary key (user_id, day)
);

create table if not exists comebacks (
  id bigserial primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  used_at timestamptz not null default now(),
  days_before int not null default 0,        -- study days they had in their Scholar window when they used it
  needed_before int not null default 0
);

create index if not exists comebacks_user on comebacks(user_id, used_at desc);

-- students read only their own rows, the tutor reads everyone's, nobody writes except through the functions below
alter table token_ledger enable row level security;

alter table study_days enable row level security;

alter table comebacks enable row level security;

drop policy if exists token_ledger_select on token_ledger;

create policy token_ledger_select on token_ledger for select using (user_id = auth.uid() or is_tutor());

drop policy if exists study_days_select on study_days;

create policy study_days_select on study_days for select using (user_id = auth.uid() or is_tutor());

drop policy if exists comebacks_select on comebacks;

create policy comebacks_select on comebacks for select using (user_id = auth.uid() or is_tutor());

revoke all on token_ledger, study_days, comebacks from anon, authenticated;

grant select on token_ledger, study_days, comebacks to authenticated;

grant all on token_ledger, study_days, comebacks to service_role;

revoke all on sequence token_ledger_id_seq, comebacks_id_seq from anon, authenticated;

grant usage, select on sequence token_ledger_id_seq, comebacks_id_seq to service_role;

-- days already studied before this update (same activities that keep a streak alive)
insert into study_days(user_id, day)
select user_id, (created_at at time zone 'Indian/Mauritius')::date from xp_events
  where reason in ('quiz', 'homework', 'attendance', 'battle', 'duel', 'race', 'arcade', 'live')
union
select user_id, (finished_at at time zone 'Indian/Mauritius')::date from quiz_attempts where finished_at is not null
union
select id, last_study_date from profiles where last_study_date is not null
on conflict do nothing;

-- ================================================================ ledger core
create or replace function token_balance(p_user uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce(sum(amount), 0)::int from token_ledger where user_id = p_user;
$$;

-- Pays tokens for a study activity, once per request_id, then applies the daily caps. Returns what was paid.
create or replace function token_earn(p_user uuid, p_source text, p_base int, p_ref text, p_request_id text) returns int
language plpgsql security definer set search_path = public as $$
declare prev int; mult numeric := 1; req int; got int; used int; day0 timestamptz := local_day_start();
begin
  if coalesce(p_base, 0) <= 0 then return 0; end if;
  perform 1 from profiles where id = p_user for update;           -- one ledger change at a time per student
  if not found then return 0; end if;
  select amount into prev from token_ledger where user_id = p_user and request_id = p_request_id;
  if found then return prev; end if;                               -- already paid (or already cut by a cap)
  -- phase 6: the tycoon/pet boost multiplies here, before the caps
  req := round(p_base * mult);
  got := req;
  if p_source = 'battle' then
    select coalesce(sum(amount), 0) into used from token_ledger
    where user_id = p_user and source = 'battle' and created_at >= day0;
    got := least(got, greatest(0, econ_int('cap_battle_tokens_daily') - used));
  end if;
  if p_source in ('quiz', 'streak', 'battle') then
    select coalesce(sum(amount), 0) into used from token_ledger
    where user_id = p_user and source in ('quiz', 'streak', 'battle') and created_at >= day0;
    got := least(got, greatest(0, econ_int('cap_tokens_daily') - used));
  end if;
  insert into token_ledger(user_id, request_id, source, amount, requested, base, multiplier, ref)
  values (p_user, p_request_id, p_source, got, req, p_base, mult, p_ref);
  return got;
end $$;

-- ================================================================ weekly coin cap
create or replace function coin_capped_reason(p_reason text) returns boolean language sql immutable as $$
  select coalesce(p_reason in ('quiz', 'arcade', 'battle', 'duel', 'race', 'convert'), false);
$$;

create or replace function weekly_capped_coins(p_user uuid) returns int
language sql stable security definer set search_path = public as $$
  select coalesce(sum(coins), 0)::int from xp_events
  where user_id = p_user and coins > 0 and created_at >= local_week_start() and coin_capped_reason(reason);
$$;

-- award_xp (last changed in 0016) with three additions, marked "0037": the weekly coin cap, the study-day log
-- for Scholar, and the streak-day token. Everything else is unchanged.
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
begin
  select * into prof from profiles where id = p_user for update;
  if not found or (p_base <= 0 and p_coins <= 0 and not p_counts_study) then
    return jsonb_build_object('xp', 0, 'coins', 0, 'leveled_up', false);
  end if;
  if p_content_tier is not null then
    mult := 1 + 0.25 * greatest(0, tier_rank(p_content_tier) - tier_rank(prof.tier));
  end if;
  mult := mult * (1 + 0.15 * coalesce(prof.prestige, 0));   -- prestige boost: +0.15x per prestige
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
