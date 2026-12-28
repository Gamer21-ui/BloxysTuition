# Learning file: how the Curtin study section is built

This is the guide to the `/curtin` part of the site: what each piece does and **why** it's built that way, so you can
change it yourself, reuse the ideas on the tuition side, and use it as a worked example for Database Systems (ISYS2014),
Unix Systems Programming (COMP2002) and HCI (ICTE3002).

Try to answer the "Your turn" questions at the end of each section before you look at the code.

---

## 1. The big picture

```
Browser (your phone or tablet)
   |  clicks "Main block +40"
   v
Next.js server action  (src/app/(app)/curtin/actions.ts)
   |  1. requireTutor(): only your account gets past
   |  2. zod: is the input the right shape?
   v
Supabase: curtin_complete_session('w1d3', 'main')   (supabase/migrations/0051_curtin.sql)
   |  3. curtin_guard(): only the tutor, checked again in the database
   |  4. is that session's day today or earlier?
   |  5. insert into curtin_session_done ... on conflict do nothing   (once only)
   |  6. curtin_award(): the one function that writes XP
   v
curtin_xp_events  (+40)  and  curtin_days (today)  ->  curtin_stats() works out level and streak
```

Three layers check every action. If one has a bug, the next still stops a cheat. That's **defence in depth**, the same
idea as docs/SECURITY.md for the tuition site.

The rule behind everything: **the browser never says how much XP it gets**. It only says *what it did* ("I finished
session w1d3"), and the database decides what that's worth.

### Files

| Where | What |
|---|---|
| `src/app/(app)/curtin/layout.tsx` | `requireTutor()` for every Curtin page, plus the tabs |
| `src/app/(app)/curtin/page.tsx` | Home: level, streak, today's session, unit bars, next milestones |
| `src/app/(app)/curtin/plan/` | the 8-week break plan with tick buttons and the start date |
| `src/app/(app)/curtin/map/` | the course map: all 24 units, move them, status, marks, requisite warnings |
| `src/app/(app)/curtin/units/[code]/` | a unit: notes, problems with hints, projects |
| `src/app/(app)/curtin/projects/` | personal projects and their milestones |
| `src/app/(app)/curtin/actions.ts` | every write goes through here (server actions) |
| `src/lib/curtin/` | the content: `notes/*.md`, `problems.ts`, `hints.ts` (server only), `plan.ts`, `projects.ts`, `units.ts` |
| `supabase/migrations/0051_curtin.sql` | tables, security, functions and the seed |
| `supabase/tests/curtin.sql` | database tests: every cheat below is tried and must fail |
| `scripts/dev/curtin-check.ts` | keeps the text and the database in step, compiles every C example |

### Your turn
1. Why check "only the tutor" in both `requireTutor()` and `curtin_guard()`? What would go wrong with only the first?
2. Where would you add a new kind of XP (say, for reading a note)? Which three files change?

---

## 2. The database design (ISYS2014 practice)

There are two kinds of table.

**Catalogue tables** are the same for everyone and filled by the migration (the "seed"):

| Table | One row is | Key |
|---|---|---|
| `curtin_units` | a unit (code, title, default year and semester) | `code` |
| `curtin_requisites` | "unit X needs unit Y" | (`unit_code`, `needs_code`) |
| `curtin_plan_sessions` | a day of the break plan | `key` like `w3d2` |
| `curtin_problems` | a practice problem (kind, XP, number of hints) | `key` |
| `curtin_problem_keys` | the accepted answers for a problem | `problem_key` |
| `curtin_milestones` | a project milestone | `key` |

**Per-user tables** all start with `user_id`, a foreign key to `profiles`:

| Table | One row is | Key |
|---|---|---|
| `curtin_settings` | your plan start date | `user_id` |
| `curtin_unit_state` | where a unit sits in **your** plan, its status and your mark | (`user_id`, `code`) |
| `curtin_session_done` | a session part you ticked | (`user_id`, `session_key`, `part`) |
| `curtin_problem_progress` | hints opened, wrong tries, solved | (`user_id`, `problem_key`) |
| `curtin_milestone_done` | a milestone, with your proof link and note | (`user_id`, `milestone_key`) |
| `curtin_xp_events` | one XP payment | `id`, and unique (`user_id`, `kind`, `ref`) |
| `curtin_days` | a day you studied | (`user_id`, `day`) |

### Design decisions worth noticing

- **Requisites as rows, not a text column.** "CNCO3000 needs CMPE2000 **or** COMP2000" is two rows with the same
  `grp` (group) number. A unit needs **every** group, and **any one** unit inside a group. A text column like
  `"CMPE2000 or COMP2000"` would be impossible to check with SQL. This is first normal form: one fact per cell.
- **Composite primary keys** like (`user_id`, `session_key`, `part`) make "tick the same thing twice" impossible
  *by the shape of the table*, not by a check in code.
- **The XP total isn't stored anywhere.** It's `sum(amount)` over `curtin_xp_events`. Storing a running total would be
  a second copy of the same fact that could drift out of step (an update anomaly). The events are also a history you
  can query: XP per unit, XP per day.
- **The streak isn't stored either.** It's worked out from `curtin_days` in `curtin_stats()`, so changing the rule
  (Sundays are rest days) needed no data change.
- **CHECK constraints** (`mark between 0 and 100`, `status in (...)`) keep bad data out however it arrives.
- **Defaults live in the catalogue** (`start_status`, `start_mark`); `curtin_init()` copies them into your own rows on
  your first visit. Your rows can then change without touching the catalogue.

### Your turn
1. Draw the ER diagram of these 13 tables (this is project milestone db-1 practice).
2. Why is `curtin_xp_events` unique on (`user_id`, `kind`, `ref`) and not just (`user_id`, `ref`)?
3. Write the SQL for "XP earned per week of the break plan". (Hint: `date_trunc('week', created_at)`.)

---

## 3. Security: RLS, grants and SECURITY DEFINER

Supabase lets the browser talk to the database directly with the public "anon" key. That's safe only because of
**Row Level Security** (RLS) and **grants**.

**Grants** say which *operations* a role may do on a table at all:

```sql
grant select on curtin_unit_state to authenticated;                                   -- read
grant update (year, sem, status, mark, custom_title, updated_at) on curtin_unit_state to authenticated;  -- only these columns
```

So you can move a unit to another semester from the browser, but you can't change `user_id` or `code`, and there is no
insert, update or delete grant at all on `curtin_xp_events`.

**RLS policies** say which *rows*:

```sql
create policy curtin_unit_state_own on curtin_unit_state for select
  using (user_id = auth.uid() and is_tutor());
```

`auth.uid()` is the signed-in user's id, taken from their login token (which the browser can't forge). A student who
calls the API sees zero rows.

