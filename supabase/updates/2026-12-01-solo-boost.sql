-- 2v1 battles (1 Dec 2026): a player alone against two scores double. Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 2v1 battles: a player alone on a 2v2 team scores double, so 2 vs 1 is a fair fight.
-- The boost is applied once per round, at the reveal, to the round's points (so the round strip and totals match).
create or replace function battle_reveal(p_battle uuid) returns void
language plpgsql security definer set search_path = public as $$
declare b battles%rowtype; k int; n1 int; n2 int;
begin
  select * into b from battles where id = p_battle;
  select qk.correct into k from battle_rounds r join question_keys qk on qk.question_id = r.question_id
  where r.battle_id = b.id and r.round_no = b.current_round;
  update battle_rounds set correct = k where battle_id = b.id and round_no = b.current_round;
  -- solo boost: in a 2v2 lobby, a team of 1 facing a team of 2 gets double points
  if b.mode = '2v2' then
    select count(*) filter (where team = 1), count(*) filter (where team = 2) into n1, n2 from battle_players where battle_id = b.id;
    if (n1 = 1 and n2 = 2) or (n1 = 2 and n2 = 1) then
      update battle_answers a set points = a.points * 2
      where a.battle_id = b.id and a.round_no = b.current_round and not a.revealed and a.points > 0
        and (select team from battle_players p where p.battle_id = b.id and p.user_id = a.user_id) = case when n1 = 1 then 1 else 2 end;
    end if;
  end if;
  -- add each answer's points once (a repeated reveal can't count them twice)
  update battle_players p set score = p.score + coalesce((select a.points from battle_answers a
      where a.battle_id = b.id and a.round_no = b.current_round and a.user_id = p.user_id and not a.revealed), 0)
  where p.battle_id = b.id;
  update battle_answers set revealed = true where battle_id = b.id and round_no = b.current_round;
  update battles set phase = 'reveal', phase_started_at = now() where id = b.id;
end $$;
revoke execute on function battle_reveal(uuid) from public, anon, authenticated;
