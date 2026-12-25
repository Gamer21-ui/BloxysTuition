# Roblox game API (contract, version 8)

The Roblox game talks to the website **only** through this API: never to Supabase directly. Built in phase 3;
the Roblox side (phase 4 onwards) is built against this page. Code: `src/lib/game-api.ts` (route
`src/app/api/game/route.ts`), database functions in `supabase/migrations/0036`, `0039`, `0041` to `0045` and `0048` to `0050`.
Version 3 added `boost`, `convert` and `spend` (and `convert` in `wallet`); version 4 added `speedup_questions` and
`speedup` (phase 8); version 5 added `leaderboard` and an optional `game` name on `minigame_start` (phase 9).
Version 6 matches the game as built: `quiz_answers`, `duel_result`, `milestone` and `notes`; more `profile` fields
(`days_enrolled`, `alltime_xp`, `week_xp`, `track`, `milestones`, `theme`); and leaderboard rows without website
names. v5's `track` and `tycoon_complete` actions are gone (now `profile.track` and `milestone`, see section 4).
Added later in version 6, without a version bump: `events` (the tutor's double XP switch and live quiz, 0048).
Version 7 (0049) added an optional `scope` on `questions` (subjects and chapters), and chapters the student has done
a quiz on come first. Version 8 (0050) added `homework` and a `subject` on `notes` (the study desk in the study flat).

Rules for the Roblox side (from the plan): no site name or links in-game, never sell tokens, no Robux rewards.

## 1. The route and the secret

```
POST https://<site>/api/game
Content-Type: application/json
x-game-key: <ROBLOX_GAME_KEY>
```

- One route; the JSON body's `action` says what to do (section 4).
- `x-game-key` is a shared secret: random text of 32+ characters, set as `ROBLOX_GAME_KEY` in Vercel. A key
  shorter than 24 characters is never accepted. Keep it **only on the Roblox server**: in the experience's Secrets
  store if you use it, otherwise in a ModuleScript in ServerStorage (server-only). Never in
  ReplicatedStorage, a LocalScript or anything a player's computer can see.
- Changing the key without downtime: set the new one as `ROBLOX_GAME_KEY_NEXT` (both work), update the game,
  then move it to `ROBLOX_GAME_KEY` and remove `ROBLOX_GAME_KEY_NEXT`.
- Only server scripts make these calls (`HttpService:RequestAsync`, with HTTP requests enabled for the experience).
  A player's client never calls the API and never chooses any value in a request.

## 2. Values the game sends

| Field | Rule |
|---|---|
| `roblox_id` | `Player.UserId`, read on the server. Positive whole number. |
| `match_id` | 4-80 characters, new for every match: `HttpService:GenerateGUID(false)`. The same `match_id` again is treated as a retry of the same match (it never pays twice). |
| `mode` (mini-games) | `"1v1"`, `"team"` or `"ffa"` (free-for-all). |
| `team` | 1-8, only in `"team"` games (1v2 = one player on team 1, two on team 2). |

Retries are safe: every call can be repeated with the same body after a timeout (see each action for what a repeat
returns). Use the same `match_id` when retrying.

## 3. Answers and errors

Every refusal has the same body: `{"ok": false, "error": "<code>", "message": "<text>"}`.

| HTTP | `error` | Meaning | What the game does |
|---|---|---|---|
| 200 | (none) | Success. Body as described per action | Use it |
| 200 | `bad_code` | `link`: the code is wrong or expired | Show `message`, let them try again |
| 200 | `not_linked` | `spend`, `convert`, `boost`, `speedup`, `milestone` for a Roblox account no student has linked (body also has `"linked": false`) | Don't give the item; show `message` |
| 200 | `not_yet` | `milestone`: `as_one_year` asked for before the date (`due_on` says when) | Ask again on a later visit |
| 200 | `not_eligible` | `milestone`: `as_one_year` for a student who isn't on AS, or a tutor | Don't ask again |
| 200 | `unknown_match` | `minigame_finish`/`minigame_cancel` for a `match_id` that was never started | Bug in the game: log it |
| 200 | `winner_not_in_match` | A winner wasn't one of the players in `minigame_start` | Bug in the game: log it |
| 400 | `bad_request` | The body broke a rule (`message` says which; `issues` lists up to 3 field problems) | Bug in the game: don't retry |
| 400 | `bad_request` | `spend`/`convert` refused by the economy rules: `not enough coins (you have 120)`, `not enough tokens (you have 3)`, `convert tokens in steps of 2`, `weekly coin limit: you can convert 4 more tokens this week` | Normal: show `message` (not `error`, which is only a code) |
| 401 | `not_allowed` | Missing or wrong `x-game-key` | Check the key; don't retry |
| 429 | `rate_limited` | Too many calls (section 5) | Wait, then retry |
| 503 | `sql_update_needed` | The website's database update for the game isn't installed yet | Tell the owner; retry later |
| 500 | `database_error` | Something went wrong on the website | Retry once after a few seconds |

Students who haven't linked their Roblox account get `{"linked": false}` from `profile`, `wallet`, `result`,
`quiz_answers`, `speedup_questions` and `notes`; they can still play, for nothing.

## 4. Actions

### `ping`: is everything set up?
Request `{"action": "ping"}` → `{"ok": true, "api": 8, "db": 8, "time": "2026-12-23T05:30:00.000Z"}`.
`api` is the website's code, `db` the version the database is ready for; a 503 means the SQL update isn't installed.
Use a newer action or field only when both say its version (the website's SQL is run before the code goes live).

### `link`: connect a Roblox account to a student
The student makes a code on the website (the Me page: 6 characters, valid 10 minutes, single use) and types it in-game.

Request `{"action": "link", "roblox_id": 123456, "code": "K7Q2MX"}` (case and spaces don't matter)
- success: `{"ok": true, ...the profile below}`
- wrong or expired: `{"ok": false, "error": "bad_code", "message": "That code is wrong or has expired. ..."}`
- at most 5 tries a minute per player (then 429).

Linking a Roblox account that was linked to someone else moves it. Unlinking happens on the website only.

### `profile`: who is this player?
Request `{"action": "profile", "roblox_id": 123456}` →
```json
{"linked": true, "name": "Ava", "role": "student", "tier": "O", "subjects": ["cs", "business"],
 "xp": 2450, "level": 7, "prestige": 0, "xp_boost": 1.00, "coins": 310, "streak": 4,
 "title": "The Comeback Kid", "name_style": "ocean", "frame": "silver",
 "tokens": 45, "weeks_enrolled": 6, "scholar": true,
 "today": {"xp_used": 25, "xp_cap": 400, "coins_used": 0, "coin_cap": 300},
 "days_enrolled": 45, "alltime_xp": 2450, "week_xp": 180, "week_resets_at": "2026-12-20T20:00:00+00:00",
 "track": {"name": "standard", "cost_percent": 100, "gate_divisor": 1, "on_leaderboards": true, "as_year_at": null},
 "milestones": [{"key": "tycoon_complete", "granted_at": "2026-12-15T09:12:00+00:00", "xp": 250, "coins": 50,
                 "title": "Academy Architect"}],
 "theme": {"name": "Bloxy", "background": "#EFF7FF", "surface": "#FFFFFF", "accent": "#58CC02", "text": "#1E293B"}}
```
- `tier`: `"O"`, `"AS"` or `"A"` (A = A2, the last year: the fast track). `role`: `"student"` or `"tutor"`.
- `subjects`: the student's subjects, or `null` for all. `title`: the equipped title's text; `name_style`/`frame`: equipped cosmetic codes; each `null` when none.
- `weeks_enrolled`: whole weeks since they joined (tycoon stages unlock by this, phase 5).
- `today`: the game XP paid today (`result`, `quiz_answers`, `duel_result`) against the tutor's daily XP cap. Game coins are always 0 now.
- `name` is the student's website name: show it only to that player (a welcome line), never above their head, on a
  board or to anyone else.
- `xp` is the XP towards their level, which starts again when they prestige or take a comeback reset. `alltime_xp` is
  every XP ever earned, boosts included: the all-time board's score.
- `week_xp` (v6): XP since Monday 00:00 **Mauritius time**, counted before any multiplier (tycoon/pet boost,
  prestige): the weekly board's score. It goes back to 0 at `week_resets_at` (Sunday 20:00 UTC).
- `days_enrolled` (v6): whole days since they joined, Mauritius dates (`weeks_enrolled` is this divided by 7).
- `track` (v6, was the `track` action): `name` is `"standard"` (O Level), `"as"` or `"a_fast"` (A Level, A2: the
  fast track). For `a_fast`, multiply tycoon prices by `cost_percent`/100 (40) and divide week-gates by
  `gate_divisor` (3.5): economy rules, so read them here rather than hard-coding them. `on_leaderboards` is false
  for A Level students and tutors. `as_year_at` (AS only, else `null`) is the date of the one-year milestone
  (365 days enrolled).
- `milestones` (v6): what the student has earned for good (`key` is `tycoon_complete` or `as_one_year`), with the
  XP and coins it paid and its title. Promotions, prestige and comeback resets never take them away.
- `theme` (v6): the student's website theme as colours for the game's GUI: `name` and four `#RRGGBB` colours
  (capitals), or `null`. Light and dark follow what they picked on the website: Bloxy `#EFF7FF`/`#FFFFFF`/`#58CC02`/`#1E293B`,
  Bloxy (dark) `#131F24`/`#202F36`/`#58CC02`/`#F1F7FA`, Dark Gamer `#090911`/`#11111F`/`#FF4655`/`#E9EBFF`,
  Retro `#D8D8D8`/`#FFFFFF`/`#0D69AC`/`#141414`, Retro (dark) `#1E1E22`/`#303036`/`#348ED6`/`#EBEBEB`
  (background/surface/accent/text). `link` answers with the same profile.

### `wallet`: tokens and coins
Request `{"action": "wallet", "roblox_id": 123456}` →
```json
{"linked": true, "tokens": 55, "coins": 310,
 "today": {"tokens": 18, "cap": 50},
 "week": {"coins": 60, "cap": 175},
 "minigames": {"entry": 5, "won_today": 10, "daily_cap": 30,
               "max_per_game": {"1v1": 10, "team": 15, "ffa": 20}, "repeat_limit": 3},
 "convert": {"step": 2, "rate": 2.5, "max": 46}}
```
- `today`: study tokens from quizzes, streak and battles today (homework and class tokens don't count).
- `week`: coins this week from quizzes, the arcade, battles and converting, against the 175 cap.
- `minigames`: the mini-game rules now (they're tunable on the website) and what this player has won today.
- `convert` (v3): tokens convert in steps of `step`, at `rate` coins each; `max` is the most tokens this player can
  convert right now (their tokens, and what's left of the weekly coin cap).

### `questions`: questions for a match
Request `{"action": "questions", "roblox_id": 123456, "count": 5}` (`count` 1-20, default 5) →
```json
[{"id": "75b48a40-54d2-5629-ac30-5d9f06ce050f", "prompt": "How is the margin of safety calculated?",
  "options": ["Actual output − break-even output", "Total revenue − profit for the year", "...", "..."],
  "correct": 0, "course": "O Level Business", "chapter": "Operations management", "number": "4"}]
```
- From the student's level and subjects (any course if not linked), 2-6 options each, random order, except that
  chapters the student has finished a quiz on come first (v7).
- `correct` (0-based) is for the **server only**: never send it to a client. Send the client `prompt` and `options`,
  and check answers on the server or let `result` check them.
- `scope` (v7, optional): `{"subjects": ["business"], "chapters": [{"subject": "computer-science", "number": "12"}]}`
  keeps only questions in those subjects, or in those chapters, still at the student's level (any level if not
  linked), and may be a subject they don't take. Subject keys are the website's (`computer-science`,
  `microsoft-office`: lowercase letters, digits and `-`, 2-40 characters), at most 8; `number` is the chapter's number
  as in each question's `number` (`"12"`, `"4.2"`: letters, digits and `.`, 1-8 characters), at most 320. Both lists
  default to `[]`; both empty (or no `scope`, or `null`) means the student's own subjects. Nothing fits → `[]`: fill
  up with general questions in the game. A bad key or number: 400.

### `result`: a match's answers (XP and mistakes)
Request:
```json
{"action": "result", "roblox_id": 123456, "match_id": "8f1c...", "mode": "pvp-1v1", "won": true,
 "answers": [{"question_id": "75b48a40-...", "choice": 2, "ms": 3100}, {"question_id": "...", "choice": null}]}
```
- The older one-call version of `quiz_answers` (answers plus a win bonus). The game uses `quiz_answers` and
  `duel_result`; don't send `result` for the same answers as well.
- `mode`: free text, 1-30 characters (for the records). `answers`: up to 30; `choice` 0-9 or `null` (no answer);
  `ms` optional, 0-600000.
- Answers are checked on the website (the game's idea of right or wrong is never used). Wrong answers go to the
  student's Mistakes page and Fix my mistakes deck.
- Pays 5 XP per right answer and +20 XP for a win, times the prestige boost, cut to the tutor's daily XP cap.
  **No coins** (wins pay study tokens through mini-games).
- Response: `{"linked": true, "right": 1, "wrong": 1, "xp": 25, "coins": 0, "leveled_up": false, "capped": false, "today": {...}}`.
  The same `match_id` again: `{"linked": true, "duplicate": true}` (nothing paid twice).
- Send one `result` per linked player per match.

### `minigame_start`: take the entries
Request:
```json
{"action": "minigame_start", "match_id": "c0ffee...", "mode": "team",
 "players": [{"roblox_id": 111, "team": 1}, {"roblox_id": 222, "team": 2}, {"roblox_id": 333, "team": 2}]}
```
- 2-16 different players. `"1v1"`: exactly 2. `"team"`: every player has a `team`, at least two teams.
  `"ffa"`: no teams (everyone is their own side).
- Each player who can still win something pays the entry (5 tokens) into the pot. The others play for nothing,
  with a `reason`:

| `reason` | Why they play for nothing |
|---|---|
| `not_linked` | No linked website account |
| `not_student` | A tutor |
| `free_game` | Mini-game tokens are switched off (entry set to 0) |
| `daily_cap` | Already won 30 tokens today (less than one entry left) |
| `repeat_opponent` | Already played 3 games today against every opponent in this game |
| `no_tokens` | Fewer than 5 tokens |

Response (the match state, also returned by finish and cancel):
```json
{"ok": true, "match_id": "c0ffee...", "mode": "team", "status": "open", "entry": 5, "pot": 15,
 "players": [{"roblox_id": 111, "linked": true, "team": 1, "for_tokens": true, "paid": 5, "reason": null,
              "won": null, "payout": 0, "refund": 0, "tokens": 40}, ...]}
```
- `tokens`: the player's balance after this call (`null` if not linked). `status`: `open`, `finished` or `cancelled`.
- The same `match_id` again returns the existing match with `"duplicate": true` and charges nothing.

### `minigame_finish`: pay the winners
Request `{"action": "minigame_finish", "match_id": "c0ffee...", "winners": [222, 333]}`
- `winners`: the whole winning team in a team game, the one winner in a 1v1 or free-for-all. `[]` = a draw:
  everyone gets their entry back.
- The winners who paid share the pot equally. Each gets at most 10 (1v1), 15 (team) or 20 (free-for-all), and at
  most what's left of their 30 a day, but always at least their own entry back. What doesn't divide evenly or is
  over a cap is gone: prizes only ever come out of the pot, so mini-games never create tokens. Prizes are never boosted.
  (Caps confirmed by Fun on 15 Dec 2026: at most 10 / 15 / 20 tokens a game and 30 a day in total, about 75 coins.)
- Response: the match state with `won`, `payout` and the new `tokens` per player (`"draw": true` for a draw).
  Finishing again returns it with `"duplicate": true` and pays nothing more.

Examples with 5-token entries: 1v1, the winner gets 10. 2v2, each winner gets 10. 1v2, the solo winner gets 15
(the pair would get 7 each). Free-for-all with 6 paying players, the winner gets 20 (the pot is 30).

### `minigame_cancel`: the match didn't finish
Request `{"action": "minigame_cancel", "match_id": "c0ffee..."}` → the match state, `status: "cancelled"`,
every entry back in `refund`. Use it when a match is abandoned (players left, the server is shutting down:
`game:BindToClose`). A match that is never finished or cancelled is cancelled and refunded automatically after
2 hours. Cancelled matches don't count toward the 3-games-a-day limit.

### `boost`: tycoon stages and best pet (v3)
Request `{"action": "boost", "roblox_id": 123456, "stages": 7, "pet": "dragon"}` →
`{"linked": true, "stages": 7, "pet": "dragon", "xp_mult": 2.75, "coin_mult": 1.4375}`
- `stages`: tycoon stages fully built, 0-7. `pet`: the best pet owned (`bookworm`, `owl`, `robocat`, `phoenix`,
  `dragon`), or `""`, `null` or left out for none (then `"pet": null` comes back).
- The website works the boost out: stage curve (0-7: 1.00, 1.05, 1.25, 1.50, 1.75, 2.00, 2.25, 2.50) + pet
  (+0.05, +0.10, +0.20, +0.35, +0.50), at most **2.75x XP** including pets (economy rule `game_boost_xp_max`).
  Coins get a quarter of the XP bonus, at most **1.5x** (`game_boost_coin_max`).
- It multiplies study rewards on the website (quizzes, homework, attendance, arcade, battles, duels, races, live
  lessons, presentations, heists) **before** the caps, so the 175-a-week coin cap still holds. Never boosted:
  mini-game prizes, tokens, conversions, game XP (`result`, `quiz_answers`, `duel_result`), milestone rewards,
  tutor bonuses, achievements, bounties.
- Send it on join, when a stage finishes and when a pet is bought: each report replaces the last one.
- Refusals: 400 `bad stages`, 400 `unknown pet`, 200 `not_linked`.

### `convert`: tokens into coins (v3)
Request `{"action": "convert", "roblox_id": 123456, "tokens": 10, "request_id": "cv-0f3a9c41d2e84b7f"}` →
```json
{"ok": true, "duplicate": false, "converted": {"tokens": 10, "coins": 25},
 "linked": true, "coins": 335, "tokens": 45,
 "week": {"coins": 85, "cap": 175}, "convert": {"step": 2, "rate": 2.5, "max": 36}}
```
- Same rules as the website's shop page: steps of `step` tokens, `rate` coins a token (rounded down), and the coins
  count toward the 175-a-week cap. Never boosted.
- `request_id`: 8-64 characters `A-Z a-z 0-9 _ -`, new for each conversion. Sending the same one again converts
  nothing and answers `"duplicate": true` with `converted` from the first time and today's balances.
- `coins` and `tokens` are the balances **after** converting; `converted` is what this call moved.
- Refusals (400, show `message`): `convert tokens in steps of 2`, `not enough tokens (you have 3)`,
  `weekly coin limit: you can convert 4 more tokens this week`, `converting tokens is switched off`,
  `bad request id`; 200 `not_linked`.

### `spend`: coins for tycoon upgrades and pets (v3)
Request `{"action": "spend", "roblox_id": 123456, "currency": "coins", "amount": 250, "item": "pet:owl", "request_id": "pet-123456-owl"}` →
```json
{"ok": true, "duplicate": false, "spent": {"coins": 250, "item": "pet:owl"},
 "linked": true, "coins": 85, "tokens": 45,
 "week": {"coins": 85, "cap": 175}, "convert": {"step": 2, "rate": 2.5, "max": 36}}
```
- Coins only: `currency` can be left out (`"coins"`); `"tokens"` is refused (400) because tokens are only spent as
  a mini-game entry, through `minigame_start`.
- `amount`: 1 to 5000 coins (economy rule `game_spend_max_coins`). The website doesn't know tycoon or pet prices:
  the game decides them.
- `item`: 1-60 characters `A-Z a-z 0-9 _ . : -`, e.g. `tycoon:front_path`, `pet:owl`. `request_id`: 4-100 of the
  same characters, one per purchase. Sending the same one again charges nothing and answers `"duplicate": true`
  with `spent` from the first time. Give the item when `ok` is true, whether `duplicate` is true or false.
- Spending doesn't touch XP, the weekly coin cap or the website's shop. Every spend is a row in `game_spends`.
- Refusals (400, show `message`): `not enough coins (you have 120)`, `the game can spend at most 5000 coins at a time`,
  `bad item`, `bad request id`; 200 `not_linked`.

### `speedup_questions`: revision questions while a build is running (v4)
Request `{"action": "speedup_questions", "roblox_id": 123456, "count": 3}` (`count` 1-10, default 3) →
```json
{"linked": true, "questions": [
  {"id": "6f1c...", "kind": "revision", "prompt": "What does RAM lose when the power goes off?",
   "options": ["Nothing", "Its contents", "Its speed"], "correct": 1, "explanation": "RAM is volatile.",
   "course": "O Level Computer Science", "topic": "Memory and storage"},
  {"id": "a93e...", "kind": "bank", "prompt": "...", "options": ["...", "..."], "correct": 0, "explanation": null,
   "course": "O Level Computer Science", "topic": "Data storage"}]}
```
- `revision` questions are the tutor's own, written for this student about what they just learnt (phase 8b). They
  come first, each one until it's answered once. The rest (`bank`) come from the question bank of the student's own
  subjects at their level.
- Only O Level, AS and A Level subjects (a Cambridge syllabus code): never skills courses like Excel or Microsoft
  Office. A student with nothing to revise gets `"questions": []`.
- `correct` (index into `options`) is for the game server only: never send it to the player's client before they
  answer. `explanation` (may be `null`) can be shown after. Not linked → `{"linked": false}`.

### `speedup`: answers that cut a build's timer (v4)
Request:
```json
{"action": "speedup", "roblox_id": 123456, "build_id": "ty-123456-study_desk", "build_seconds": 86400,
 "answers": [{"question_id": "6f1c...", "choice": 1}, {"question_id": "a93e...", "choice": null}]}
```
→
```json
{"ok": true, "linked": true, "build_id": "ty-123456-study_desk", "build_seconds": 86400,
 "right": 1, "wrong": 1, "ignored": 0, "right_total": 1, "cut_seconds": 8640, "max_cut_seconds": 43200}
```
- `build_id`: 1-100 characters `A-Z a-z 0-9 _ . : -`, one per build (the tycoon's purchase id works). `build_seconds`:
  the build's full time, 1 to 2,592,000 (30 days). The first report fixes it; later calls can't change it.
- `answers`: up to 20, `choice` is the option index or `null` (no answer). The website checks them itself.
- Each right answer cuts 10% of the build's time (economy rule `speedup_percent_per_right`), and the total is never
  more than half (`speedup_max_percent`, 50, can only be lowered). `cut_seconds` is the **total** cut for this
  build so far: finish the build at start + `build_seconds` - `cut_seconds`. So a retried call is safe, and
  `"answers": []` (or leaving it out) just reports the cut so far.
- `right`/`wrong` count this call's new answers. `ignored`: answered already for this build, or not one of this
  student's revision questions (other subjects, Microsoft Office, someone else's tutor question).
- No XP, coins or tokens: the reward is the shorter timer. Wrong answers to `bank` questions go into the student's
  "Fix my mistakes" deck on the website; the tutor sees every answer to their own questions.
- Refusals (400, show `message`): `bad build id`, `build_seconds must be 1 to 2592000`,
  `answers must be a list of at most 20`, `bad answer: ...`; 200 `not_linked`.

### Quiz Battle and any other mini-game (v5)
Every mini-game uses `minigame_start` / `minigame_finish` / `minigame_cancel` with the same entry (5 tokens), payouts
(the pot) and caps (10/15/20 a game, 30 a day, the repeat limit). `minigame_start` takes an optional
`"game": "quiz_battle"` (1-30 characters `a-z 0-9 _`): the website accepts it and ignores it, so it changes nothing.
Quiz Battle questions can come from `questions` (with the answers, for the server only).

### `leaderboard`: the all-time and weekly boards (v5)
Request `{"action": "leaderboard", "board": "alltime" | "weekly", "limit": 10, "roblox_id": 123456}`. `limit` is 1-50,
default 10. `roblox_id` is optional and adds `me`. Answer:
```json
{"board": "weekly", "resets_at": "2026-12-20T20:00:00+00:00",
 "rows": [{"rank": 1, "roblox_id": 123456, "title": "Academy Architect", "level": 14, "prestige": 0, "xp": 820}],
 "me": {"rank": 4, "xp": 310, "level": 9, "on_board": true}}
```
- `alltime`: every XP ever earned, boosts included (the same as the website's All-time XP board), plus level.
- `weekly`: XP since Monday 00:00 Mauritius time (`resets_at`), counted before any multiplier (tycoon/pet boost,
  prestige, harder-content bonus).
- A Level (fast track) students are on neither board. Their `me` is `{"rank": null, "on_board": false, "reason": "a_level_track", ...}`.
- No website names (v6): the game is public, so it shows each row's Roblox name from `roblox_id`
  (`Players:GetNameFromUserIdAsync`, cached). `roblox_id` is `null` for a student who hasn't linked the game: show a
  placeholder such as "Student". `me` is `null` without `roblox_id`, or for an unlinked account.
- This is the one leaderboard: read it from the website rather than keeping boards of your own, so the game and the
  website always agree (same scores, same Monday-midnight Mauritius reset, A Level students left out).

### `quiz_answers`: the answers from any question round (v6)
Request:
```json
{"action": "quiz_answers", "roblox_id": 123456, "match_id": "8f1c...", "game": "obby",
 "answers": [{"question_id": "75b48a40-...", "choice": 2, "ms": 3100}, {"question_id": "...", "choice": null}]}
```
→
```json
{"ok": true, "linked": true, "match_id": "8f1c...", "right": 1, "wrong": 0, "ignored": 1, "duplicate": false,
 "xp": 5, "capped": false, "today": {"xp_used": 30, "xp_cap": 400, "coins_used": 0, "coin_cap": 300}}
```
- For every question round: each mini-game's questions, Obby of Knowledge gates and Duel Arena rounds. One call per
  linked player; send answers as they come or all at the end, in as many calls as you like.
- Each question counts **once per player per `match_id`**, so a round's answers and the in-game answers of the same
  match can be sent separately with the same `match_id`. Answers already counted come back as `ignored`;
  `duplicate: true` means nothing in this call was new (a retry), so nothing was paid.
- `choice`: the 0-based option index, or `null`/left out for no answer in time (that isn't a mistake). `ms` optional,
  0-600000. Up to 60 answers a call. Question ids come from `questions`, or `speedup_questions` (the tutor's own
  revision questions count once ever, as in `speedup`). Any other id is `ignored`.
- The website checks the answers (the game's idea of right or wrong is never used). Wrong answers go to the student's
  Mistakes page and Fix my mistakes deck, labelled with `game` (optional, 1-30 characters `a-z 0-9 _`, e.g. `obby`,
  `duel_arena`, `quiz_battle`; shown as "Roblox: obby"; default `mini_game`).
- Pays 5 XP per right answer (economy rule `game_quiz_xp_per_right`), times the prestige boost, cut to the tutor's
  daily game XP cap (`capped: true` when it was cut). No coins, no tokens: the prize of a mini-game is its pot.
- Refusals (400): `bad match id`, `bad game name`, `bad answer: ...`. Not linked → `{"linked": false}`.

### `duel_result`: a Duel Arena match (v6)
Request:
```json
{"action": "duel_result", "match_id": "d-6c1e...",
 "players": [{"roblox_id": 111, "right": 4, "health_left": 60, "won": true},
             {"roblox_id": 222, "right": 2, "health_left": 0, "won": false}]}
```
→
```json
{"ok": true, "duplicate": false, "match_id": "d-6c1e...",
 "players": [{"roblox_id": 111, "linked": true, "result": "win", "counted": true, "xp": 20},
             {"roblox_id": 222, "linked": false, "result": "loss", "counted": false, "xp": 0}]}
```
- Exactly 2 different players, in any order; at most one `won: true`, and both `false` is a draw. `right` 0-100
  (default 0) and `health_left` (optional, 0 or more) are kept for the records.
- The duel goes into each linked student's battle records on the website: their recent battles and the Battle wins
  board, like a website duel.
- A **counted** duel pays 20 XP for a win and 10 for a draw (economy rules `game_duel_win_xp`, `game_duel_draw_xp`),
  times prestige, under the daily game XP cap; a loss pays nothing. At most 5 counted duels a day per student, and 3
  a day against the same opponent (`game_duel_daily`, `game_duel_per_opponent`): later duels are recorded with
  `"counted": false` and 0 XP and don't count on the board. No coins or tokens (the match prize is the mini-game pot).
- The right answers in the duel's rounds earn their XP through `quiz_answers` (same `match_id` is fine): `duel_result`
  pays only for the result, so nothing is paid twice.
- The same `match_id` again answers `"duplicate": true` with what was recorded the first time. When neither player
  is linked nothing is stored (both come back `"linked": false`).
- Refusals (400): `a duel needs two different players`, `only one player can win a duel (both false = a draw)`,
  `bad match id`, and a body without exactly 2 players.

### `milestone`: the whole tycoon built, or a year on the AS course (v6)
Request `{"action": "milestone", "roblox_id": 123456, "milestone": "tycoon_complete", "request_id": "ms-123456-tycoon_complete"}` →
```json
{"ok": true, "linked": true, "duplicate": false, "milestone": "tycoon_complete", "xp": 250, "coins": 50,
 "granted_at": "2026-12-15T09:12:00+00:00", "title": "Academy Architect",
 "items": [{"kind": "title", "code": "t-architect", "name": "Academy Architect"},
           {"kind": "frame", "code": "architect", "name": "Architect Frame"},
           {"kind": "name_style", "code": "architect", "name": "Architect Name"}]}
```
- `tycoon_complete`: the game says the whole tycoon is built (the website trusts it). Pays 250 XP + 50 coins
  (economy rules `milestone_tycoon_xp`, `milestone_tycoon_coins`) and gives the "Academy Architect" title (worn at
  once) and two ultra-rare cosmetics.
- `as_one_year`: AS Level students, 365 days after they joined (economy rule `as_milestone_days`; `profile.track.as_year_at`
  is the date). Pays 150 XP + 25 coins (`milestone_as_xp`, `milestone_as_coins`) and gives the "AS Graduate" title
  and the AS Laurel frame. The website checks the tier and the date itself; before the date the answer is
  `{"ok": false, "error": "not_yet", "due_on": "2027-03-02", "message": "..."}`. The website's daily job also gives
  it on the day, so the game's first call may already answer `"duplicate": true`: that's normal.
- Each milestone is given and paid once per student, for good, and the student gets a website notification. Asking
  again answers `"duplicate": true` with what was given the first time, so retries are safe. `request_id` (4-100
  characters) is optional and only for the game's logs. XP is times the prestige boost; never the tycoon/pet boost,
  and the coins don't count toward the 175-a-week cap.
- Refusals: 200 `not_yet`, `not_eligible`, `not_linked` (show `message`); 400 for any other `milestone` value.

### `notes`: pages for the Book of Knowledge (v6, `subject` v8)
Request `{"action": "notes", "roblox_id": 123456, "count": 12}` (`count` 1-20, default 12; optional `"subject":
"computer-science"` keeps only that subject's notes, v8) →
```json
{"linked": true, "notes": [
  {"id": "3f2a...", "topic": "Physics", "text": "Speed = distance ÷ time. Units: m/s.", "from_tutor": false, "subject": null},
  {"id": "9b10...", "topic": "Computer Science", "text": "Binary search needs a sorted list.", "from_tutor": true,
   "subject": "computer-science"}]}
```
- `subject` (v8): the subject key of the note's course, or `null` for a note with no course (a student's own note
  can have none: sort those under Other). With `subject` in the request, notes with no course are left out.
- The student's own notes (written on their Me page, at most 50) and the tutor's: notes for this student, and notes
  for everyone taking one of their courses. A random mix each call, so cache it for a few minutes.
- `text`: plain text on one line, at most 140 characters. `topic`: at most 40 characters, or the course (e.g.
  "Computer Science") for a tutor's course note without one, or `null`. `from_tutor` says who wrote it: never a name.
- The website refuses links and @names in notes. Notes are typed by people, so run `text` and `topic` through
  Roblox's text filter before showing them (`TextService:FilterStringAsync(text, player.UserId)`, then
  `GetNonChatStringForUserAsync(player.UserId)`), like any user text. Not linked → `{"linked": false}`.

### `events`: double XP and the live quiz (v6, added later)
Request `{"action": "events"}` →
```json
{"ok": true, "events": {"double_xp": true, "live_quiz_at": "2026-12-16T11:20:00+00:00"}, "time": "2026-12-16T11:20:04.512Z"}
```
- For the whole game, not one player: poll it from each server every 15-30 seconds. `time` is the website's clock.
- `double_xp`: the tutor's Double XP switch (Tutor HQ; for exam weeks, holidays and so on). The website does the doubling itself:
  `quiz_answers`, `duel_result` and `result` already answer with the doubled `xp` (still under the daily game XP
  cap in `today`), and study XP on the website doubles too. Don't double anything in the game; just show it
  (a hub banner, "2x" next to XP gains).
- `live_quiz_at`: when the tutor pressed Start live quiz, or `null`. Start a quiz in the hub when it holds a time
  this server hasn't run yet (remember the last one). It stays set for 10 minutes (economy rule
  `live_quiz_minutes`), then goes back to `null`; Stop in Tutor HQ makes it `null` sooner. A server that starts
  while it's set can still run or join it (compare with `time` to see how long ago it began). Pressing Start
  again while one runs keeps the same time, so one press is one quiz. Questions come from `questions` and the
  answers go to `quiz_answers` as usual (for example `"game": "live_quiz"`).
- Treat both as off when a field is missing or the call fails: a website without this answers 400 `bad_request`
  (unknown action), and 503 `sql_update_needed` before its SQL update. It came without a version bump (version 7
  is the question scope).

### `homework`: what the student still has to hand in (v8)
Request `{"action": "homework", "roblox_id": 123456}` →
```json
{"linked": true, "homework": [
  {"id": "5c1e...", "title": "Past paper 2 (Q1-4)", "kind": "paper", "subject": "business", "course": "O Level Business",
   "due_at": "2026-12-24T16:00:00+00:00", "xp": 80},
  {"id": "8d02...", "title": "Binary worksheet", "kind": "worksheet", "subject": "computer-science",
   "course": "O Level Computer Science", "due_at": null, "xp": 80}]}
```
- As on the student's Homework page: live work for their level (O Level, or AS and A Level together) and their
  subjects (all if they haven't chosen), not handed in and not skipped by the tutor, late work included.
- `due_at`: the student's own deadline, with any Homework Extension added, or `null` (no deadline). Soonest first,
  late work at the top, no deadline last; at most 20.
- `kind`: `homework`, `worksheet`, `mock` or `paper`. `xp`: the XP for handing it in on the website. `title` is typed
  by the tutor. No instructions, files, marks or names: handing in happens on the website.
- Not linked → `{"linked": false}`. The list only changes when the tutor sets work or the student hands some in,
  so caching it for a minute or two is fine.

### Gone in v6: `track` and `tycoon_complete`
Both answer 400 now. `track` is `profile.track` plus `days_enrolled` and `milestones`; `tycoon_complete` is
`milestone` with `"milestone": "tycoon_complete"`.

## 5. Rate limits

Per server instance of the website: 60 calls a minute per player (`roblox_id`, `homework` and `notes` included), 60
a minute per `match_id` for the mini-game calls and `duel_result`, 30 pings and 120 `events` calls a minute (every
game server together), and 5 `link` tries a minute per player. A normal game stays far below these.

## 6. Example (Luau, server script)

```lua
local HttpService = game:GetService("HttpService")
local URL = "https://<site>/api/game"
local KEY = require(game:GetService("ServerStorage").GameApiKey) -- a ModuleScript that returns the key

local function call(body)
	for try = 1, 3 do
		local ok, res = pcall(HttpService.RequestAsync, HttpService, {
			Url = URL, Method = "POST",
			Headers = { ["Content-Type"] = "application/json", ["x-game-key"] = KEY },
			Body = HttpService:JSONEncode(body),
		})
		if ok and res.StatusCode == 200 then return HttpService:JSONDecode(res.Body) end
		if ok and res.StatusCode ~= 429 and res.StatusCode < 500 then -- a refusal: retrying won't help
			warn("game api", res.StatusCode, res.Body); return nil
		end
		task.wait(2 * try) -- network trouble, 429 or 5xx: wait and retry with the same body
	end
	return nil
end

-- a 1v1 mini-game
local match = HttpService:GenerateGUID(false)
local state = call({ action = "minigame_start", match_id = match, mode = "1v1",
	players = { { roblox_id = p1.UserId }, { roblox_id = p2.UserId } } })
-- ... play ...
call({ action = "minigame_finish", match_id = match, winners = { winner.UserId } })
```

## 7. Not in the API yet

Phase 9 is the last phase in the plan; version 6 brought the website in line with the game as built, and versions 7
and 8 added what the game asked for next (question scope, study desk). Monthly shop
votes happen on the website only. The game must not take coins or tokens any other way than
`minigame_start` (tokens) and `spend` (coins).
