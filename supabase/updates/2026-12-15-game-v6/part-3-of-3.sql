-- game-v6 (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Part 3 of 3: run the parts in order.

-- a student adds to their own book; the tutor adds to one student's book, or to everyone taking a course
create or replace function note_add(p_body text, p_topic text default null, p_student uuid default null, p_course uuid default null)
returns uuid language plpgsql security definer set search_path = public as $$
declare t text; tp text; v_id uuid;
begin
  if not is_approved() then raise exception 'not approved'; end if;
  t := note_text(p_body, 140);
  tp := case when btrim(coalesce(p_topic, '')) = '' then null else note_text(p_topic, 40) end;
  if is_tutor() then
    if p_student is null and p_course is null then raise exception 'pick a student or a course'; end if;
    if p_student is not null and not exists (select 1 from profiles where id = p_student and role = 'student') then
      raise exception 'no such student';
    end if;
    insert into study_notes(student_id, course_id, topic, body, from_tutor, created_by)
    values (p_student, p_course, tp, t, true, auth.uid()) returning id into v_id;
  else
    if p_student is not null and p_student <> auth.uid() then raise exception 'you can only write in your own book'; end if;
    if (select count(*) from study_notes where student_id = auth.uid() and not from_tutor) >= 50 then
      raise exception '50 notes is the most: delete one first';
    end if;
    insert into study_notes(student_id, course_id, topic, body, from_tutor, created_by)
    values (auth.uid(), p_course, tp, t, false, auth.uid()) returning id into v_id;
  end if;
  return v_id;
end $$;

-- a student deletes their own notes (not the tutor's); the tutor deletes any
create or replace function note_delete(p_id uuid) returns boolean
language plpgsql security definer set search_path = public as $$
begin
  if is_tutor() then
    delete from study_notes where id = p_id;
  else
    delete from study_notes where id = p_id and student_id = auth.uid() and not from_tutor;
  end if;
  return found;
end $$;

-- the game's book: up to p_count notes, mixed, never with a name (from_tutor says who wrote it)
create or replace function game_notes(p_roblox bigint, p_count int default 12) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; n int := least(greatest(coalesce(p_count, 12), 1), 20);
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  return jsonb_build_object('linked', true, 'notes', coalesce((
    select jsonb_agg(jsonb_build_object('id', x.id, 'topic', x.topic, 'text', x.body, 'from_tutor', x.from_tutor))
    from (select s.id, coalesce(s.topic, regexp_replace(s.course, '^(AS \+ A|O|AS|A) Level ', '')) as topic, s.body, s.from_tutor
          from notes_for(p.id) s order by random() limit n) x), '[]'::jsonb));
end $$;

-- ================================================================ v5 actions replaced by profile.track and milestone
drop function if exists game_track(bigint);

drop function if exists game_tycoon_complete(bigint);

create or replace function game_api_version() returns int language sql immutable as $$ select 6 $$;

-- ================================================================ who may call what
do $$ declare f text; begin
  foreach f in array array['grant_milestone(uuid,text)', 'track_tick()', 'track_info(uuid)', 'game_milestone(bigint,text)',
                           'game_profile(bigint)', 'game_leaderboard(text,integer,bigint)', 'game_quiz_answers(bigint,text,jsonb,text)',
                           'game_duel_result(text,jsonb)', 'notes_for(uuid)', 'game_notes(bigint,integer)', 'note_text(text,integer)',
                           'milestone_api_name(text)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
  foreach f in array array['my_notes()', 'note_add(text,text,uuid,uuid)', 'note_delete(uuid)'] loop
    execute format('revoke all on function %s from public, anon', f);
    execute format('grant execute on function %s to authenticated, service_role', f);
  end loop;
end $$;
