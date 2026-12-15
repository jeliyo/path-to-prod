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
