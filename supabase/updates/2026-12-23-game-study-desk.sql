-- game-study-desk (2026-12-23). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- 0050: Roblox game API v8: the study desk in the game's study flat (Notes, Questions and Homework tabs).
-- From the game branch's request roblox/docs/website-requests/0049_game_study_desk.sql. Needs 0049 (v7) first:
-- game_api_version() 8 tells the game both are in. Safe to run twice. No UPDATE or DELETE.
--
--   * game_homework(p_roblox): what the student still has to hand in, as on their Homework page: live assignments
--     of courses at their level (O Level, or AS and A Level) and in their subjects, not submitted, not skipped, with
--     their own due date (any extension added). Soonest first, no deadline last, at most 20. No names, no files,
--     no marks.
--   * game_notes(p_roblox, p_count, p_subject): each note says its subject (the subject key of its course, like
--     'computer-science', or null for a note with no course), and p_subject keeps only that subject's notes.

-- v8 says v7 is in too, so stop here (nothing changes) if the v7 update hasn't been run
do $$ begin
  if to_regprocedure('game_questions(bigint,integer,jsonb)') is null then
    raise exception 'Run the game question scope update (0049, API v7) first, then this one';
  end if;
end $$;

-- ================================================================ homework
create or replace function game_homework(p_roblox bigint) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object('linked', true, 'homework', coalesce((
    select jsonb_agg(jsonb_build_object(
             'id', x.id, 'title', x.title, 'kind', x.kind, 'subject', x.subject, 'course', x.course,
             'due_at', x.due_at, 'xp', x.xp_reward)
           order by x.due_at asc nulls last, x.title)
    from (
      select a.id, a.title, a.kind, subject_of(c.slug) as subject, c.title as course, a.xp_reward,
             a.due_at + make_interval(hours => coalesce(o.extra_hours, 0)) as due_at
      from assignments a
      join courses c on c.id = a.course_id
      left join assignment_overrides o on o.assignment_id = a.id and o.user_id = p.id
      where is_live(a.status, a.release_at)
        and c.active
        -- the student's level, as the Homework page's own tab: O Level, or AS and A Level together
        and (case when p.tier = 'O' then c.tier = 'O' else c.tier in ('AS', 'A') end)
        and (p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects))
        and not coalesce(o.exempt, false)
        and not exists (select 1 from submissions s where s.assignment_id = a.id and s.user_id = p.id)
      order by a.due_at + make_interval(hours => coalesce(o.extra_hours, 0)) asc nulls last, a.title
      limit 20
    ) x), '[]'::jsonb));
end $$;

-- ================================================================ notes with their subject
-- (a new parameter changes the signature: the old one goes first)
drop function if exists game_notes(bigint, integer);
create or replace function game_notes(p_roblox bigint, p_count int default 12, p_subject text default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; n int := least(greatest(coalesce(p_count, 12), 1), 20);
begin
  if p_subject is not null and p_subject !~ '^[a-z][a-z0-9-]{1,39}$' then raise exception 'bad subject'; end if;
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object('linked', true, 'notes', coalesce((
    select jsonb_agg(jsonb_build_object('id', x.id, 'topic', x.topic, 'text', x.body, 'from_tutor', x.from_tutor,
                                        'subject', x.subject))
    from (select s.id, coalesce(s.topic, regexp_replace(s.course, '^(AS \+ A|O|AS|A) Level ', '')) as topic, s.body,
                 s.from_tutor, subject_of(c.slug) as subject
          from notes_for(p.id) s left join courses c on c.id = s.course_id
          where p_subject is null or subject_of(c.slug) = p_subject
          order by random() limit n) x), '[]'::jsonb));
end $$;

-- version 8, unless a later update already set more (running this file again after a later version keeps a later version on)
do $$ begin
  if game_api_version() < 8 then
    execute 'create or replace function game_api_version() returns int language sql immutable as $v$ select 8 $v$';
  end if;
end $$;

-- ================================================================ who may call what
do $$ declare f text; begin
  foreach f in array array['game_homework(bigint)', 'game_notes(bigint,integer,text)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;

-- ================================================================ check: the last result should read installed = true, db_version 8
select to_regprocedure('game_homework(bigint)') is not null and to_regprocedure('game_notes(bigint,integer,text)') is not null
  and to_regprocedure('game_notes(bigint,integer)') is null and game_api_version() >= 8
  and coalesce(not has_function_privilege('authenticated', to_regprocedure('game_homework(bigint)')::oid, 'execute'), false) as installed,
  game_api_version() as db_version;
