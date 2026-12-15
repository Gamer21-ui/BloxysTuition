-- Roblox game link, game answers, daily caps and the Mistakes page. Runs after social.sql.
\set ON_ERROR_STOP 1
reset role;
create or replace function pg_temp.as_user(u text) returns void language sql as $$ select set_config('request.jwt.claim.sub', u, false); $$;
\set ava '00000000-0000-0000-0000-000000000002'
\set ben '00000000-0000-0000-0000-000000000003'

-- students can't link an account themselves (only through a code redeemed by the game server)
set role authenticated; select pg_temp.as_user(:'ava');
do $$ begin update profiles set game_roblox_id = 999 where id = auth.uid(); raise exception 'student set their own game link!';
exception when insufficient_privilege then raise notice 'ok: link column is not editable by students'; end $$;
-- and can't call the game server's functions
do $$ begin perform game_record(1, 'm-hack', 'pvp', true, '[]'); raise exception 'student called game_record!';
exception when insufficient_privilege then raise notice 'ok: game functions are server-only'; end $$;

select (game_link_code())->>'code' as code \gset
select :'code' ~ '^[A-Z2-9]{6}$' as code_shape_ok;

reset role; set role service_role;
select (game_redeem_link('nope00', 4242))->>'ok' as bad_code_should_be_false;
select (game_redeem_link(lower(:'code'), 4242))->>'ok' as redeemed_should_be_true;
select (game_redeem_link(:'code', 4242))->>'ok' as code_single_use_should_be_false;
do $$ begin
  if (game_profile(4242))->>'name' <> 'Ava' then raise exception 'profile not linked to Ava'; end if;
  if ((game_profile(7777))->>'linked')::boolean then raise exception 'unknown roblox id looks linked'; end if;
  if jsonb_array_length(game_questions(4242, 5)) = 0 then raise exception 'no questions for Ava'; end if;
  if jsonb_array_length(game_questions(7777, 3)) <> 3 then raise exception 'unlinked players should still get questions'; end if;
  raise notice 'ok: link, profile and questions';
end $$;

-- a match: one right, one wrong (the game's own idea of "correct" is never trusted)
select q.id as qright, k.correct as kright from questions q join question_keys k on k.question_id = q.id
  where q.source = 'quiz' and jsonb_array_length(q.options) = 4 order by q.id limit 1 \gset
select q.id as qwrong, (k.correct + 1) % 4 as kwrong from questions q join question_keys k on k.question_id = q.id
  where q.source = 'quiz' and jsonb_array_length(q.options) = 4 order by q.id offset 1 limit 1 \gset
select game_record(4242, 'match-0001', 'pvp-1v1', true,
  jsonb_build_array(jsonb_build_object('question_id', :'qright', 'choice', :kright, 'ms', 2000),
                    jsonb_build_object('question_id', :'qwrong', 'choice', :kwrong, 'ms', 3000))) as r \gset
reset role;
do $$ begin
  if (select count(*) from game_answers where user_id = '00000000-0000-0000-0000-000000000002') <> 2 then raise exception 'answers not stored'; end if;
  if (select count(*) from game_answers where correct) <> 1 then raise exception 'correctness not checked server-side'; end if;
  if not exists (select 1 from review_items r join game_answers g on g.question_id = r.question_id and not g.correct
                 where r.user_id = '00000000-0000-0000-0000-000000000002') then raise exception 'wrong game answer not in deck'; end if;
  if (select xp from game_matches where match_id = 'match-0001') <= 0 then raise exception 'no XP paid'; end if;
  if (select coins from game_matches where match_id = 'match-0001') <> 0 then raise exception 'game wins should pay no coins (0039)'; end if;
  raise notice 'ok: match recorded, mistake in deck, XP paid (no coins: wins pay study tokens through mini-games)';
end $$;
set role service_role;
select (game_record(4242, 'match-0001', 'pvp-1v1', true, '[]'))->>'duplicate' as same_match_twice_should_be_true;

-- daily cap: once used up, nothing more is paid
reset role; update site_settings set game_xp_cap = 0, game_coin_cap = 0 where id = 1; set role service_role;
select (game_record(4242, 'match-0002', 'pvp-1v1', true, jsonb_build_array(jsonb_build_object('question_id', :'qright', 'choice', :kright)))) as capped \gset
reset role;
do $$ begin
  if (select xp + coins from game_matches where match_id = 'match-0002') <> 0 then raise exception 'cap ignored'; end if;
  raise notice 'ok: daily cap';
end $$;
update site_settings set game_xp_cap = 400, game_coin_cap = 300 where id = 1;

-- website battle: a wrong answer goes into the deck when the round is revealed
insert into battles(id, code, mode, host_id, status, current_round, phase)
  values ('00000000-0000-0000-0000-00000000b001', 'GAMETEST', '1v1', '00000000-0000-0000-0000-000000000002', 'live', 1, 'question');
insert into battle_rounds(battle_id, round_no, question_id) values ('00000000-0000-0000-0000-00000000b001', 1, :'qright');
insert into battle_answers(battle_id, round_no, user_id, choice, correct) values ('00000000-0000-0000-0000-00000000b001', 1, :'ben', (:kright + 1) % 4, false);
set role authenticated; select pg_temp.as_user(:'ben');
select count(*) as ben_before from my_mistakes() \gset
select exists (select 1 from my_mistakes() where question_id = :'qright') as peek \gset
reset role;
update battle_rounds set correct = :kright where battle_id = '00000000-0000-0000-0000-00000000b001';
update battles set phase = 'reveal' where id = '00000000-0000-0000-0000-00000000b001';
select exists (select 1 from review_items where user_id = :'ben' and question_id = :'qright') as in_deck \gset
set role authenticated; select pg_temp.as_user(:'ben');
select count(*) as ben_after, coalesce(bool_and(correct is not null), false) as with_answer from my_mistakes() where question_id = :'qright' \gset
select count(*) as ben_peeks_at_others from game_answers \gset
reset role;
create or replace function pg_temp.check(ok boolean, msg text) returns void language plpgsql as $f$
begin if not coalesce(ok, false) then raise exception 'FAILED: %', msg; end if; raise notice 'ok: %', msg; end $f$;
select pg_temp.check(not :'peek'::boolean, 'battle mistake (and its answer) hidden until the round is revealed');
select pg_temp.check(:'in_deck'::boolean, 'battle mistake added to the deck on reveal');
select pg_temp.check(:ben_after = 1 and :'with_answer'::boolean, 'revealed battle mistake shown on the page with its answer');
select pg_temp.check(:ben_peeks_at_others = 0, 'game answers are private');
set role authenticated; select pg_temp.as_user(:'ben');
select pg_temp.as_user(:'ava');
do $$ begin
  if (select count(*) from my_mistakes() where played_in like 'Roblox%') <> 1 then raise exception 'Ava should see her game mistake'; end if;
  raise notice 'ok: mistakes page';
end $$;
select game_unlink();
reset role;
do $$ begin
  if exists (select 1 from profiles where game_roblox_id = 4242) then raise exception 'unlink failed'; end if;
  raise notice 'ok: unlink';
end $$;
