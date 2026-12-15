# Dev log

Every push to the site, newest first. Written automatically by `scripts/dev/ship.sh`.
Lines starting "run in Supabase" are SQL updates to paste in the Supabase SQL Editor.

<!-- entries -->
## 2026-12-15 23:03 · Roblox game, website side (phases 1-9 and game API v6): tokens and Scholar, shop rules, bounty rules, mini-game API, spend/convert/boosts, revision speed-ups, level tracks, all-time and weekly boards, monthly shop vote, Duel Arena results, quiz answers, milestones, notes for the game's book
- 73 files changed, 11048 insertions(+), 129 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-15-tokens-scholar/part-1-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-15-tokens-scholar/part-2-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-15-tokens-scholar/part-3-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-15-shop-rules.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-api/part-1-of-2.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-api/part-2-of-2.sql`
  - run in Supabase: `supabase/updates/2026-12-15-bounty-rules.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-boosts.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-spend-convert.sql`
  - run in Supabase: `supabase/updates/2026-12-15-revision-speedups.sql`
  - run in Supabase: `supabase/updates/2026-12-15-phase9/part-1-of-2.sql`
  - run in Supabase: `supabase/updates/2026-12-15-phase9/part-2-of-2.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-v6/part-1-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-v6/part-2-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-15-game-v6/part-3-of-3.sql`

## 2026-12-15 00:06 · Roblox game step 1: My mistakes page (all battles, by chapter), verified game link codes, game API with daily caps; battle mistakes join the Fix my mistakes deck
- 22 files changed, 1491 insertions(+), 9 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-14-roblox-game-link/part-1-of-2.sql`
  - run in Supabase: `supabase/updates/2026-12-14-roblox-game-link/part-2-of-2.sql`

## 2026-12-14 15:47 · Mobile/tablet scaling: header no longer wider than small phones; clip stray horizontal overflow; 16px form fields on touch screens
- 2 files changed, 12 insertions(+), 5 deletions(-)

## 2026-12-13 23:19 · AS & A Level Biology 9700: 19 chapters, full notes, 152 questions; per-course SQL files
- 38 files changed, 14331 insertions(+), 11 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-1-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-10-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-11-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-2-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-3-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-4-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-5-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-6-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-7-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-8-of-11.sql`
  - run in Supabase: `supabase/updates/2026-12-13-biology-as-a-level/part-9-of-11.sql`

## 2026-12-10 17:27 · Microsoft Office course (Excel then Word): 17 chapters, notes only; update.mjs drops begin/commit when splitting
- 13 files changed, 3554 insertions(+), 8 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-10-microsoft-office-course/part-1-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-10-microsoft-office-course/part-2-of-3.sql`
  - run in Supabase: `supabase/updates/2026-12-10-microsoft-office-course/part-3-of-3.sql`

## 2026-12-03 14:21 · Lessons: shuffle multiple-choice options on screen; fix shuffle that always moved the first item last
- 1 file changed, 8 insertions(+), 3 deletions(-)

