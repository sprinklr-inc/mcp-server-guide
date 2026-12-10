#!/usr/bin/env bash
# Build the Codex / ChatGPT plugin zip from this repo. Do not edit the zip by hand.
# Usage: scripts/build-codex-zip.sh [version]
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cd "$ROOT"

VERSION="${1:-$(tr -d '[:space:]' < VERSION)}"
VERSION="${VERSION#v}"
OUT="dist/codex"
ZIP="dist/sprinklr-codex-plugin-${VERSION}.zip"

"$ROOT/scripts/check-plugin-versions.sh"

rm -rf dist
mkdir -p "$OUT"

cp plugin.json "$OUT/plugin.json"
cp mcp.json "$OUT/mcp.json"
mkdir -p "$OUT/.codex-plugin"
cp .codex-plugin/plugin.json "$OUT/.codex-plugin/plugin.json"
cp -R skills "$OUT/skills"
cp -R assets "$OUT/assets"

python3 "$ROOT/scripts/stamp-version.py" "$VERSION" "$OUT/plugin.json"
python3 "$ROOT/scripts/stamp-version.py" "$VERSION" "$OUT/.codex-plugin/plugin.json"

if grep -rIlE '"client_secret"[[:space:]]*:|"clientSecret"[[:space:]]*:' "$OUT" >/dev/null 2>&1; then
  echo "client secret value found in zip contents" >&2
  exit 1
fi

test -f "$OUT/plugin.json"
test -f "$OUT/mcp.json"
test -f "$OUT/.codex-plugin/plugin.json"

(cd "$OUT" && zip -qr "../sprinklr-codex-plugin-${VERSION}.zip" . -x '*.DS_Store')
unzip -l "$ZIP"
echo "wrote $ZIP"
