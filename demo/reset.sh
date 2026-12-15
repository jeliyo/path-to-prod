#!/usr/bin/env bash
# Closes open PRs and resets staging to main. Never touches main.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
for n in $(demo/bin/gh pr list --repo jeliyo/path-to-prod --state open --json number --jq '.[].number'); do
  demo/bin/gh pr close "$n" --repo jeliyo/path-to-prod --comment "demo reset" --delete-branch=false
done
git fetch -q origin
git push --force origin origin/main:refs/heads/staging
git checkout -q staging 2>/dev/null && git reset -q --hard origin/main || true
echo "reset: staging now matches main"
