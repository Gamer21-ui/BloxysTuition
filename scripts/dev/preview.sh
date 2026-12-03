#!/usr/bin/env bash
# Screenshot a throwaway preview page, then clean up (no matter what).
# Usage: bash scripts/dev/preview.sh <page.tsx> [variant ...]   variant = query string, e.g. "v=stamp" ("" = no query)
#   PREVIEW_W=420 PREVIEW_H=860 PREVIEW_FULL=1 to change the viewport / take full-page shots
#   a variant may end with "#click=Button text" to click something before the screenshot
#   page.tsx should be a client page; read variants with new URLSearchParams(location.search)
#   → /tmp/preview-<n>.png, one per variant
set -e
cd "$(dirname "$0")/../.."
[ -f "$1" ] || { echo "usage: preview.sh <page.tsx> [variant ...]"; exit 1; }
DIR=src/app/login/zz-preview
cleanup() { pkill -f next-server 2>/dev/null || true; rm -rf $DIR .next; }
trap cleanup EXIT
mkdir -p $DIR && cp "$1" $DIR/page.tsx
shift; [ $# -eq 0 ] && set -- ""
NEXT_PUBLIC_SUPABASE_URL=https://example.supabase.co NEXT_PUBLIC_SUPABASE_ANON_KEY=dummy SUPABASE_SERVICE_ROLE_KEY=dummy \
  npx next build >/tmp/preview-build.log 2>&1 || { grep -iE "error|failed" -A5 /tmp/preview-build.log | head -30; exit 1; }
(npx next start -p 3123 >/tmp/preview-start.log 2>&1 &)
for i in $(seq 1 30); do curl -s -o /dev/null localhost:3123 && break; sleep 1; done
python3 - "$@" <<'PY'
import sys, os
from playwright.sync_api import sync_playwright
w, h = int(os.environ.get("PREVIEW_W", 420)), int(os.environ.get("PREVIEW_H", 860))
with sync_playwright() as pw:
    b = pw.chromium.launch(); p = b.new_page(viewport={"width": w, "height": h}, device_scale_factor=2)
    for n, v in enumerate(sys.argv[1:], 1):
        q, _, click = v.partition("#click=")
        p.goto("http://localhost:3123/login/zz-preview" + ("?" + q if q else "")); p.wait_for_timeout(1800)
        if click: p.get_by_text(click, exact=False).first.click(); p.wait_for_timeout(700)
        p.screenshot(path=f"/tmp/preview-{n}.png", full_page=os.environ.get("PREVIEW_FULL") == "1"); print(f"/tmp/preview-{n}.png  {v or '(default)'}")
    b.close()
PY