**`curtin_problem_keys`** has RLS switched on and **no policy at all**, plus `revoke all`. Nobody can read the answers
through the API, not even you. Only the database functions can.

**SECURITY DEFINER functions** run with the rights of their owner, not the caller. That's how `curtin_check_answer` can
read the answer keys and `curtin_award` can write XP, even though you can't do either directly. Each one starts with
`curtin_guard()` and does its own checks. `curtin_award` has its `execute` revoked from everyone, so it can only be
called from inside the other functions.

`set search_path = public` on each function stops a trick where someone creates a fake table or function with the same
name in another schema.

### Your turn
1. A student opens devtools and runs `supabase.from('curtin_xp_events').insert({...})`. Which line stops them?
2. You run `select * from curtin_problem_keys` from the browser as the tutor. What happens, and why is that what we want?

---

## 4. Anti-cheat: every easy cheat, and what blocks it

Your standing rule: check whether a feature can be cheated before calling it done. These are all tested in
`supabase/tests/curtin.sql`.

| Cheat | What blocks it |
|---|---|
| Send "give me 500 XP" | no XP amount is ever sent; no write grant on `curtin_xp_events`; `curtin_award` can't be called from the API |
| Tick the same session again | primary key on `curtin_session_done`, and unique (`user_id`, `kind`, `ref`) on XP |
| Tick next week's sessions now | `curtin_complete_session` refuses a session whose date is after today (Mauritius time) |
| Move the start date back to unlock days | the start date locks once you've ticked anything |
| Tick weeks late for full XP | more than 2 days late pays half |
| Read the answer from the page's code | answers are only in `curtin_problem_keys`; the page never has them |
| Read hints without them counting | hint text is server only (`hints.ts` imports `server-only`); the server action asks the database to record the hint **before** returning its text |
| Guess numbers until one works | each wrong try costs 10%; at most 6 tries per problem per day |
| Mark every build problem done in a minute | each needs a note of 40+ characters; at most 4 a day |
| Skip to the last milestone | milestones go in order; each needs an https link and a note; at most 2 a day |
| Double-click to pay twice | the row is locked (`for update`) or protected by a unique key, so the second call pays 0 |
| A student finds `/curtin` | `requireTutor()` sends them away, and RLS shows them nothing anyway |

