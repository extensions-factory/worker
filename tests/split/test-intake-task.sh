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
for role in product_owner scrum_master software_engineer tech_lead qa_engineer ux_ui_designer devops_engineer security_engineer sre engineering_manager product_manager technical_writer business_analyst data_analyst agile_coach stakeholder; do
  grep -Fq -- "\`$role\`" "$SKILL" || { echo "[FAIL] intake-task missing persona: $role"; fail=1; }
done
persona_count=$(grep -cE '^   - `[a-z_]+`' "$SKILL" || true)
[ "$persona_count" -eq 16 ] || { echo "[FAIL] expected 16 persona lines, got $persona_count"; fail=1; }
[ "$fail" -eq 0 ] && echo "PASS test-intake-task"
exit $fail
