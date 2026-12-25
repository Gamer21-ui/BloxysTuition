#!/usr/bin/env bash
# Rebuild seed/setup SQL and run the whole database test suite. Prints only "ok:" lines on -v, failures always.
# Usage: bash scripts/dev/test.sh [-v]
cd "$(dirname "$0")/../.."
bash scripts/dev/pg.sh >/dev/null || { echo "postgres failed to start"; exit 1; }
npm run -s sql:bundle >/dev/null || { echo "sql:bundle failed"; exit 1; }
out=$(PGHOST=/tmp/pgt PGPORT=54329 PGUSER=postgres bash supabase/tests/run.sh 2>&1); code=$?
[ "$1" = "-v" ] && echo "$out" | grep -o "ok: .*"
fails=$(echo "$out" | grep -E "ERROR|FATAL" | head -8)
if [ $code -ne 0 ] || [ -n "$fails" ]; then echo "TESTS FAILED"; echo "$fails"; echo "$out" | grep -B2 -A3 "ERROR" | head -20; exit 1; fi
# Motivation Factory rule-book: every combination stays in range and still teaches the right theory
npx --yes esbuild scripts/dev/motivation-check.ts --bundle --platform=node --outfile=/tmp/motivation-check.js --log-level=error && mc=$(node /tmp/motivation-check.js) || { echo "MOTIVATION RULES BROKEN"; echo "$mc" | grep FAIL | head; exit 1; }
# Holiday dates: the Christmas / New Year banner changes at midnight Mauritius time
npx --yes esbuild scripts/dev/holiday-check.ts --bundle --platform=node --outfile=/tmp/holiday-check.js --log-level=error && hc=$(node /tmp/holiday-check.js) || { echo "HOLIDAY DATES BROKEN"; echo "$hc" | grep FAIL | head; exit 1; }
# Roblox game API: real requests through src/lib/game-api.ts against the test database
npx --yes esbuild scripts/dev/game-api-check.ts --bundle --platform=node --outfile=/tmp/game-api-check.js --log-level=error && ga=$(PGHOST=/tmp/pgt PGPORT=54329 PGUSER=postgres node /tmp/game-api-check.js) || { echo "GAME API CHECK FAILED"; echo "$ga" | grep -v "^ok:" | head; exit 1; }
[ "$1" = "-v" ] && echo "$ga" | grep "^ok:"
# Curtin study section: text and database seed in step, C examples compile like Curtin's (gcc -ansi -pedantic)
npx --yes esbuild scripts/curtin-practice-seed.ts --bundle --platform=node --conditions=react-server --outfile=/tmp/curtin-practice-seed.js --log-level=error && npx --yes esbuild scripts/dev/curtin-check.ts --bundle --platform=node --conditions=react-server --outfile=/tmp/curtin-check.js --log-level=error && cc=$(PGHOST=/tmp/pgt PGPORT=54329 PGUSER=postgres node /tmp/curtin-check.js) || { echo "CURTIN CHECK FAILED"; echo "$cc" | grep -v "^ok:" | head; exit 1; }
[ "$1" = "-v" ] && echo "$cc" | grep "^ok:"
echo "all tests passed ($(( $(echo "$out" | grep -c 'ok:') + $(echo "$ga" | grep -c '^ok:') + $(echo "$cc" | grep -c '^ok:') )) checks)"
