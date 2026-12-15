# Website changes the Roblox game asks for

The Roblox side never changes the website. These are requests for the website session to make (then Fun runs the
SQL in Supabase). The game already works without them and turns each one on by itself when the website's ping says
the new version.

## API v7: questions by subject and chapter (`0046_game_question_scope.sql`)
Used by the 1v1 pad (players choose all subjects, some subjects, one subject or chapters) and by every question
round (chapters the student has already done a quiz on come first).

1. Copy `0046_game_question_scope.sql` to `supabase/migrations/` and make the update file as usual
   (`node scripts/dev/update.mjs ... --check "select game_api_version() >= 7"`).
2. `src/lib/game-api.ts`:
   - the `questions` schema gains an optional
     `scope: z.object({ subjects: z.array(z.string().regex(/^[a-z][a-z0-9-]{1,39}$/)).max(8).default([]),
     chapters: z.array(z.object({ subject: z.string().regex(/^[a-z][a-z0-9-]{1,39}$/), number: z.string().regex(/^[A-Za-z0-9.]{1,8}$/) })).max(320).default([]) }).optional()`
   - `dbCall`: `case "questions": return ["game_questions", { p_roblox: b.roblox_id, p_count: b.count, p_scope: b.scope ?? null }];`
   - `GAME_API_VERSION = 7`.
3. `docs/ROBLOX-API.md`, `questions`: document `scope` as above (subject keys like `computer-science`, chapter
   `number` as on the chapter, e.g. `"12"`); with a scope, only questions in those subjects or chapters (still at the
   student's level), and `[]` if none fit.

Until then the game asks for 20 questions (twice if needed) and keeps the ones inside the chosen scope itself,
using each question's `course` and `number`; general questions fill the rest.
