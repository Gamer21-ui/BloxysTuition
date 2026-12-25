# Database schema

Source of truth: `supabase/migrations/`. 0001 = tables, 0002 = game logic functions, 0003 = security (RLS, grants, storage, realtime), 0004 = average topic rating, 0005 = exam mode + mistakes deck, 0006 = coin shop, 0007 = owner-only cosmetics (`shop_items.tutor_only`), 0008 = friends, parties, chat, battle levels, tutor-run exams, face/back avatar slots.

## People

| Table | Purpose | Students can read | Students can write |
|---|---|---|---|
| `profiles` | One row per Discord account: role, status, tier (O/AS/A), avatar, theme (and `theme_mode` light/dark, 0045, so the Roblox game can use the same colours), XP, coins, streak, parent info, equipped cosmetics | own row | display name, theme, theme mode, avatar mode, contact (avatar look is saved by the server after checks) |
| `tutor_notes` | Private notes about a student | ❌ never | ❌ |
| `student_topics` | Per-chapter rating: weak / average / strong | own | ❌ |
| `reports` | Parent progress reports (stats snapshot + comment) | own, if shared | ❌ |

## Content

| Table | Purpose |
|---|---|
| `courses` | Subject (code, tier, exam label, colour, icon) |
| `chapters` | Syllabus chapter, with `status` (draft/locked/scheduled/published) and `release_at` |
| `parts` | Lesson notes inside a chapter (Markdown body, optional video) |
| `resources` | Files/links, `section` = `library` (ready-made) or `class` (your lecture notes) |
| `quizzes` | Exams also have `closes_at` and `max_attempts`; attempts record `focus_lost` (times the student left the exam screen). Kinds: `quiz` (per chapter), `speedrun`, `exam` (timed, draws `question_count` from released chapters) or `review` (mistakes deck), the last three per course |
| `questions` | Prompt + options (no answer!) |
| `question_keys` | The correct option index. Tutor-only. |
| `quiz_attempts` | One per play: questions served, answers, score, time, XP, flagged. The game's questions (`game_questions`, API `questions`) put chapters with a finished quiz first, and take a scope of subjects and chapters (0049) |
| `review_items` | Mistakes deck: a question a student got wrong (quiz, exam, battle or Roblox game), its box (0/1/2) and when it's next due |

## Game

