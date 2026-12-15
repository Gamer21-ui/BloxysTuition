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

-- arcade (last changed in 0028): report the coins really paid, which the weekly cap can cut. Nothing else changes.
create or replace function arcade_finish(p_game text, p_score int, p_success boolean) returns jsonb
language plpgsql security definer set search_path = public as $$
declare paid_today boolean; xp_gain int := 0; coin_gain int := 0; res jsonb;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  if p_game not in ('ip-blaster-v4', 'ip-blaster-v6', 'cpu-commander', 'embedded-sorter',
                    'trace-o', 'trace-as', 'trace-a', 'trace-pro',
                    'bit-patrol', 'cyber-defender', 'control-room') then raise exception 'unknown game'; end if;
  if p_game = 'trace-pro' and not is_tutor()
     and not coalesce((select special from profiles where id = auth.uid()), false) then
    raise exception 'special training only';
  end if;
  -- one rewarded win per game per day (Mauritius time), so it can't be farmed
  select exists (select 1 from arcade_plays where user_id = auth.uid() and game = p_game and xp > 0
                 and (created_at at time zone 'Indian/Mauritius')::date = today_local()) into paid_today;
  if coalesce(p_success, false) and not paid_today then
    res := award_xp(auth.uid(), 40, 'arcade', p_game, null, 10, true);
    xp_gain := coalesce((res->>'xp')::int, 0);
    coin_gain := coalesce((res->>'coins')::int, 0);
  end if;
  insert into arcade_plays(user_id, game, score, success, xp, coins)
  values (auth.uid(), p_game, greatest(0, least(coalesce(p_score, 0), 100000)), coalesce(p_success, false), xp_gain, coin_gain);
  return jsonb_build_object('xp', xp_gain, 'coins', coin_gain, 'already_paid_today', paid_today and coalesce(p_success, false));
end $$;

-- ================================================================ earning: triggers on the tables that record the activity
-- (so submit_quiz, grade_submission, mark_attendance and battle_finish stay exactly as they are)

-- quiz: 5 the first time it's passed, 1 for a failed first try. Flagged (bot-speed) attempts and the mistakes deck pay nothing.
create or replace function tokens_on_quiz() returns trigger
language plpgsql security definer set search_path = public as $$
declare v_kind text; passed boolean; had_pass boolean; had_try boolean;
begin
  if coalesce(new.total, 0) <= 0 then return null; end if;
  select kind into v_kind from quizzes where id = new.quiz_id;
  if v_kind is null or v_kind = 'review' then return null; end if;
  passed := new.score * 2 >= new.total;                             -- the site's pass mark (50%)
  select coalesce(bool_or(a.score * 2 >= a.total), false), count(*) > 0 into had_pass, had_try
  from quiz_attempts a
  where a.user_id = new.user_id and a.quiz_id = new.quiz_id and a.id <> new.id
    and a.finished_at is not null and not a.flagged and a.total > 0;
  if passed and not had_pass then
    perform token_earn(new.user_id, 'quiz', econ_int('tokens_quiz_pass'), new.quiz_id::text, 'quiz-pass:' || new.quiz_id);
  elsif not passed and not had_try then
    perform token_earn(new.user_id, 'quiz', econ_int('tokens_quiz_first_fail'), new.quiz_id::text, 'quiz-try:' || new.quiz_id);
  end if;
  return null;
end $$;
drop trigger if exists tokens_on_quiz on quiz_attempts;
create trigger tokens_on_quiz after update of finished_at on quiz_attempts
  for each row when (old.finished_at is null and new.finished_at is not null and not new.flagged)
  execute function tokens_on_quiz();

