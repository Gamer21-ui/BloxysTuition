-- game-api (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 2 of 2: run the parts in order.

-- game_record (from 0036): the same, except a match no longer pays coins (wins pay study tokens through mini-games).
-- Every right answer still earns 5 XP and a win +20 XP, times the prestige boost, under the tutor's daily XP cap.
create or replace function game_record(p_roblox bigint, p_match text, p_mode text, p_won boolean, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  p profiles%rowtype; a jsonb; qid uuid; ch int; ok boolean; v_key int;
  n_right int := 0; n_wrong int := 0; base_xp int; mult numeric; today jsonb; xp_left int; res jsonb;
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

  base_xp := n_right * 5 + case when p_won then 20 else 0 end;
  mult := 1 + 0.15 * coalesce(p.prestige, 0);
  today := game_today(p.id);
  xp_left := greatest(0, (today->>'xp_cap')::int - (today->>'xp_used')::int);
  base_xp := least(base_xp, floor(xp_left / mult)::int);   -- after the prestige boost it still fits under the cap
  res := award_xp(p.id, base_xp, 'game', p_mode || ':' || p_match, null, 0, false);
  update game_matches gm set xp = coalesce((res->>'xp')::int, 0), coins = 0 where gm.user_id = p.id and gm.match_id = p_match;
  return jsonb_build_object('linked', true, 'right', n_right, 'wrong', n_wrong, 'xp', coalesce((res->>'xp')::int, 0), 'coins', 0,
                            'leveled_up', coalesce((res->>'leveled_up')::boolean, false), 'capped', xp_left <= 0,
                            'today', game_today(p.id));
end $$;

-- which version of the game API the database is ready for (the API's "ping" reports it)
create or replace function game_api_version() returns int language sql immutable as $$ select 2 $$;

-- ================================================================ only the game server (service_role) may call these
do $$ declare f text; begin
  foreach f in array array['minigame_won_today(uuid)', 'minigame_state(text)', 'minigame_close(text,text)', 'minigame_expire()',
                           'minigame_start(text,text,jsonb)', 'minigame_finish(text,jsonb)', 'minigame_cancel(text)',
                           'game_wallet(bigint)', 'game_profile(bigint)', 'game_record(bigint,text,text,boolean,jsonb)',
                           'game_api_version()'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
