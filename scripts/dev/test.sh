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
echo "all tests passed ($(echo "$out" | grep -c 'ok:') checks)"
