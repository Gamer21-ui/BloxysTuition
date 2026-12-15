# FunnyBloxy's Academic Comeback: notes for Claude

Next.js 15 + Supabase + Vercel. Owner/tutor: Fun. Workflow: build → preview screenshots → Fun says "push" → push → Fun runs the SQL update in Supabase.
Never push without Fun's go-ahead. Style: few emoji, ASCII markers ([x] [OK] [!] >>), confetti only for a real win.

## Shortcuts (use these instead of re-typing the long commands)
- `bash scripts/dev/test.sh [-v]`: starts local Postgres if needed, runs sql:bundle, the whole DB test suite and the Roblox game API check (scripts/dev/game-api-check.ts); prints one line on success.
- `node scripts/dev/update.mjs supabase/migrations/00NN_x.sql <slug> --check "<sql true when installed>"`:
  writes supabase/updates/<date>-<slug>.sql (split into parts under 18 KB if big), applies it twice to the `up2` DB, saves the check.
- `node scripts/dev/check-query.mjs [n]`: one SELECT Fun pastes in Supabase to see which updates are installed.
- `bash scripts/dev/preview.sh <page.tsx> [query ...]`: builds a throwaway /login/zz-preview page, screenshots each variant to /tmp/preview-N.png, cleans up.
- `CLAUDE_SESSION_URL=<session url> bash scripts/dev/ship.sh "message"`: typecheck, commit with attribution, push, wait for Vercel.
- Every ship.sh push is logged in docs/DEV-LOG.md (date, message, SQL files to run).
- `bash scripts/dev/pg.sh`: just (re)start local Postgres at /tmp/pgt:54329 (rebuilds `up2` if the machine was reset).

## Gotchas
- Supabase blocks UPDATE/DELETE without WHERE inside functions called from the site (pg-safeupdate). Always add a WHERE.
- Update SQL must be safe to run twice; changing a function's return columns needs `drop function` first.
- Don't define React components inside components that re-render each tick; call them as functions.
