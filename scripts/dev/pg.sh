#!/usr/bin/env bash
# Make sure the local test Postgres is running (and create it + the "up2" upgrade DB if the machine was reset).
# Usage: source-free, just run: bash scripts/dev/pg.sh   → prints "pg ready"
set -e
cd "$(dirname "$0")/../.."
D=/tmp/pgt; BIN=/usr/lib/postgresql/16/bin
export PGHOST=$D PGPORT=54329 PGUSER=postgres
if [ ! -d $D/data ]; then
  mkdir -p $D && chown postgres $D
  su postgres -c "$BIN/initdb -D $D/data -A trust -U postgres" >$D/init.log
fi
if ! pg_isready -q 2>/dev/null; then
  rm -f $D/data/postmaster.pid
  su postgres -c "$BIN/pg_ctl -D $D/data -o '-p 54329 -k $D' -l $D/log start -w" >/dev/null
fi
if ! psql -tAc "select 1 from pg_database where datname='up2'" | grep -q 1; then
  psql -q -c "create database up2"
  for f in supabase/tests/stubs.sql supabase/migrations/*.sql supabase/seed.sql; do psql -q -v ON_ERROR_STOP=1 -d up2 -f "$f" >/dev/null; done
  echo "(rebuilt up2 from migrations)"
fi
echo "pg ready"
