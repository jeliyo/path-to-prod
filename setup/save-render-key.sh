#!/usr/bin/env bash
# One-time: copy the scoped Render key (staging workspace) in the dashboard, then run this.
# Reads the clipboard, saves to the gitignored .claude/settings.local.json, clears the clipboard.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
FILE="${SETTINGS_LOCAL:-$ROOT/.claude/settings.local.json}"
KEY="$(pbpaste | tr -d '[:space:]')"
if [[ "$KEY" != rnd_* ]]; then
  echo "Clipboard doesn't hold a Render key (expected it to start with rnd_). Nothing saved." >&2
  exit 1
fi
mkdir -p "$(dirname "$FILE")"
umask 077
KEY="$KEY" python3 -I - "$FILE" <<'PY'
import json, os, sys
path = sys.argv[1]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
data.setdefault("env", {})["RENDER_STAGING_KEY"] = os.environ["KEY"]
with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
chmod 600 "$FILE"
pbcopy </dev/null
echo "saved (rnd_****${KEY: -4})"
