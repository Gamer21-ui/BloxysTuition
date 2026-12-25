#!/usr/bin/env bash
# Usage: PGHOST=... PGPORT=... PGUSER=postgres supabase/tests/run.sh
set -e
cd "$(dirname "$0")/../.."
P="psql -v ON_ERROR_STOP=1 -q"
$P -c "drop database if exists funnybloxy_test" -c "create database funnybloxy_test"
for f in supabase/tests/stubs.sql supabase/migrations/*.sql supabase/seed.sql supabase/tests/smoke.sql supabase/tests/exam_review.sql supabase/tests/shop.sql supabase/tests/social.sql supabase/tests/game.sql supabase/tests/tokens.sql supabase/tests/shop_rules.sql supabase/tests/minigames.sql supabase/tests/bounty_rules.sql supabase/tests/game_economy.sql supabase/tests/speedups.sql supabase/tests/phase9.sql supabase/tests/game_v6.sql supabase/tests/heroes_tour.sql supabase/tests/limited_warden.sql supabase/tests/tutor_events.sql supabase/tests/study_desk.sql supabase/tests/holiday.sql supabase/tests/curtin.sql supabase/tests/curtin_practice.sql supabase/tests/curtin_week1.sql; do
  $P -d funnybloxy_test -f "$f"
done
