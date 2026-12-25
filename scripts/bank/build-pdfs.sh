#!/usr/bin/env bash
# Makes upload-ready PDFs from content/worksheets/ (run build-worksheets.mjs first).
# Usage: bash scripts/bank/build-pdfs.sh <output folder>
# Needs pandoc (Markdown -> HTML) and LibreOffice (HTML -> PDF).
set -euo pipefail
OUT="${1:?give an output folder}"
REPO="$(cd "$(dirname "$0")/../.." && pwd)"
WS="$REPO/content/worksheets"
CSS="$REPO/scripts/bank/worksheet.css"
TMP="$(mktemp -d)"
while IFS=$'\t' read -r slug ch title chapter _rest; do
  safe_course="$(echo "$title" | tr -cd '[:alnum:] ')"
  num="${ch#ch}"; name="$(printf 'Ch%02d' "$num")"
  mkdir -p "$OUT/$safe_course" "$TMP/$slug"
  for kind in quick-notes questions answers; do
    label=$(case $kind in quick-notes) echo "Quick notes";; questions) echo "Questions";; answers) echo "Answer scheme";; esac)
    pandoc -f markdown+hard_line_breaks "$WS/$slug/$ch-$kind.md" -s --metadata pagetitle="$label" -c "$CSS" --embed-resources \
      -o "$TMP/$slug/$name - $label.html"
  done
done < "$WS/index.tsv"
for d in "$TMP"/*/; do
  slug="$(basename "$d")"
  title="$(awk -F'\t' -v s="$slug" '$1==s{print $3; exit}' "$WS/index.tsv" | tr -cd '[:alnum:] ')"
  (cd "$d" && soffice --headless --convert-to pdf:writer_web_pdf_Export --outdir "$OUT/$title" ./*.html >/dev/null 2>&1)
done
rm -rf "$TMP"
echo "[OK] PDFs in $OUT"