-- homework, when marked: 15 if handed in by the deadline without an extension, +5 at 70%+.
-- A re-mark that reaches 70% adds the 5 once; a lower re-mark takes nothing back.
create or replace function tokens_on_homework() returns trigger
language plpgsql security definer set search_path = public as $$
declare a assignments%rowtype; extra int;
begin
  select * into a from assignments where id = new.assignment_id;
  if not found then return null; end if;
  select coalesce(max(extra_hours), 0) into extra from assignment_overrides
  where assignment_id = a.id and user_id = new.user_id;
  if extra > 0 or (a.due_at is not null and new.submitted_at > a.due_at) then return null; end if;
  perform token_earn(new.user_id, 'homework', econ_int('tokens_homework_on_time'), a.id::text, 'hw:' || a.id);
  if a.max_score > 0 and new.score * 100 >= econ('homework_good_percent') * a.max_score then
    perform token_earn(new.user_id, 'homework', econ_int('tokens_homework_70'), a.id::text, 'hw-70:' || a.id);
  end if;
  return null;
end $$;
drop trigger if exists tokens_on_homework on submissions;
create trigger tokens_on_homework after insert or update of score, graded_at on submissions
  for each row when (new.graded_at is not null and new.score is not null)
  execute function tokens_on_homework();

-- class: pays up to 10 (present) or 5 (late) per session; late -> present tops up, later changes take nothing back
create or replace function tokens_on_class() returns trigger
language plpgsql security definer set search_path = public as $$
declare target int; got int;
begin
  target := case new.status when 'present' then econ_int('tokens_class_present')
                            when 'late' then econ_int('tokens_class_late') else 0 end;
  select coalesce(sum(amount), 0) into got from token_ledger
  where user_id = new.user_id and source = 'class' and ref = new.session_id::text;
  if target > got then
    perform token_earn(new.user_id, 'class', target - got, new.session_id::text,
                       'class:' || new.session_id || ':' || target);
  end if;
  return null;
end $$;
drop trigger if exists tokens_on_class on attendance;
create trigger tokens_on_class after insert or update of status on attendance
  for each row when (new.status in ('present', 'late'))
  execute function tokens_on_class();

-- battles (every style), once when the battle pays out: 4 win / 2 draw / 1 loss. Against someone already met
-- today: 1 token for the 2nd and 3rd battle, nothing after. The 12-a-day battle cap is in token_earn.
create or replace function tokens_on_battle() returns trigger
language plpgsql security definer set search_path = public as $$
declare pl record; reps int; amt int;
begin
  for pl in select bp.user_id, bp.team from battle_players bp where bp.battle_id = new.id loop
    if not exists (select 1 from battle_players o where o.battle_id = new.id and o.team <> pl.team) then continue; end if;
    select count(*) into reps
    from battles ob join battle_players me on me.battle_id = ob.id and me.user_id = pl.user_id
    where ob.id <> new.id and ob.rewarded
      and (ob.created_at at time zone 'Indian/Mauritius')::date = today_local()
      and exists (select 1 from battle_players o join battle_players cur on cur.user_id = o.user_id
                  where o.battle_id = ob.id and o.team <> me.team and cur.battle_id = new.id and cur.team <> pl.team);
    if reps >= econ_int('battle_paid_per_opponent') then continue; end if;
    amt := case when reps > 0 then econ_int('tokens_battle_repeat')
                when new.winner_team = pl.team then econ_int('tokens_battle_win')
                when coalesce(new.winner_team, 0) = 0 then econ_int('tokens_battle_draw')
                else econ_int('tokens_battle_loss') end;
    perform token_earn(pl.user_id, 'battle', amt, new.id::text, 'battle:' || new.id);
  end loop;
  return null;
end $$;
drop trigger if exists tokens_on_battle on battles;
create trigger tokens_on_battle after update of rewarded on battles
  for each row when (new.rewarded and not old.rewarded)
  execute function tokens_on_battle();

