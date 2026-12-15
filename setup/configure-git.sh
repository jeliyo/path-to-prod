#!/usr/bin/env bash
# One-time, after create-github-app.sh: make every push from THIS checkout use the agent bot.
# Intended for the demo checkout only. Undo with: git config --local --unset-all credential.helper
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
# shellcheck disable=SC1091
source "$HOME/.config/path-to-prod-agent/app.env"
cd "$ROOT"
git config --local --unset-all credential.helper 2>/dev/null || true
git config --local --add credential.helper ""
git config --local --add credential.helper "$ROOT/demo/bin/git-credential-agent"
git config --local user.name "${APP_SLUG}[bot]"
git config --local user.email "${BOT_USER_ID}+${APP_SLUG}[bot]@users.noreply.github.com"
echo "git in $ROOT now commits and pushes as ${APP_SLUG}[bot]"

# Put demo/bin (gh shim) first on PATH for Claude Code sessions in this checkout.
# Written to the gitignored settings.local.json so no machine path lands in the repo.
FILE="$ROOT/.claude/settings.local.json"
umask 077
python3 -I - "$FILE" "$ROOT/demo/bin" <<'PY'
import json, os, sys
path, bindir = sys.argv[1], sys.argv[2]
data = {}
if os.path.exists(path):
    with open(path) as f:
        data = json.load(f)
data.setdefault("env", {})["PATH"] = bindir + ":/opt/homebrew/bin:/usr/local/bin:/usr/bin:/bin:/usr/sbin:/sbin"
with open(path, "w") as f:
    json.dump(data, f, indent=2)
    f.write("\n")
PY
chmod 600 "$FILE"
echo "Claude Code sessions here now use demo/bin/gh (bot identity)"
