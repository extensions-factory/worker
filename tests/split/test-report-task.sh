#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SKILL="$ROOT/skills/report-task/SKILL.md"
fail=0
check(){ grep -Fq -- "$2" "$1" || { echo "[FAIL] missing: $2"; fail=1; }; }
test -f "$SKILL" || { echo "[FAIL] no report-task/SKILL.md"; exit 1; }
check "$SKILL" "name: report-task"
check "$SKILL" "about to hand"          # self-trigger phrasing
check "$SKILL" ".superpowers/worker-request.json"
check "$SKILL" "validate-message.mjs"
check "$SKILL" "status: blocked"
check "$SKILL" "riso-tech:orchestrator-split"
[ "$fail" -eq 0 ] && echo "PASS test-report-task"
exit $fail
