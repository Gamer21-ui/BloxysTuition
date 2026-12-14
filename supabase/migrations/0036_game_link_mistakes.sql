-- Roblox game, step 1 (website side): verified game link, game answers, daily caps, and the Mistakes page.
-- Every wrong battle/game answer is also added to the "Fix my mistakes" deck. Safe to run twice.

-- ---------------------------------------------------------------- link (proven in-game with a short code)
alter table profiles add column if not exists game_roblox_id bigint;
alter table profiles add column if not exists game_linked_at timestamptz;
create unique index if not exists profiles_game_roblox on profiles(game_roblox_id) where game_roblox_id is not null;
-- (students can only update the columns granted in 0006_shop, so they can't set these themselves)

create table if not exists game_link_codes (
  code text primary key,
  user_id uuid not null unique references profiles(id) on delete cascade,
  expires_at timestamptz not null
);
alter table game_link_codes enable row level security;
revoke all on game_link_codes from anon, authenticated;
grant all on game_link_codes to service_role;

-- daily caps on what the game can send back to the website (tutor can change them)
alter table site_settings add column if not exists game_xp_cap int not null default 400;
alter table site_settings add column if not exists game_coin_cap int not null default 300;

-- answers given in the Roblox game (the website battles keep using battle_answers)
create table if not exists game_answers (
  id bigserial primary key,
  user_id uuid not null references profiles(id) on delete cascade,
  question_id uuid not null references questions(id) on delete cascade,
  match_id text not null,
  mode text not null check (char_length(mode) between 1 and 30),
  choice int,
  correct boolean not null,
  ms int,
  created_at timestamptz not null default now(),
  unique (user_id, match_id, question_id)
);
create index if not exists game_answers_user on game_answers(user_id, created_at desc);
alter table game_answers enable row level security;
drop policy if exists game_answers_select on game_answers;
create policy game_answers_select on game_answers for select using (user_id = auth.uid() or is_tutor());
revoke all on game_answers from anon, authenticated;
grant select on game_answers to authenticated;
grant all on game_answers to service_role;
grant usage, select on sequence game_answers_id_seq to service_role;

-- one reward per student per match (a match can't be paid twice)
create table if not exists game_matches (
  user_id uuid not null references profiles(id) on delete cascade,
  match_id text not null,
  mode text not null,
  won boolean,
  xp int not null default 0,
  coins int not null default 0,
  created_at timestamptz not null default now(),
  primary key (user_id, match_id)
);
alter table game_matches enable row level security;
drop policy if exists game_matches_select on game_matches;
create policy game_matches_select on game_matches for select using (user_id = auth.uid() or is_tutor());
revoke all on game_matches from anon, authenticated;
grant select on game_matches to authenticated;
grant all on game_matches to service_role;

-- ---------------------------------------------------------------- mistakes deck helper
-- adds a wrong answer to the spaced-repetition deck (same rule as quizzes: back tomorrow, box 0)
create or replace function deck_add_mistake(p_user uuid, p_question uuid) returns void
language plpgsql security definer set search_path = public as $$
declare q questions%rowtype;
begin
  select * into q from questions where id = p_question;
  if not found or q.source = 'order' then return; end if;   -- order questions can't be drilled as multiple choice
  insert into review_items(user_id, question_id, course_id, box, due_at)
  values (p_user, q.id, q.course_id, 0, now() + interval '1 day')
  on conflict (user_id, question_id) do update
    set box = 0, due_at = now() + interval '1 day', times_wrong = review_items.times_wrong + 1, updated_at = now();
end $$;
revoke execute on function deck_add_mistake(uuid, uuid) from public, anon, authenticated;

-- website battles: when a round is revealed, everyone who answered it wrong gets it in their deck
create or replace function battle_round_revealed() returns trigger
language plpgsql security definer set search_path = public as $$
declare a record;
begin
  for a in select user_id from battle_answers
           where battle_id = new.battle_id and round_no = new.round_no and correct = false and user_id is not null loop
    perform deck_add_mistake(a.user_id, new.question_id);
  end loop;
  return new;
end $$;
revoke execute on function battle_round_revealed() from public, anon, authenticated;
drop trigger if exists battle_round_revealed on battle_rounds;
create trigger battle_round_revealed after update of correct on battle_rounds
  for each row when (old.correct is null and new.correct is not null) execute function battle_round_revealed();

-- ---------------------------------------------------------------- Mistakes page
-- Every wrong answer the signed-in student gave in a battle or the game, newest first, with the right answer.
-- Only rounds that have already been revealed are shown, so this can't be used to peek during a live battle.
drop function if exists my_mistakes();
create or replace function my_mistakes() returns table(
  question_id uuid, course_id uuid, chapter_id uuid, source text, prompt text, options jsonb, explanation text, guide text,
  choice int, order_given int[], correct int, order_key int[], times_wrong int, last_at timestamptz, played_in text, fixed boolean
) language sql stable security definer set search_path = public as $$
  with wrong as (
    select r.question_id, a.choice, a.order_given, b.created_at as at,
           case b.style when 'ranked' then 'Ranked battle' when 'pressure' then 'Pressure battle' when 'duel' then 'Past-paper duel'
                        when 'race' then 'Order race' else 'Battle' end as played_in
    from battle_answers a
    join battles b on b.id = a.battle_id
    join battle_rounds r on r.battle_id = a.battle_id and r.round_no = a.round_no
    where a.user_id = auth.uid() and a.correct = false
      and (b.status in ('finished', 'cancelled') or a.round_no < b.current_round or (a.round_no = b.current_round and b.phase = 'reveal'))
    union all
    select g.question_id, g.choice, null, g.created_at, 'Roblox: ' || g.mode
    from game_answers g where g.user_id = auth.uid() and g.correct = false
  ), rights as (
    select r.question_id, b.created_at as at from battle_answers a
      join battles b on b.id = a.battle_id join battle_rounds r on r.battle_id = a.battle_id and r.round_no = a.round_no
      where a.user_id = auth.uid() and a.correct
    union all
    select g.question_id, g.created_at from game_answers g where g.user_id = auth.uid() and g.correct
  ), latest as (
    select distinct on (w.question_id) w.*, count(*) over (partition by w.question_id) as n
    from wrong w order by w.question_id, w.at desc
  )
  select q.id, q.course_id, q.chapter_id, q.source, q.prompt, q.options, q.explanation, k.guide,
         l.choice, l.order_given, k.correct, k.order_key, l.n::int, l.at, l.played_in,
         exists (select 1 from rights x where x.question_id = l.question_id and x.at > l.at)
  from latest l join questions q on q.id = l.question_id left join question_keys k on k.question_id = q.id
  where auth.uid() is not null
  order by l.at desc
  limit 500;
$$;
revoke execute on function my_mistakes() from public, anon;
grant execute on function my_mistakes() to authenticated;

-- ---------------------------------------------------------------- student: link code
-- A 6-character code, valid 10 minutes. The student types it into the Roblox game to prove the account is theirs.
create or replace function game_link_code() returns jsonb
language plpgsql security definer set search_path = public as $$
declare c text; alphabet text := 'ABCDEFGHJKMNPQRSTUVWXYZ23456789'; i int; tries int := 0;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  delete from game_link_codes where user_id = auth.uid() or expires_at < now();
  loop
    c := '';
    for i in 1..6 loop c := c || substr(alphabet, 1 + floor(random() * length(alphabet))::int, 1); end loop;
    begin
      insert into game_link_codes(code, user_id, expires_at) values (c, auth.uid(), now() + interval '10 minutes');
      exit;
    exception when unique_violation then
      tries := tries + 1; if tries > 5 then raise; end if;
    end;
  end loop;
  return jsonb_build_object('code', c, 'expires_at', now() + interval '10 minutes');
end $$;
revoke execute on function game_link_code() from public, anon;
grant execute on function game_link_code() to authenticated;

create or replace function game_unlink() returns void
language plpgsql security definer set search_path = public as $$
begin
  if auth.uid() is null then raise exception 'not signed in'; end if;
  update profiles set game_roblox_id = null, game_linked_at = null where id = auth.uid();
  delete from game_link_codes where user_id = auth.uid();
end $$;
revoke execute on function game_unlink() from public, anon;
grant execute on function game_unlink() to authenticated;

create or replace function tutor_set_game_caps(p_xp int, p_coins int) returns void
language plpgsql security definer set search_path = public as $$
begin
  if not is_tutor() then raise exception 'tutor only'; end if;
  if p_xp not between 0 and 5000 or p_coins not between 0 and 5000 then raise exception 'caps must be between 0 and 5000'; end if;
  update site_settings set game_xp_cap = p_xp, game_coin_cap = p_coins where id = 1;
end $$;
revoke execute on function tutor_set_game_caps(int, int) from public, anon;
grant execute on function tutor_set_game_caps(int, int) to authenticated;

-- ---------------------------------------------------------------- game server (service role only, via /api/game)
-- what the game may still send back today
create or replace function game_today(p_user uuid) returns jsonb
language sql stable security definer set search_path = public as $$
  select jsonb_build_object(
    'xp_used', coalesce(sum(e.amount), 0), 'coins_used', coalesce(sum(e.coins), 0),
    'xp_cap', (select game_xp_cap from site_settings where id = 1), 'coin_cap', (select game_coin_cap from site_settings where id = 1))
  from xp_events e
  where e.user_id = p_user and e.reason = 'game' and (e.created_at at time zone 'Indian/Mauritius')::date = today_local();
$$;
revoke execute on function game_today(uuid) from public, anon, authenticated;

-- everything the game shows about a student (level, prestige, cosmetics, subjects)
create or replace function game_profile(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object(
    'linked', true, 'name', p.display_name, 'role', p.role, 'tier', p.tier, 'subjects', to_jsonb(p.subjects),
    'xp', p.xp, 'level', level_from_xp(p.xp), 'prestige', coalesce(p.prestige, 0), 'xp_boost', 1 + 0.15 * coalesce(p.prestige, 0),
    'coins', p.coins, 'streak', p.streak, 'title', p.title, 'name_style', p.name_style, 'frame', p.frame,
    'today', game_today(p.id));
end $$;
revoke execute on function game_profile(bigint) from public, anon, authenticated;

-- the code typed in-game: links that Roblox account to the student who made the code
create or replace function game_redeem_link(p_code text, p_roblox bigint) returns jsonb
language plpgsql security definer set search_path = public as $$
declare lc game_link_codes%rowtype;
begin
  select * into lc from game_link_codes where code = upper(btrim(p_code)) and expires_at > now();
  if not found then return jsonb_build_object('ok', false, 'error', 'That code is wrong or has expired. Make a new one on the website.'); end if;
  -- one Roblox account per student: moving it frees the old link
  update profiles set game_roblox_id = null, game_linked_at = null where game_roblox_id = p_roblox and id <> lc.user_id;
  update profiles set game_roblox_id = p_roblox, game_linked_at = now() where id = lc.user_id;
  delete from game_link_codes where code = lc.code;
  perform notify(lc.user_id, '🎮 Roblox game linked', 'Your website level, prestige and cosmetics now count in the game.', '/me');
  return jsonb_build_object('ok', true) || game_profile(p_roblox);
end $$;
revoke execute on function game_redeem_link(text, bigint) from public, anon, authenticated;

-- questions for a match, with the answer (the game server is trusted; players' computers never get this)
create or replace function game_questions(p_roblox bigint, p_count int default 5) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; n int := least(greatest(coalesce(p_count, 5), 1), 20); res jsonb;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  with pool as (
    select q.id, q.prompt, q.options, k.correct, c.title as course, ch.title as chapter, ch.number
    from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id
    join chapters ch on ch.id = q.chapter_id
    where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at)
      and jsonb_array_length(q.options) between 2 and 6
      and (p.id is null or p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects))
      and (p.id is null or c.tier = p.tier)
  )
  select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) into res from (select * from pool order by random() limit n) x;
  -- a student whose level/subjects have no questions yet still gets some
  if jsonb_array_length(res) = 0 and p.id is not null then
    select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) into res from (
      select q.id, q.prompt, q.options, k.correct, c.title as course, ch.title as chapter, ch.number
      from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id join chapters ch on ch.id = q.chapter_id
      where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at) and jsonb_array_length(q.options) between 2 and 6
      order by random() limit n) x;
  end if;
  return res;