## 2026-12-03 14:10 · Motivation Factory v2: job types, manager drain (Fun's rule), new step, theory hint mode, rule checks
- 11 files changed, 396 insertions(+), 38 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-03-motivation-lesson-v2.sql`

## 2026-12-03 13:33 · Business ch2 interactive lesson: Motivation Factory (Taylor, Maslow, Herzberg, rewards, hierarchy, delegation, leadership); dev log
- 13 files changed, 748 insertions(+), 6 deletions(-)
  - run in Supabase: `supabase/updates/2026-12-03-motivation-lesson.sql`


## Earlier pushes (from git history)
- 2026-12-02 · Dev shortcut scripts (test, update, check-query, preview, ship) and CLAUDE.md
- 2026-12-01 · Season 1 launch popup; fix season_tick ranked reset blocked by Supabase safeupdate
- 2026-12-01 · Bounty v2 (claim stamp, survivor bonus, wanted clock), vote-to-skip reveals, lo-fi duel music
- 2026-12-01 · Interactive lessons for O Level CS chapters 4 (Software), 2 (Data transmission) and 5 (Internet)
- 2026-12-01 · Security: signed-out visitors can't call any database function (signed-in and server access unchanged)
- 2026-12-01 · Trace Master: fix getting stuck after finishing a program
- 2026-12-01 · 2v1 battles: the solo player scores double; reveal can't count points twice
- 2026-11-28 · Notifications open to read in full; tutor bonus shows XP + coins and the message
- 2026-11-28 · Menu: Leaderboard back under Play, Chat back above Me
- 2026-11-28 · Past-paper Duel for O Level Business Chapter 1 (19 questions with answering guides)
- 2026-11-28 · Arcade games + Past-paper Duels for O Level CS topics 2, 5 and 6
- 2026-11-28 · O Level Business 7081: notes filled in for the 2027 syllabus, formula list, 16 new questions
- 2026-11-28 · One-time thank-you + what's new popup for returning students
- 2026-11-28 · Battle emotes: no more restarts every second, deliberate pop + wobble float
- 2026-11-28 · Status bar matches the theme instead of bright green; announcements render bold/italic
- 2026-11-27 · Friends page: only list your own friendships, readable rows on phones
- 2026-11-27 · Confetti only for a real win: perfect traces in Trace Master
- 2026-11-27 · Arcade fixes: empty ACC in CPU Commander, clearer recursion and honest results in Trace Master
- 2026-11-27 · The Heist: rob Mr. Shades' vault (or get caught and apologise)
- 2026-11-27 · Bounty: win streaks, Most Wanted board and bounty rewards
- 2026-11-27 · Order Race 1v1: arcade battle where you put the steps in the right order
- 2026-11-27 · Past-paper Duel: 1v1 exam-style chapter battles with answering guides
- 2026-11-27 · Mr. Shades persona, bunk upgrade, loiterer tax, fairer questions
- 2026-11-27 · Black Market: haggling with the seller, coat opens properly, Bunk Card 750 coins
- 2026-11-27 · Readable homework due date/countdown/XP badges; fix stale lesson caption
- 2026-11-27 · Live lessons engine, CPU + control-lab visualizations, new hub menu
- 2026-11-26 · Trace Master arcade game + invite-only Special Training
- 2026-11-26 · Arcade tips + phone fixes from a 360/412px sweep
- 2026-11-26 · Black market entrance: easier to trigger, with a hint
- 2026-11-26 · IP Blaster: slow Training mode so students can read the addresses
- 2026-11-26 · Arcade: three learning mini-games for O Level CS Hardware
- 2026-11-26 · Add docs/SECURITY.md: how FunnyBloxy is secured + review findings
- 2026-11-26 · Battle fairness: hide upcoming rounds from participants
- 2026-11-26 · Security hardening: cap display_name and blocky-JSON size at the database
- 2026-11-25 · Power-ups and the secret Black Market
- 2026-11-25 · Prestige XP boost and a gentler level curve
- 2026-11-25 · Prestige: reset to Level 1 at Level 20 for an emblem and rewards
- 2026-11-25 · Fix empty shop and 0 XP leaderboard before the seasons SQL is run
- 2026-11-25 · Seasons: monthly leaderboard with a countdown and rewards for the top 10
- 2026-11-25 · Battles: Ranked and Pressure modes
- 2026-11-25 · Battles: limit a battle to one chapter
- 2026-11-25 · Live polls: tutor launches a question, results update live for everyone
- 2026-11-25 · Site tour: 9-step walkthrough the tutor can launch for everyone
- 2026-11-25 · Battles: separate AS and A Level, plus an AS + A Level option
- 2026-11-25 · Battles: phone layout fix, music, effects and emotes
- 2026-11-24 · Tutor HQ: filter weakest chapters by subject and see who did each quiz
- 2026-11-24 · Sidebar scrolls so the tutor section is always reachable; owner items first in the shop
- 2026-11-24 · Tutor HQ: weakest chapters split by class and subject
- 2026-11-24 · Only send students to the subject picker once the database update is in
- 2026-11-24 · Students pick their subjects after approval
- 2026-11-24 · Split the notes and AS/A Level updates into smaller SQL parts
- 2026-11-24 · AS & A Level courses: Economics 9708, Business 9609, Computer Science 9618
- 2026-11-24 · Lesson notes for every O Level part (117)
- 2026-11-24 · Friends, parties, chat, tutor exams, class on approval, pixel shop items
- 2026-11-23 · Owner-exclusive cosmetics
- 2026-11-23 · Phone navigation like the Roblox app
- 2026-11-23 · Coin shop and O / AS & A Level tabs
- 2026-11-23 · Exam prep: 290 new questions, timed Paper 1 practice, mistakes deck
- 2026-11-23 · Formal parent progress report and per-subject topic ratings
- 2026-11-23 · Waiting page lets students in automatically once approved
- 2026-11-23 · Add night mode to the Retro theme
- 2026-11-23 · Faster page loads: verify login token locally and show a loading skeleton
- 2026-11-23 · Grant table access explicitly so setup works with any Supabase project defaults
- 2026-11-23 · FunnyBloxy's Academic Comeback! release 1