What it **can't** stop: you writing a note for a build you didn't really do. On a private study tool that's fine: the
only person you'd cheat is you. The friction (a note, a link, a daily cap) is there to make honesty the easy path.

### Your turn
1. Find a cheat this table misses. (There's at least one small one around the 2-day grace period. What is it?)
2. How would you stop a student replaying a request that the server already accepted, if XP *were* sent?

---

## 5. The content pipeline

- **Notes** are Markdown files: `src/lib/curtin/notes/<UNIT>/<topic>.md`. Code blocks use `~~~c` fences.
  After editing one, run `npm run curtin:notes`; it writes `notes.generated.ts`, which the pages import.
  (Vercel only ships files the code imports, so reading the `.md` files at runtime could break in production.)
- **Which topics a unit has**, and their order, is in `units.ts`. Units without notes yet show "What to expect".
- **Problems** are in `problems.ts` (text) and the seed in `0051_curtin.sql` (key, kind, XP, answers).
  **Hints** are in `hints.ts`.
- `bash scripts/dev/test.sh` runs `curtin-check.ts`, which fails if the text and the seed disagree (a problem in one but
  not the other, different XP, a missing hint), and compiles every C example that has a `main()` with
  `gcc -Wall -ansi -pedantic -Werror`. That's the guard against the C99 habits you've seen in AI-written notes.

### Adding a problem (step by step)
1. Add it to `PROBLEMS` in `problems.ts` with a new key, its unit, topic, kind, XP and prompt.
2. Write exactly `hints` hints for it in `hints.ts`.
3. Add a row to the `curtin_problems` insert in `0051_curtin.sql`, and for an answer problem a row in
   `curtin_problem_keys` (normalised answers: lower case, no spaces, commas or hyphens; or a number with a tolerance).
4. Run `bash scripts/dev/test.sh`.
5. Run `node scripts/dev/update.mjs supabase/migrations/0051_curtin.sql curtin` and paste the new update into
   Supabase. It's safe to run again: catalogue rows are upserted and your progress is never touched.

---

## 6. The pages (Next.js App Router)

- **Server components** (`page.tsx`) read the database as you, with RLS, and render HTML. They can import
  server-only things like `hints.ts`.
- **Client components** (`"use client"`: `session-tick.tsx`, `problem-card.tsx`, `unit-editor.tsx`,
  `milestone-form.tsx`) handle clicks and typing, then call **server actions** from `actions.ts`.
- After a write, `revalidatePath("/curtin", "layout")` makes the next page load show fresh numbers.
- Mobile first: cards stack in one column on a phone and become two columns from `sm:` (640 px). Tap targets are the
  site's `.btn` (big enough for a thumb). Tabs scroll sideways instead of wrapping.

### Your turn
1. Why is `ProblemCard` a client component but the unit page a server component?
2. What would break if `hints.ts` were imported by `problem-card.tsx`?

---

## 7. HCI notes on this design (ICTE3002 practice)

- **Visibility of system status:** XP bar, streak, "+40 XP" right next to the button you pressed, a unit bar per unit.
- **Error prevention:** future sessions show a lock and are disabled; the hand-in button stays disabled until the note
  is long enough, with a live character count.
- **Recognition over recall:** today's session is on the home page; you never have to remember where you were.
- **Feedback for real wins only:** confetti for a finished project milestone, not for every tick (it would stop
  meaning anything).

For milestone hci-3 you could run a SUS questionnaire on *this* section with yourself and one friend.

---

## 8. What's in it now (and how sure it is)

| Semester | Units with notes | Notes | Problems | Projects |
|---|---|---|---|---|
| Year 2 Sem 1 | OS, USP, Data Comms, HCI | 34 | 34 | shell (Intermediate), netlab (Starter), hcitest (Starter) |
| Year 2 Sem 2 | Computer Systems, Database Systems, Computing Topics, Network Systems Design | 19 | 24 | cpu (Stretch), studydb (Starter to intermediate), perflab (Intermediate), campus (Intermediate) |
| Year 3 Sem 1 | Cloud, Distributed Networks, Capstone 1, Machine Learning | 15 | 15 | cloud (Intermediate), kvstore (Stretch), sprint (Starter), mlproj (Intermediate) |
| Year 3 Sem 2 | Capstone 2, Engineering Management, Internship, Elective (Server Hardening) | 9 | 11 | ship (Intermediate), release (Starter), intern (Starter), harden (Intermediate) |

Year 1 units have a one-line summary only (you've passed them).

**How sure is it?** Year 2 Semester 1 is written to match what those units always cover. Everything later is built
from Curtin's 2020 handbook (the newest public one) and standard material for each subject, and every one of those unit
pages says so in a yellow [!] line. When you get a unit's outline, compare it with the topics and change the notes:
edit the `.md` files, add or remove topics in `units.ts`, run `npm run curtin:notes` and `bash scripts/dev/test.sh`.

**Project levels.** Starter means you can finish it with what you already know. Intermediate needs that semester's
notes. Stretch is bigger than the unit asks for: great for your portfolio, fine to leave half done.

### Your turn
1. Pick one Year 3 unit and write one new problem for it, all five steps from section 5.
2. A project milestone has no real deadline. Would a due date (a new column) make you more likely to finish? Where would
   it go in the schema, and what would the anti-cheat rule be?

---

## 9. Practice tracks: mock assignments, exam prep, Red Hat labs (migration 0052)

What's in it: **23 mock assignments** (10 for Y2S1, 13 across Y2S2 and Y3), **87 exam-style questions** (38 for Y2S1,
49 for the later units) and **12 RHCSA-style labs**. The content lives in `src/lib/curtin/practice/` (one file per
batch) and `npm run curtin:practice` writes it into the seed part of 0052, so the TypeScript and the database can't
drift apart (curtin-check fails if they do). Later-unit assignments are built from the 2020 handbook and standard
material, so check each one against the real unit outline once you have it.

Three tracks share **one catalogue table and one progress table**:

| Table | One row is |
|---|---|
| `curtin_practice` | an assignment, exam question or lab: its track, kind, unit, XP, minimum hours and rubric weights |
| `curtin_practice_keys` | accepted answers for "check" exam questions (no grants at all, like `curtin_problem_keys`) |
| `curtin_practice_progress` | your start time, submissions, best rubric score, exam attempt, reveal time, self-mark |

**Why one table for three tracks?** They share most columns and all the rules about who can see what. The `track` and
`kind` columns plus CHECK constraints keep each row consistent. The trade-off (worth discussing in ISYS2014): some
columns are null for some tracks (`weights` only matters for assignments). Three separate tables would avoid the nulls
but repeat the security and the functions three times.

**The seed is generated.** The text lives in `src/lib/curtin/practice/*.ts`; `npm run curtin:practice` writes the
insert statements between `SEED-START` and `SEED-END` in 0052, and `test.sh` fails if you forget. That fixes the
"two copies drift apart" problem from section 5 for good.

### Anti-cheat for things that can't be auto-marked

| Track | What the database enforces | What it can't know |
|---|---|---|
| Assignments | Start time stamped by the server; no submit before `min_hours`; a link and a 150-character reflection; a 0-4 mark per criterion; XP = xp x rubric %, computed **in the database from its own weights**; resubmit after 24 h pays only the improvement; 1 submission a day | whether your marks are honest |
| Exam (check) | answers checked against hidden keys; 6 tries a day; -25% per wrong try; opening the model answer first gives up the XP; 150 exam XP a day | nothing important |
| Exam (written) | you must save an attempt before the model answer is sent; the attempt then **locks**; one self-mark, final | whether your self-mark is honest |
| Labs | self-check output and a note (60+ characters); once each; 3 a day | whether the output came from your VM |

The model answers are in `keys.ts`, which imports `server-only`, so they never ship in the page's JavaScript. The
server action asks the database to record the reveal and only then returns the text. Same pattern as hints.

### Your turn
1. Why does `curtin_assignment_submit` work out the percentage itself instead of taking it from the browser?
2. The written attempt locks after the reveal. Which column and which check make that true?
3. Design a fairer way to mark written answers. (Idea: a classmate marks yours, and you theirs.) What tables would it need?

---

## 10. Break plan week 1, made fully ready (migration 0053)

Week 1 (Mon 28 Dec 2026 to Sat 2 Jan 2027, Sunday rest) already had its 6 sessions and 4 problems from 0051. This
batch adds:

- **19 problems**: 11 C problems (7 answer, 4 build) and 8 maths problems, so every day has its own. Text in
  `src/lib/curtin/problems-week1.ts`, hints in `hints-week1.ts` (server only), keys and XP in `0053_curtin_week1.sql`.
- **3 notes**: `c-week1` (the day-by-day guide with a timetable for each 2 hours), `c-strings` and, under COMP3010,
  `maths-logs`. They show on the unit pages like the others.
- Week 1's sessions in `plan.ts` now link every day's problems, maths included.

Nothing new was invented for XP: the new problems go through the same `curtin_check_answer` and `curtin_submit_build`,
so they get the same limits (6 tries a day, hints and wrong tries cost XP, paid once). Session XP is unchanged, so
0053 only inserts rows. That's why it's small and has no new functions.

### How the content is split

`problems.ts` keeps its original list as `BASE` and exports `PROBLEMS = [...BASE, ...PROBLEMS_W1]`. Hints work the
same way. Adding a week is then: a problems file, a hints file, one migration with the keys, and the plan's `problems`
lists. `curtin-check` fails if any of those disagree with the database (a key with no row, an XP that differs, a
session linking a problem that doesn't exist).

### Answer keys are stored normalised

`curtin_norm` lower-cases and strips spaces, commas, quotes, brackets and hyphens before comparing, so the key for
"line 7" is stored as `line7`, and "x = 8" as `x=8`. Number answers use `num` and `tol` instead, which also accept a
unit after the number ("64 bytes"). Notice there are no negative answers: the hyphen is stripped, so -3 would match 3.
That's a real limit of this design.

### The install check

The check for this update can't just say `exists(select ... from curtin_problem_keys ...)`: if the table doesn't
exist, Postgres refuses the whole query before running it. So it runs the inner query as a string with
`query_to_xml`, inside a `case` that tests `to_regclass` first.

### Your turn
1. Why does 0053 not need to touch `curtin_plan_sessions` at all?
2. Change the design so negative answers work. Which one function would you change, and what could break?
3. Write week 2's problems file yourself (structs and files). What's the smallest set of files you'd touch?

---

## 11. Following the official study plan (migration 0054)

In December 2026 the registrar gave you your official plan, so the course map now follows it instead of the 2020
handbook guess: Cloud Computing moved to S1 2027, Server Hardening (ISEC2002), Engineering Management and Computer
Systems to S2 2027, HCI to S1 2028, Network Systems Design to S2 2028. COMP2005 isn't on your plan, so it has a new
status, **not_on_plan**: it's kept with its notes and shown under "Not on your plan", not deleted. The plan says
"Select one elective" twice, so there's a second, unconfirmed elective slot (ELEC2). Week 8's last two days are now
Cloud Computing prep instead of an HCI preview.

### Changing data that's already in use

Two kinds of change needed two different tools:

- **The catalogue** (default year and semester, new units) lives in 0051's seed, which is safe to run again because it
  upserts. So it was edited in place.
- **Your own course map** (`curtin_unit_state`) was copied from the catalogue the first time you visited, so editing
  the catalogue doesn't move it. 0054 updates only rows still marked `planned`, so anything you changed yourself stays
  as you set it. It also has to replace a CHECK constraint, because `create table if not exists` never changes a table
  that already exists.

The Server Hardening notes used to sit under the elective code ELEC1. Moving them to ISEC2002 meant moving every row
that points at that unit (problems, milestones, practice items, XP events) in the same migration, so no XP is lost.

### Your turn
1. Why does 0054 only touch rows with status `planned`? What would go wrong if it updated every row?
2. Why can't `alter table ... add constraint` run before the old constraint is dropped?
3. If you find out you need only one elective, what would you change: the catalogue, your course map, or both?
