-- revision-speedups (2026-12-15). Paste into Supabase > SQL Editor > Run. Safe to run more than once.
-- Bloxy's Academy x Roblox, phase 8: revision speed-ups. Safe to run twice.
-- Needs 0042 first. NOT run yet: Fun runs it by hand in Supabase.
--
-- 8a. While a tycoon upgrade is building, the game asks for revision questions (API "speedup_questions") and sends
--     the answers back (API "speedup"). Each right answer cuts speedup_percent_per_right (10%) of that build's time,
--     never more than half of it in total (speedup_max_percent, 50, can only be lowered). Questions only come from the
--     student's own O Level, AS and A Level subjects at their level: courses with a 4-digit Cambridge syllabus code,
--     so never skills courses like Microsoft Office or Excel. No XP, coins or tokens: the reward is the shorter timer.
--     Wrong answers to question-bank questions go into the student's "Fix my mistakes" deck.
-- 8b. On a student's tutor page, the tutor writes revision questions for that student about what they just learnt
--     (their latest classes are shown). The game serves those first, and the tutor sees each answer.
-- game_api_version() -> 4.

do $$ begin
  if to_regprocedure('public.game_spend(bigint,integer,text,text)') is null then
    raise exception 'Run the game-spend-convert update (2026-12-15) first, then this one.';
  end if;
end $$;

insert into economy_rules(key, value, note) values
  ('speedup_percent_per_right', 10, 'Percent of a tycoon build''s time each right revision answer cuts'),
  ('speedup_max_percent', 50, 'Most of a tycoon build''s time revision can cut, in percent (never above 50)')
on conflict (key) do nothing;

-- O Level, AS and A Level subjects only (a Cambridge syllabus code), never skills courses like Microsoft Office
create or replace function revision_course(p_code text, p_tier tier) returns boolean language sql immutable as $$
  select coalesce(p_code ~ '^[0-9]{4}$' and p_tier in ('O', 'AS', 'A'), false);
$$;

-- ================================================================ 8b: the tutor's questions for one student
create table if not exists revision_questions (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references profiles(id) on delete cascade,
  course_id uuid not null references courses(id) on delete cascade,
  session_id uuid references class_sessions(id) on delete set null,   -- the class it's about, if any
  prompt text not null check (length(prompt) between 3 and 500),
  options jsonb not null check (jsonb_typeof(options) = 'array' and jsonb_array_length(options) between 2 and 4),
  correct int not null,
  explanation text check (length(explanation) <= 500),
  created_at timestamptz not null default now(),
  answered_at timestamptz,
  choice int,
  is_right boolean,
  check (correct >= 0 and correct < jsonb_array_length(options))
);
create index if not exists revision_questions_open on revision_questions(student_id, created_at) where answered_at is null;
alter table revision_questions enable row level security;
drop policy if exists revision_questions_tutor on revision_questions;
create policy revision_questions_tutor on revision_questions for select using (is_tutor());
revoke all on revision_questions from anon, authenticated;
grant select on revision_questions to authenticated;
grant all on revision_questions to service_role;

-- ================================================================ 8a: builds and the answers that sped them up
create table if not exists game_builds (
  user_id uuid not null references profiles(id) on delete cascade,
  build_id text not null,
  build_seconds int not null check (build_seconds between 1 and 2592000),   -- fixed by the first report
  created_at timestamptz not null default now(),
  primary key (user_id, build_id)
);
create table if not exists game_speedup_answers (
  user_id uuid not null,
  build_id text not null,
  item_id uuid not null,                       -- questions.id ('bank') or revision_questions.id ('revision')
  kind text not null check (kind in ('bank', 'revision')),
  choice int,
  correct boolean not null,
  created_at timestamptz not null default now(),
  primary key (user_id, build_id, item_id),
  foreign key (user_id, build_id) references game_builds(user_id, build_id) on delete cascade
);
do $$ declare t text; begin
  foreach t in array array['game_builds', 'game_speedup_answers'] loop
    execute format('alter table %I enable row level security', t);
    execute format('drop policy if exists %I on %I', t || '_select', t);
    execute format('create policy %I on %I for select using (user_id = auth.uid() or is_tutor())', t || '_select', t);
    execute format('revoke all on %I from anon, authenticated', t);
    execute format('grant select on %I to authenticated', t);
    execute format('grant all on %I to service_role', t);
  end loop;
end $$;

-- questions for a speed-up: the tutor's open questions for this student first, then the question bank of their own
-- O/AS/A Level subjects at their level. "correct" is for the game server only: never show it before they answer
-- ("explanation", if any, is for after).
create or replace function game_speedup_questions(p_roblox bigint, p_count int default 3) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare p profiles%rowtype; n int := least(greatest(coalesce(p_count, 3), 1), 10); res jsonb;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  select coalesce(jsonb_agg(to_jsonb(x)), '[]'::jsonb) into res from (
    select r.id, 'revision' as kind, r.prompt, r.options, r.correct, r.explanation, c.title as course, cs.title as topic
    from revision_questions r join courses c on c.id = r.course_id left join class_sessions cs on cs.id = r.session_id
    where r.student_id = p.id and r.answered_at is null and revision_course(c.code, c.tier)
    order by r.created_at limit n) x;
  if jsonb_array_length(res) < n then
    res := res || coalesce((select jsonb_agg(to_jsonb(x)) from (
      select q.id, 'bank' as kind, q.prompt, q.options, k.correct, q.explanation, c.title as course, ch.title as topic
      from questions q join question_keys k on k.question_id = q.id join courses c on c.id = q.course_id
      join chapters ch on ch.id = q.chapter_id
      where q.source = 'quiz' and q.battle_ok and c.active and is_live(ch.status, ch.release_at)
        and jsonb_array_length(q.options) between 2 and 6 and revision_course(c.code, c.tier) and c.tier = p.tier
        and (p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects))
      order by random() limit n - jsonb_array_length(res)) x), '[]'::jsonb);
  end if;
  return jsonb_build_object('linked', true, 'questions', res);
