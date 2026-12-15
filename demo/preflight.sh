#!/usr/bin/env bash
# Usage: demo/preflight.sh <staging-url> <prod-url>
set -uo pipefail
STAGING="${1:?usage: demo/preflight.sh <staging-url> <prod-url>}"
PROD="${2:?usage: demo/preflight.sh <staging-url> <prod-url>}"
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
cd "$ROOT"
fail=0
check() { if eval "$2" >/dev/null 2>&1; then echo "PASS  $1"; else echo "FAIL  $1"; fail=1; fi; }

check "staging /healthz 200" "[[ \$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 '$STAGING/healthz') == 200 ]]"
check "prod /healthz 200"    "[[ \$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 '$PROD/healthz') == 200 ]]"
if demo/bin/mint-token >/dev/null 2>&1; then echo "PASS  token ok"; else echo "FAIL  token"; fail=1; fi
check "no open PRs" "[[ \$(demo/bin/gh pr list --repo jeliyo/path-to-prod --state open --json number --jq length) == 0 ]]"
git fetch -q origin 2>/dev/null
check "only main branch on origin" "[[ \$(git ls-remote --heads origin | wc -l | tr -d ' ') == 1 ]]"
exit $fail