-- ================================================================ student: balance and conversion
create or replace function my_tokens() returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare me uuid := auth.uid(); bal int; day_used int; battle_used int; week int; room int; step int; rate numeric;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  bal := token_balance(me);
  select coalesce(sum(amount) filter (where source in ('quiz', 'streak', 'battle')), 0),
         coalesce(sum(amount) filter (where source = 'battle'), 0)
    into day_used, battle_used
  from token_ledger where user_id = me and created_at >= local_day_start();
  week := weekly_capped_coins(me);
  room := greatest(0, econ_int('cap_coins_weekly') - week);
  step := greatest(1, econ_int('convert_step_tokens'));
  rate := econ('convert_coins_per_token');
  return jsonb_build_object(
    'balance', bal,
    'today', day_used, 'daily_cap', econ_int('cap_tokens_daily'),
    'battle_today', battle_used, 'battle_daily_cap', econ_int('cap_battle_tokens_daily'),
    'week_coins', week, 'weekly_coin_cap', econ_int('cap_coins_weekly'),
    'convert_rate', rate, 'convert_step', step,
    'convert_max', case when rate > 0 then greatest(0, least((bal / step) * step, floor(room / (step * rate))::int * step)) else 0 end);
end $$;

-- tokens -> coins. p_request_id is made by the page (one per click) so a double click or retry converts once.
create or replace function convert_tokens(p_tokens int, p_request_id text) returns jsonb
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); rid text; prev token_ledger%rowtype; step int; rate numeric; v_coins int; room int; bal int;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  if p_request_id is null or p_request_id !~ '^[A-Za-z0-9_-]{8,64}$' then raise exception 'bad request id'; end if;
  rid := 'convert:' || p_request_id;
  perform 1 from profiles where id = me for update;
  select * into prev from token_ledger where user_id = me and request_id = rid;
  if found then
    return jsonb_build_object('tokens', -prev.amount, 'coins', prev.coins, 'balance', token_balance(me), 'duplicate', true);
  end if;
  step := greatest(1, econ_int('convert_step_tokens'));
  rate := econ('convert_coins_per_token');
  if rate <= 0 then raise exception 'converting tokens is switched off'; end if;
  if p_tokens is null or p_tokens < step or p_tokens % step <> 0 then
    raise exception 'convert tokens in steps of %', step;
  end if;
  bal := token_balance(me);
  if bal < p_tokens then raise exception 'not enough tokens (you have %)', bal; end if;
  v_coins := floor(p_tokens * rate)::int;
  room := greatest(0, econ_int('cap_coins_weekly') - weekly_capped_coins(me));
  if v_coins > room then
    raise exception 'weekly coin limit: you can convert % more tokens this week', floor(room / (step * rate))::int * step;
  end if;
  insert into token_ledger(user_id, request_id, source, amount, requested, base, coins, ref)
  values (me, rid, 'convert', -p_tokens, -p_tokens, -p_tokens, v_coins, p_request_id);
  insert into xp_events(user_id, amount, coins, reason, ref) values (me, 0, v_coins, 'convert', p_request_id);
  update profiles set coins = coins + v_coins where id = me;
  return jsonb_build_object('tokens', p_tokens, 'coins', v_coins, 'balance', bal - p_tokens, 'duplicate', false);
end $$;

