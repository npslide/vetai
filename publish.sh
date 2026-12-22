#!/usr/bin/env bash
# Render the deck, push the source to main, and publish the slides to GitHub Pages.
# Usage: ./publish.sh ["commit message"]
# Site: https://npslide.github.io/vetai/
set -euo pipefail

cd "$(dirname "$0")"
MSG="${1:-Update slides}"
REMOTE="$(git remote get-url origin)"

echo "==> Rendering slides.qmd"
quarto render slides.qmd

echo "==> Rebuilding the slide index"
(cd .. && python3 "_index/build_index.py" | tail -1) || echo "   (index rebuild skipped)"

echo "==> Pushing source to main"
git add -A
if git diff --cached --quiet; then
  echo "   no source changes"
else
  git commit -q -m "$MSG"
fi
git push -q origin main

echo "==> Publishing to gh-pages"
TMP="$(mktemp -d)"
trap 'rm -rf "$TMP"' EXIT
cp -R slides.html slides_files assets "$TMP"/
printf '<!doctype html><meta charset="utf-8"><meta http-equiv="refresh" content="0; url=slides.html"><title>Paws &amp; Prompts</title><a href="slides.html">Open the slides</a>\n' > "$TMP/index.html"
touch "$TMP/.nojekyll"
(
  cd "$TMP"
  git init -q -b gh-pages
  git add -A
  git commit -q -m "Publish slides: $MSG"
  git push -q -f "$REMOTE" gh-pages
)

echo "==> Done. Live in about a minute at https://npslide.github.io/vetai/"
