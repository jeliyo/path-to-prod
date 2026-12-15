#!/usr/bin/env bash
# Closes open PRs (their previews tear down) and deletes every branch except main. Never touches main.
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
for n in $(demo/bin/gh pr list --repo jeliyo/path-to-prod --state open --json number --jq '.[].number'); do
  demo/bin/gh pr close "$n" --repo jeliyo/path-to-prod --comment "demo reset"
done
git fetch -q --prune origin
for b in $(git ls-remote --heads origin | awk '{print $2}' | sed 's#refs/heads/##' | grep -vx main); do
  git push -q origin --delete "$b"
done
git checkout -q main && git reset -q --hard origin/main
echo "reset: no open PRs, only main remains"
