-- Game API v7: questions by subject and chapter (for the Roblox game's 1v1 pad and question rounds).
-- Written by the Roblox side as a REQUEST: copy it into supabase/migrations/ on the website branch, change the route
-- as described in docs/website-requests/README.md, bump GAME_API_VERSION to 7, then run it in Supabase.
-- Safe to run twice. No UPDATE or DELETE (pg-safeupdate is not involved).
--
-- game_questions(p_roblox, p_count, p_scope):
--   p_scope null  -> as before (the student's level and subjects), but chapters the student has already done a quiz
--                    on come first ("chapters where known"), then the rest of their subjects.
--   p_scope given -> {"subjects": ["business"], "chapters": [{"subject": "computer-science", "number": "12"}]}:
--                    only questions in those subjects, or in those chapters, still at the student's level.
--                    Empty when nothing fits: the game fills up with general questions itself.

-- the 2-argument version must go, or a call with named arguments would match two functions
drop function if exists game_questions(bigint, int);

create or replace function game_questions(p_roblox bigint, p_count int default 5, p_scope jsonb default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare
  p profiles%rowtype;
  n int := least(greatest(coalesce(p_count, 5), 1), 20);
  res jsonb;
  v_subjects text[];
  v_chapters jsonb;
  scoped boolean := p_scope is not null and jsonb_typeof(p_scope) = 'object';
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if scoped then
    select coalesce(array_agg(x), '{}') into v_subjects
      from (select jsonb_array_elements_text(coalesce(p_scope->'subjects', '[]'::jsonb)) x limit 8) s;
    v_chapters := case when jsonb_typeof(p_scope->'chapters') = 'array' then p_scope->'chapters' else '[]'::jsonb end;
    if jsonb_array_length(v_chapters) > 320 then raise exception 'too many chapters'; end if;
  end if;

  with pool as (
    select q.id, q.prompt, q.options, k.correct, c.title as course, ch.title as chapter, ch.number,
           -- chapters the student has done a quiz on come first
           exists (select 1 from quiz_attempts a join quizzes z on z.id = a.quiz_id
                   where p.id is not null and a.user_id = p.id and z.chapter_id = ch.id) as studied
    from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id
    join chapters ch on ch.id = q.chapter_id
    where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at)
      and jsonb_array_length(q.options) between 2 and 6
      and (p.id is null or c.tier = p.tier)
      and (
        (not scoped and (p.id is null or p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects)))
        or (scoped and (
          subject_of(c.slug) = any(v_subjects)
          or exists (select 1 from jsonb_array_elements(v_chapters) e
                     where e->>'subject' = subject_of(c.slug) and e->>'number' = ch.number)))
      )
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

create or replace function game_api_version() returns int language sql immutable as $$ select 7 $$;
