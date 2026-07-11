#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
SKILL="$ROOT/skills/intake-task/SKILL.md"
fail=0
check(){ grep -Fq -- "$2" "$1" || { echo "[FAIL] missing: $2"; fail=1; }; }
test -f "$SKILL" || { echo "[FAIL] no intake-task/SKILL.md"; exit 1; }
check "$SKILL" "name: intake-task"
check "$SKILL" "ROLE: subagent"
check "$SKILL" ".superpowers/worker-request.json"
check "$SKILL" "context.input_artifacts"
check "$SKILL" "never asks the human"
check "$SKILL" "riso-tech:orchestrator-split"
[ "$fail" -eq 0 ] && echo "PASS test-intake-task"
exit $fail
