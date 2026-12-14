-- tokens-scholar (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 3: run the parts in order.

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