-- ================================================================ tutor: grant / remove
create or replace function tutor_grant_tokens(p_user uuid, p_amount int, p_reason text, p_request_id text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare why text := left(btrim(coalesce(p_reason, '')), 200); rid text; prev token_ledger%rowtype;
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  if p_amount is null or p_amount not between 1 and 1000 then raise exception 'give between 1 and 1000 tokens'; end if;
  if why = '' then raise exception 'add a reason (the student sees it)'; end if;
  if p_request_id is not null and p_request_id !~ '^[A-Za-z0-9_-]{8,64}$' then raise exception 'bad request id'; end if;
  rid := 'tutor-grant:' || coalesce(p_request_id, gen_random_uuid()::text);
  perform 1 from profiles where id = p_user for update;
  if not found then raise exception 'student not found'; end if;
  select * into prev from token_ledger where user_id = p_user and request_id = rid;
  if found then return jsonb_build_object('tokens', prev.amount, 'balance', token_balance(p_user), 'duplicate', true); end if;
  insert into token_ledger(user_id, request_id, source, amount, requested, base, note, created_by)
  values (p_user, rid, 'tutor_grant', p_amount, p_amount, p_amount, why, auth.uid());
  perform notify(p_user, 'Your tutor gave you +' || p_amount || ' tokens', why, '/notifications');
  return jsonb_build_object('tokens', p_amount, 'balance', token_balance(p_user), 'duplicate', false);
end $$;

-- removes up to p_amount (never below 0) and tells the student why
create or replace function tutor_remove_tokens(p_user uuid, p_amount int, p_reason text, p_request_id text default null)
returns jsonb language plpgsql security definer set search_path = public as $$
declare why text := left(btrim(coalesce(p_reason, '')), 200); rid text; prev token_ledger%rowtype; bal int; n int;
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  if p_amount is null or p_amount not between 1 and 1000 then raise exception 'remove between 1 and 1000 tokens'; end if;
  if why = '' then raise exception 'add a reason (the student sees it)'; end if;
  if p_request_id is not null and p_request_id !~ '^[A-Za-z0-9_-]{8,64}$' then raise exception 'bad request id'; end if;
  rid := 'tutor-remove:' || coalesce(p_request_id, gen_random_uuid()::text);
  perform 1 from profiles where id = p_user for update;
  if not found then raise exception 'student not found'; end if;
  select * into prev from token_ledger where user_id = p_user and request_id = rid;
  if found then return jsonb_build_object('removed', -prev.amount, 'balance', token_balance(p_user), 'duplicate', true); end if;
  bal := token_balance(p_user);
  if bal <= 0 then raise exception 'they have no tokens to remove'; end if;
  n := least(p_amount, bal);
  insert into token_ledger(user_id, request_id, source, amount, requested, base, note, created_by)
  values (p_user, rid, 'tutor_remove', -n, -n, -n, why, auth.uid());
  perform notify(p_user, 'Your tutor removed ' || n || ' tokens', why, '/notifications');
  return jsonb_build_object('removed', n, 'balance', bal - n, 'duplicate', false);
end $$;

-- ================================================================ Scholar and comebacks
-- {scholar, days, needed, window_from, window_days, new_rule, comeback_on}. comeback_on = the first day another
-- comeback is allowed (null if they never used one).
create or replace function scholar_status(p_user uuid) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  win int := greatest(1, econ_int('scholar_window_days'));
  full_need int := econ_int('scholar_min_days');
  today date := today_local();
  first_day date; last_cb date; start_day date; hist int := 0; from_day date := today; n int := 0; need int := 1;
begin
  select min(day) into first_day from study_days where user_id = p_user;
  select max((used_at at time zone 'Indian/Mauritius')::date) into last_cb from comebacks where user_id = p_user;
  start_day := greatest(first_day, last_cb);                       -- a comeback restarts the window (greatest skips nulls)
  if start_day is not null then
    hist := today - start_day + 1;
    from_day := greatest(start_day, today - win + 1);
    select count(*) into n from study_days where user_id = p_user and day between from_day and today;
    -- under a full window of history: the same rule, scaled to the days they've had
    need := case when hist >= win then full_need else greatest(1, ceil(full_need::numeric * hist / win)::int) end;
  end if;
  return jsonb_build_object(
    'scholar', hist > 0 and n >= need, 'days', n, 'needed', need,
    'window_from', from_day, 'window_days', least(hist, win), 'new_rule', hist < win,
    'comeback_on', last_cb + econ_int('comeback_cooldown_days'));
end $$;

create or replace function my_scholar() returns jsonb
language plpgsql stable security definer set search_path = public as $$
begin
  if not is_approved() then raise exception 'not approved'; end if;
  return scholar_status(auth.uid());
end $$;

-- "The Comeback Kid" is a reward now, not a shop item (anyone who bought it keeps it)
insert into shop_items(id, code, kind, name, description, price, rarity, min_level, data, sort, active, reward_only)
values ('bea6220d-0fdc-5c63-ade8-25c6bd55a73b', 't-comeback', 'title', 'The Comeback Kid', 'Earned by making a comeback. Not sold.',
        0, 'epic', 1, '{"text": "The Comeback Kid"}'::jsonb, 47, false, true)
on conflict (kind, code) do update set active = false, reward_only = true, price = 0, min_level = 1,
  description = excluded.description;

create or replace function use_comeback() returns jsonb
language plpgsql security definer set search_path = public as $$
declare me uuid := auth.uid(); prof profiles%rowtype; st jsonb;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  select * into prof from profiles where id = me for update;
  if prof.role <> 'student' then raise exception 'only students can make a comeback'; end if;
  st := scholar_status(me);
  if (st->>'scholar')::boolean then raise exception 'you are a Scholar already: comebacks are for getting back on track'; end if;
  if not exists (select 1 from study_days where user_id = me and day < today_local()) then
    raise exception 'you need some history first: a comeback restarts your Scholar window';
  end if;
  if (st->>'comeback_on') is not null and today_local() < (st->>'comeback_on')::date then
    raise exception 'one comeback every % days: your next one is on %',
      econ_int('comeback_cooldown_days'), to_char((st->>'comeback_on')::date, 'DD Mon');
  end if;
  insert into comebacks(user_id, days_before, needed_before) values (me, (st->>'days')::int, (st->>'needed')::int);
  perform season_give(me, 'title', 't-comeback', 'The Comeback Kid', 'The Comeback Kid');
  perform notify(me, 'Comeback started', 'Your Scholar window starts again today. You earned the title The Comeback Kid: equip it in the Shop.', '/shop');
  return scholar_status(me);
end $$;

-- ================================================================ tutor (and SQL editor) overview
-- select * from token_overview();   works for the tutor on the site, and in the Supabase SQL editor
create or replace function token_overview() returns table(
  user_id uuid, display_name text, tier tier, tokens int, tokens_today int, capped_coins_this_week int,
  scholar boolean, study_days int, days_needed int, game_linked boolean)
language sql stable security definer set search_path = public as $$
  select p.id, p.display_name, p.tier, token_balance(p.id),
         (select coalesce(sum(l.amount), 0)::int from token_ledger l
           where l.user_id = p.id and l.source in ('quiz', 'streak', 'battle') and l.created_at >= local_day_start()),
         weekly_capped_coins(p.id),
         (s.st->>'scholar')::boolean, (s.st->>'days')::int, (s.st->>'needed')::int,
         p.game_roblox_id is not null
  from profiles p cross join lateral (select scholar_status(p.id) as st) s
  where (is_tutor() or auth.uid() is null) and p.role = 'student' and p.status = 'approved'
  order by p.display_name;
$$;

-- ================================================================ who may call what
-- (Supabase lets signed-in users run new functions by default, so internal ones are revoked explicitly)
do $$
declare f text;
begin
  -- internal: only other database functions and triggers use these
  foreach f in array array['econ(text)', 'econ_int(text)', 'local_day_start()', 'local_week_start()',
      'coin_capped_reason(text)', 'weekly_capped_coins(uuid)', 'token_balance(uuid)',
      'token_earn(uuid,text,int,text,text)', 'scholar_status(uuid)', 'token_ledger_append_only()',
      'tokens_on_quiz()', 'tokens_on_homework()', 'tokens_on_class()', 'tokens_on_battle()'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  -- signed-in users; each function checks who is calling (tutor-only ones check is_tutor())
  foreach f in array array['my_tokens()', 'convert_tokens(int,text)', 'my_scholar()', 'use_comeback()',
      'tutor_grant_tokens(uuid,int,text,text)', 'tutor_remove_tokens(uuid,int,text,text)', 'token_overview()'] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
revoke execute on function award_xp(uuid,int,text,text,tier,int,boolean) from public, anon, authenticated;
revoke all on function arcade_finish(text, int, boolean) from public, anon;
grant execute on function arcade_finish(text, int, boolean) to authenticated;
