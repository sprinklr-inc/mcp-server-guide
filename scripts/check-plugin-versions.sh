#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
VERSION="$(tr -d '[:space:]' < "$ROOT/VERSION")"
fail=0

check() {
  local file="$1"
  local found
  found="$(python3 - "$ROOT/$file" <<'PY'
import json, sys
print(json.load(open(sys.argv[1])).get("version", ""))
PY
)"
  if [[ "$found" != "$VERSION" ]]; then
    echo "version mismatch: $file has '$found', VERSION is '$VERSION'" >&2
    fail=1
  fi
}

check plugin.json
check .codex-plugin/plugin.json
check .claude-plugin/plugin.json
exit "$fail"
