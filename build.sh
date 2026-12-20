#!/usr/bin/env bash
set -euo pipefail

BASE="https://locked-room-i67cvn-preview.freebuff.site"
rm -rf dist
mkdir -p dist

fetch() {
  local path="$1"
  mkdir -p "dist/$(dirname "$path")"
  curl -fsSL --globoff --retry 5 --retry-delay 2 --retry-all-errors "$BASE/$path" -o "dist/$path"
}

fetch "index.html"
ASSET="$(grep -o 'assets/index-[A-Za-z0-9_-]*\.js' dist/index.html | head -1)"
if [ -z "$ASSET" ]; then
  echo "No JS asset found in index.html" >&2
  exit 1
fi
fetch "$ASSET"

while IFS= read -r path; do
  [ -n "$path" ] && fetch "$path"
done < files.txt

echo "Fetched build: $ASSET"
