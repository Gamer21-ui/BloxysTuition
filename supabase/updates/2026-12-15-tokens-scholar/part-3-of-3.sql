-- tokens-scholar (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 3 of 3: run the parts in order.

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
