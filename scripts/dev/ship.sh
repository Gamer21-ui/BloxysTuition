#!/usr/bin/env bash
# Commit everything, push to GitHub, wait for the Vercel deploy and print one line.
# Usage: bash scripts/dev/ship.sh "commit message"
set -e
cd "$(dirname "$0")/../.."
[ -n "$1" ] || { echo 'usage: ship.sh "message"'; exit 1; }
[ -d src/app/login/zz-preview ] && { echo "zz-preview still exists: remove it first"; exit 1; }
npx tsc --noEmit >/tmp/ship-tsc.log 2>&1 || { echo "typecheck failed:"; head -20 /tmp/ship-tsc.log; exit 1; }
git add -A
# log every push in docs/DEV-LOG.md (newest first): date, message, SQL to run, files changed
LOG=docs/DEV-LOG.md
sqls=$(git diff --cached --name-only --diff-filter=A -- 'supabase/updates/*.sql' | sed 's|^|  - run in Supabase: `|; s|$|`|')
files=$(git diff --cached --stat | tail -1)
entry="## $(TZ=Indian/Mauritius date '+%Y-%m-%d %H:%M') · $1"$'\n'"- ${files# }"$'\n'"${sqls:+$sqls$'\n'}"
{ sed -n '1,/^<!-- entries -->/p' $LOG; echo "$entry"; sed -n '/^<!-- entries -->/,$p' $LOG | tail -n +2; } > $LOG.tmp && mv $LOG.tmp $LOG
git add $LOG
git -c user.name="Gamer21-ui" -c user.email="Gamer21-ui@users.noreply.github.com" commit -q -F - <<MSG
$1

Co-Authored-By: Claude Opus 5.5 <noreply@anthropic.com>
Claude-Session: ${CLAUDE_SESSION_URL:-https://claude.ai/code}
MSG
git -c push.negotiate=true push -q origin main 2>&1 | grep -vE "moved|new location|BloxysTuition.git" || true
sha=$(git rev-parse HEAD); echo "pushed ${sha:0:7}"
for i in $(seq 1 24); do
  st=$(gh api repos/Gamer21-ui/BloxysTuition/commits/$sha/status --jq .state 2>/dev/null || echo unknown)
  [ "$st" = success ] && { echo "vercel: deployed"; exit 0; }
  [ "$st" = failure ] || [ "$st" = error ] && { echo "vercel: FAILED, check the Vercel dashboard"; exit 1; }
  sleep 10
done
echo "vercel: still $st after 4 min"
