-- game-question-scope (2026-12-23). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0049: Roblox game API v7: questions by subject and chapter (the game's 1v1 pad and every question round).
-- From the game branch's request roblox/docs/website-requests/0046_game_question_scope.sql.
-- Safe to run twice. No UPDATE or DELETE.
--
-- game_questions(p_roblox, p_count, p_scope):
--   no scope      -> as before (the student's level and subjects), but chapters the student has finished a quiz on
--                    come first, then the rest of their subjects. A scope with no subjects and no chapters is the
--                    same (in the game an empty scope means "all my subjects").
--   p_scope given -> {"subjects": ["business"], "chapters": [{"subject": "computer-science", "number": "12"}]}:
--                    only questions in those subjects, or in those chapters, still at the student's level.
--                    [] when nothing fits: the game fills up with general questions itself.

-- the 2-argument version must go, or a call with named arguments would match two functions
drop function if exists game_questions(bigint, int);

create or replace function game_questions(p_roblox bigint, p_count int default 5, p_scope jsonb default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  p profiles%rowtype;
  n int := least(greatest(coalesce(p_count, 5), 1), 20);
  res jsonb;
  v_subjects text[] := '{}';
  v_chapters text[] := '{}';   -- 'computer-science:12'
  v_studied uuid[] := '{}';
  scoped boolean;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if jsonb_typeof(p_scope) = 'object' then
    if jsonb_typeof(p_scope -> 'subjects') = 'array' then
      select coalesce(array_agg(x), '{}') into v_subjects
        from (select jsonb_array_elements_text(p_scope -> 'subjects') x limit 8) s;
    end if;
    if jsonb_typeof(p_scope -> 'chapters') = 'array' then
      if jsonb_array_length(p_scope -> 'chapters') > 320 then raise exception 'too many chapters'; end if;
      select coalesce(array_agg((e ->> 'subject') || ':' || (e ->> 'number')), '{}') into v_chapters
        from jsonb_array_elements(p_scope -> 'chapters') e
        where e ->> 'subject' is not null and e ->> 'number' is not null;
    end if;
  end if;
  scoped := cardinality(v_subjects) > 0 or cardinality(v_chapters) > 0;
  -- chapters the student has finished a quiz on come first
  if p.id is not null then
    select coalesce(array_agg(distinct z.chapter_id), '{}') into v_studied
      from quiz_attempts a join quizzes z on z.id = a.quiz_id
      where a.user_id = p.id and a.finished_at is not null and z.chapter_id is not null;
  end if;

  with pool as (
    select q.id, q.prompt, q.options, k.correct, c.title as course, ch.title as chapter, ch.number,
           ch.id = any(v_studied) as studied
    from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id
    join chapters ch on ch.id = q.chapter_id
    where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at)
      and jsonb_array_length(q.options) between 2 and 6
      and (p.id is null or c.tier = p.tier)
      and case when scoped then subject_of(c.slug) = any(v_subjects) or subject_of(c.slug) || ':' || ch.number = any(v_chapters)
               else p.id is null or p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects) end
  )
  select coalesce(jsonb_agg(to_jsonb(x) - 'studied'), '[]'::jsonb) into res
  from (select * from pool order by studied desc, random() limit n) x;

  -- no scope: a student whose level/subjects have no questions yet still gets some (as before)
  if not scoped and jsonb_array_length(res) = 0 and p.id is not null then
    select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) into res from (
      select q.id, q.prompt, q.options, k.correct, c.title as course, ch.title as chapter, ch.number
      from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id join chapters ch on ch.id = q.chapter_id
      where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at) and jsonb_array_length(q.options) between 2 and 6
      order by random() limit n) x;
  end if;
  return res;
end $$;
revoke execute on function game_questions(bigint, int, jsonb) from public, anon, authenticated;
grant execute on function game_questions(bigint, int, jsonb) to service_role;

-- version 7, unless a later update already set more (running this file again after v8 keeps v8 on)
do $$ begin
  if game_api_version() < 7 then
    execute 'create or replace function game_api_version() returns int language sql immutable as $v$ select 7 $v$';
  end if;
end $$;

-- ================================================================ check: the last result should read installed = true, db_version 7 (8 once v8 is in)
select to_regprocedure('game_questions(bigint,integer,jsonb)') is not null and to_regprocedure('game_questions(bigint,integer)') is null
  and game_api_version() >= 7
  and coalesce(not has_function_privilege('authenticated', to_regprocedure('game_questions(bigint,integer,jsonb)')::oid, 'execute'), false) as installed,
  game_api_version() as db_version;
