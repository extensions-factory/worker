#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "$0")/../.." && pwd)"
expected="executing-plans intake-task receiving-code-review report-task systematic-debugging test-driven-development using-superpowers verification-before-completion"
actual="$(cd "$ROOT/skills" && ls -d */ | sed 's#/##' | sort | tr '\n' ' ' | sed 's/ $//')"
exp_sorted="$(echo "$expected" | tr ' ' '\n' | sort | tr '\n' ' ' | sed 's/ $//')"
if [ "$actual" = "$exp_sorted" ]; then echo "PASS worker skill set"; else
  echo "[FAIL] worker skills mismatch"; echo "  expected: $exp_sorted"; echo "  actual:   $actual"; exit 1; fi