| Table | Purpose |
|---|---|
| `xp_events` | Ledger of every XP/coin change with reason and multiplier |
| `achievements` / `user_achievements` | Badge definitions (criteria JSON) and who earned them |
| `challenges` / `challenge_progress` | Daily/weekly/once quests and per-period progress |
| `battles`, `battle_players`, `battle_rounds`, `battle_answers` | Live quiz battles |
| `bounty_events` | Bounty history per battle: `streak`, `claim`, `hot`, `survivor`, `ended` (for the owner, `coins` = what the bounty cost them, 0040) and `paused` (a winner who had hit the claim limit, 0040) |
| `bounty_claim_limits` | Anti-farming for bounties (0040): per claimer and bounty owner, claims since the last pause and `paused_until`. The claim that reaches `bounty_claims_per_owner` (3) starts a `bounty_claim_pause_days` (14) pause for that claimer only. Written only by `bounty_settle`; students read their own rows. One bounty per battle: team winners split its coins equally (rounded down), a paused winner's share isn't paid. The owner's loss (`bounty_owner_loss_percent`, 50% of the coins actually paid, never below 0) is an `xp_events` row with reason `bounty_lost` |
| `game_boosts` | What the Roblox game last reported (0041): tycoon `stages` built (0-7) and best `pet`. `game_boost()` turns it into an XP boost (stage curve + pet, at most `game_boost_xp_max` 2.75x, 0042) and a coin boost (a quarter of the XP bonus, at most 1.5x); `award_xp` applies it to study rewards before the caps. Written only by `game_set_boost` (API `boost`); students read their own row |
| `site_settings.double_xp`, `.live_quiz_at` | Tutor events (0048), set on Tutor HQ. `double_xp`: the Double XP switch (exam weeks, holidays; students see a banner on every page while it's on), `xp_event_mult()` = 2 in `award_xp` for study rewards (the boosted ones) and game XP, after the game boost (so it stacks with the 2.75x cap); game XP is trimmed to the daily game XP cap; coins, tokens and fixed rewards never doubled; the weekly board counts XP before it. `live_quiz_at`: when the tutor pressed Start live quiz; `live_quiz_running()` returns it for economy rule `live_quiz_minutes` (10), else null. The game reads both with the API action `events` (`game_events()`) |
| `game_spends` | Coins the Roblox game spent (0042, API `spend`): tycoon upgrades and pets, one row per `(user_id, request_id)` so a retry charges once. Written only by `game_spend`; students read their own rows |
| `revision_questions` | Phase 8b (0043): the tutor's own questions for one student about what they just learnt (`session_id` = the class, optional), O/AS/A Level courses only. The game asks them first in a speed-up; `answered_at`, `choice`, `is_right` show how it went. Written from the tutor's student page; only the tutor can read them |
| `game_builds` / `game_speedup_answers` | Phase 8a (0043): each tycoon build the game speeds up (`build_seconds` fixed by the first report) and every answer for it, once per question per build. Each right answer cuts `speedup_percent_per_right` (10%) of the build, at most half. Written only by `game_speedup`; students read their own rows |
| `profile_milestones` | Phase 9 (0044): permanent milestones, `as_year` (AS, 365 days enrolled: "AS Graduate" title + rare frame) and `tycoon_complete` ("Academy Architect" title + ultra-rare frame and name style). The rewards are reward-only `shop_items` (`data.milestone`) given into `user_items`. Nothing deletes either, so they survive promotions, prestige and comeback resets. Written only by `grant_milestone`. Since 0045 each also pays once (250 XP + 50 coins, 150 XP + 25 coins: economy rules): `xp`, `coins` and `reward_paid` record it |
| `shop_vote_items` / `shop_votes` / `shop_vote_results` | Phase 9 (0044): the monthly vote. The tutor puts items that aren't in the shop yet up for the month (`month` = 1st, Mauritius time). Each student has one changeable vote (`shop_vote`). After the month, `shop_vote_tick` (daily cron and the shop page) puts the most-voted item in the shop and records the result |
| `game_answers`, `game_matches` | Roblox game: every answer (checked on the website) and one reward row per student per match. API `quiz_answers` (0045) counts each question once per student per match, so a match can report its answers in several calls |
| `game_duels` / `game_duel_players` | Roblox Duel Arena results (0045, API `duel_result`): one row per match and per player (linked student or not, right answers, health left, win/loss/draw). `counted` duels (5 a day, 3 a day against the same player) pay XP and add to the Battle wins board. Students read their own rows |
| `study_notes` | Notes for the Roblox game's Book of Knowledge (0045): a student's own (at most 50, from the Me page), the tutor's for one student, or the tutor's for everyone taking a course (`student_id` null). At most 140 characters, no links or @names. Written only by `note_add` / `note_delete`. The game reads them with `game_notes` (API `notes`), each with its course's subject key since 0050 |
| `update_tours` | 0046: how far each student got through an update tour (`tour` = e.g. `game-heroes-2026-12`, `step`, `done_at` once finished or skipped, `skipped`). Read your own (the tutor reads all); written only by `tour_save`, and a finished row never changes. The Roblox game link the tour opens is `site_settings.roblox_game_url` (set on Tutor HQ) |
| `game_link_codes` | 10-minute codes that link a Roblox account (`profiles.game_roblox_id`); server-only |
| `minigame_matches`, `minigame_players` | Roblox mini-games (0039): one row per match (mode, status, entry, pot) and per player (team, entry paid or why not, won, payout, refund). Written only by the game server through /api/game; students can read their own |
| `token_ledger` | Study tokens (0037): one row per change, balance = sum of `amount`. `request_id` is unique per student so nothing pays twice; append-only (fix mistakes with a correcting row). Paid by triggers on quiz_attempts, submissions, attendance and battles, plus the streak day in `award_xp`; Roblox mini-game entries, prizes and refunds (0039); the update tour's one-off starter tokens (0046, source `starter`, request id `starter`, economy rule `starter_tokens`) |
| `economy_rules` | Every token/coin number (rates, caps, Scholar threshold) as key + value; change a value to retune without code |
| `study_days` | One row per day a student really studied (Streak Freeze days never get one); Scholar status counts these |
| `comebacks` | When a student used a comeback (restarts their Scholar window, gives the title The Comeback Kid) |
| `friendships` | Friend requests (pending/accepted) between two students |
| `parties` / `party_members` / `party_invites` | Up to 4 friends; when the leader creates or joins a battle, members are added to it |
| `chat_messages` | Chat, including battle requests (`kind = 'battle'` with code, mode, level) |
| `shop_items` / `user_items` | Shop catalogue (unique per kind + code) and what each student owns. Equipped cosmetics live on `profiles` (`title`, `name_style`, `frame`, `blocky.hat`, `blocky.pattern`); `profiles.streak_freezes` counts freezes held. Avatar items sit in `profiles.blocky` (`hat`, `pattern`, `face_acc`, `back`, and `suit` since 0046). The Doomsday Heroes pack (0046) is 20 items with `data.pack = 'doomsday'` and `data.hero`; their art is `src/components/hero-items.tsx`. Limited-time items (0047: the Warden's three, `data.limited = true`) stop selling at one date, `site_settings.limited_ends_at` (default 00:00 on 31 Dec 2026, Mauritius time; null = no end); owners keep them |
| (shop rules, 0038) | Cosmetics only. `shop_items_price_tier` keeps sellable cosmetics in their rarity tier: common 120-250, rare 250-450, epic 450-800, legendary 1,000-1,300 with level lock 10+ (owner exclusives, `reward_only` items and the two power-ups are outside the tiers). Streak Freeze 69, Homework Extension 250 |
| `assignment_overrides.extended_at` | When the student used a Homework Extension on that homework (0038): usable once every 30 days (Mauritius days from the last use), and that homework keeps its normal XP but gets no on-time quest progress or on-time tokens |

## Class

| Table | Purpose |
|---|---|
| `class_sessions` / `attendance` | Classes and present/late/absent/excused marks |
| `assignments` / `submissions` | Homework, hand-ins, marks, feedback, released solutions. The Roblox game's study desk lists what a student still has to hand in with `game_homework` (0050, API `homework`): their level and subjects, not handed in or skipped, their own due date with any extension, at most 20 |
| `announcements` / `notifications` | Broadcasts and per-user bell notifications |

## Key functions (callable from the app)

| Function | Who | Does |
|---|---|---|
| `start_quiz(quiz)` / `submit_quiz(attempt, answers)` | student | Serve shuffled questions; mark, award XP, update quests and badges |
| `create_battle`, `join_battle`, `leave_battle`, `start_battle`, `battle_question`, `answer_battle`, `tick_battle` | student | Battle lifecycle |
| `get_leaderboard(kind)`, `profile_cards(ids)` | student | Public-safe views of other players |
| `send_friend_request`, `respond_friend_request`, `remove_friend`, `student_directory` | student | Friends |
| `party_invite`, `party_accept`, `party_decline`, `party_leave`, `party_kick` | student | Parties |
| `post_chat(body, battle_code?)`, `delete_chat(id)` | student / tutor | Chat (rate-limited; tutor can delete anything) |
| `buy_item(item)`, `equip_item(kind, code)` | student | Spend coins (checks level and balance, and that a limited-time item's sale hasn't ended) and equip/take off cosmetics |
| `tutor_award`, `mark_attendance`, `grade_submission` | tutor | Award XP through the same ledger |
| `my_tokens()`, `convert_tokens(tokens, request_id)` | student | Token balance, today's caps, weekly coin room; convert tokens to coins (steps of 2, 2.5 coins each, inside the weekly coin cap) |
| `tour_save(tour, step, done?, skipped?)`, `claim_starter_tokens()` | student | Save update-tour progress; the tour's 14 starter tokens, once ever, students only, after the Roblox game is linked (0046) |
| `my_scholar()`, `use_comeback()` | student | Scholar status over the last 30 days; use a comeback (once per 30 days) |
| `my_notes()`, `note_add(body, topic?, student?, course?)`, `note_delete(id)` | student / tutor | The game book's notes: a student adds to and deletes from their own; the tutor writes for a student or a course and deletes any |
| `tutor_grant_tokens`, `tutor_remove_tokens`, `token_overview()` | tutor | Give or take tokens with a reason the student sees; every student's tokens and Scholar status (also works in the SQL editor) |
| `tutor_set_game_url(url)` | tutor | The Roblox game link for the update tour (https on roblox.com or ro.blox.com; empty clears it) (0046) |
| `tutor_set_double_xp(on)`, `tutor_live_quiz(start)` | tutor | Double XP on/off; start a live quiz in the game's hub (a second press while one runs keeps it) or stop it (`start` false) (0048) |

Internal (not callable from the browser): `award_xp` (also applies the weekly coin cap and pays the streak token), `bump_challenge`, `check_achievements`, `notify`, `battle_reveal`, `battle_finish`, `token_earn`, `token_balance`, `scholar_status`, `econ`.

## Storage buckets (all private)

* `resources`: notes, worksheets, homework question files
* `submissions`: student hand-ins, under `<user id>/<assignment id>/`
* `solutions`: worked solutions and mark schemes (downloadable only after release)