end $$;

-- answers for one build, checked here (never trusted from the game). Each question counts once per build; questions
-- that aren't this student's revision questions (or a tutor question already answered) are ignored. An empty list just reports the build's cut so far.
-- p_answers = [{"question_id": "...", "choice": 1}, ...]  (choice null = no answer)
create or replace function game_speedup(p_roblox bigint, p_build text, p_build_seconds int, p_answers jsonb) returns jsonb
language plpgsql security definer set search_path = public as $$
declare
  p profiles%rowtype; b game_builds%rowtype; a jsonb; qid uuid; ch int; key_correct int; v_kind text; ok boolean;
  n_right int := 0; n_wrong int := 0; n_ignored int := 0; total_right int; most numeric; max_cut int; cut int;
begin
  select * into p from profiles where game_roblox_id = p_roblox and status = 'approved';
  if not found then return jsonb_build_object('linked', false); end if;
  if p_build is null or p_build !~ '^[A-Za-z0-9_.:-]{1,100}$' then raise exception 'bad build id'; end if;
  if p_build_seconds is null or p_build_seconds not between 1 and 2592000 then raise exception 'build_seconds must be 1 to 2592000'; end if;
  if jsonb_typeof(coalesce(p_answers, '[]')) <> 'array' or jsonb_array_length(coalesce(p_answers, '[]')) > 20 then
    raise exception 'answers must be a list of at most 20';
  end if;
  perform 1 from profiles where id = p.id for update;
  insert into game_builds(user_id, build_id, build_seconds) values (p.id, p_build, p_build_seconds) on conflict do nothing;
  select * into b from game_builds where user_id = p.id and build_id = p_build;
  for a in select * from jsonb_array_elements(coalesce(p_answers, '[]')) loop
    begin
      qid := (a ->> 'question_id')::uuid;
      ch := (a ->> 'choice')::int;
    exception when others then raise exception 'bad answer: %', a;
    end;
    v_kind := null;
    select r.correct into key_correct from revision_questions r join courses c on c.id = r.course_id
    where r.id = qid and r.student_id = p.id and r.answered_at is null and revision_course(c.code, c.tier);
    if found then
      v_kind := 'revision';
    else
      select k.correct into key_correct from questions q join question_keys k on k.question_id = q.id
        join courses c on c.id = q.course_id
      where q.id = qid and revision_course(c.code, c.tier) and c.tier = p.tier
        and (p.subjects is null or cardinality(p.subjects) = 0 or subject_of(c.slug) = any(p.subjects));
      if found then v_kind := 'bank'; end if;
    end if;
    if v_kind is null then n_ignored := n_ignored + 1; continue; end if;
    ok := coalesce(ch = key_correct, false);
    insert into game_speedup_answers(user_id, build_id, item_id, kind, choice, correct)
    values (p.id, p_build, qid, v_kind, ch, ok) on conflict do nothing;
    if not found then n_ignored := n_ignored + 1; continue; end if;   -- already answered for this build
    if ok then n_right := n_right + 1; else n_wrong := n_wrong + 1; end if;
    if v_kind = 'revision' then
      update revision_questions set answered_at = now(), choice = ch, is_right = ok where id = qid and answered_at is null;
    elsif not ok and ch is not null then
      perform deck_add_mistake(p.id, qid);
    end if;
  end loop;
  select count(*) filter (where correct) into total_right from game_speedup_answers where user_id = p.id and build_id = p_build;
  most := least(50, greatest(0, econ('speedup_max_percent')));
  max_cut := floor(b.build_seconds * most / 100);
  cut := least(max_cut, floor(b.build_seconds * greatest(0, econ('speedup_percent_per_right')) * total_right / 100));
  return jsonb_build_object('ok', true, 'linked', true, 'build_id', b.build_id, 'build_seconds', b.build_seconds,
    'right', n_right, 'wrong', n_wrong, 'ignored', n_ignored, 'right_total', total_right,
    'cut_seconds', cut, 'max_cut_seconds', max_cut);
end $$;

create or replace function game_api_version() returns int language sql immutable as $$ select 4 $$;

do $$ declare f text; begin
  foreach f in array array['game_speedup_questions(bigint,integer)', 'game_speedup(bigint,text,integer,jsonb)'] loop
    execute format('revoke all on function %s from public, anon, authenticated', f);
    execute format('grant execute on function %s to service_role', f);
  end loop;
end $$;
