#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
fail=0
has(){ grep -Fq -- "report-task" "$ROOT/skills/$1/SKILL.md" || { echo "[FAIL] $1 not reframed to report-task"; fail=1; }; }
fenced(){ grep -Fq -- "riso-tech:orchestrator-split START" "$ROOT/skills/$1/SKILL.md" || { echo "[FAIL] $1 edit not fenced"; fail=1; }; }
for s in executing-plans verification-before-completion receiving-code-review; do has "$s"; fenced "$s"; done
[ "$fail" -eq 0 ] && echo "PASS test-worker-reframes"
exit $fail