end $$;
revoke execute on function game_questions(bigint, int) from public, anon, authenticated;

-- end of a match: record answers (checked here, not trusted from the game), log mistakes, pay XP/coins under the daily cap.
-- p_answers = [{"question_id": "...", "choice": 2, "ms": 3100}, ...]
create or replace function game_record(p_roblox bigint, p_match text, p_mode text, p_won boolean, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  p profiles%rowtype; a jsonb; qid uuid; ch int; ok boolean; v_key int;
  n_right int := 0; n_wrong int := 0; base_xp int; v_coins int; mult numeric; today jsonb; xp_left int; coin_left int; res jsonb;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_match is null or char_length(p_match) not between 4 and 80 then raise exception 'bad match id'; end if;
  if p_mode is null or char_length(p_mode) not between 1 and 30 then raise exception 'bad mode'; end if;
  if jsonb_typeof(p_answers) <> 'array' or jsonb_array_length(p_answers) > 30 then raise exception 'bad answers'; end if;
  insert into game_matches(user_id, match_id, mode, won) values (p.id, p_match, p_mode, p_won) on conflict do nothing;
  if not found then return jsonb_build_object('linked', true, 'duplicate', true); end if;

  for a in select * from jsonb_array_elements(p_answers) loop
    begin qid := (a->>'question_id')::uuid; exception when others then continue; end;
    ch := nullif(a->>'choice', '')::int;
    select k.correct into v_key from question_keys k where k.question_id = qid;
    if not found then continue; end if;
    ok := ch is not null and ch = v_key;
    insert into game_answers(user_id, question_id, match_id, mode, choice, correct, ms)
    values (p.id, qid, p_match, p_mode, ch, ok, least(greatest(nullif(a->>'ms', '')::int, 0), 600000))
    on conflict do nothing;
    if not found then continue; end if;
    if ok then n_right := n_right + 1;
    elsif ch is not null then n_wrong := n_wrong + 1; perform deck_add_mistake(p.id, qid);
    end if;
  end loop;

  -- every right answer earns XP, win or lose; winning adds a bonus
  base_xp := n_right * 5 + case when p_won then 20 else 0 end;
  v_coins := case when p_won then 25 else 5 end;
  mult := 1 + 0.15 * coalesce(p.prestige, 0);
  today := game_today(p.id);
  xp_left := greatest(0, (today->>'xp_cap')::int - (today->>'xp_used')::int);
  coin_left := greatest(0, (today->>'coin_cap')::int - (today->>'coins_used')::int);
  base_xp := least(base_xp, floor(xp_left / mult)::int);   -- after the prestige boost it still fits under the cap
  v_coins := least(v_coins, coin_left);
  res := award_xp(p.id, base_xp, 'game', p_mode || ':' || p_match, null, v_coins, false);
  update game_matches gm set xp = coalesce((res->>'xp')::int, 0), coins = v_coins where gm.user_id = p.id and gm.match_id = p_match;
  return jsonb_build_object('linked', true, 'right', n_right, 'wrong', n_wrong, 'xp', coalesce((res->>'xp')::int, 0), 'coins', v_coins,
                            'leveled_up', coalesce((res->>'leveled_up')::boolean, false), 'capped', xp_left <= 0 and coin_left <= 0,
                            'today', game_today(p.id));
end $$;
revoke execute on function game_record(bigint, text, text, boolean, jsonb) from public, anon, authenticated;

do $$ declare f text; begin
  foreach f in array array['game_today(uuid)', 'game_profile(bigint)', 'game_redeem_link(text,bigint)',
                           'game_questions(bigint,int)', 'game_record(bigint,text,text,boolean,jsonb)', 'deck_add_mistake(uuid,uuid)'] loop
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
