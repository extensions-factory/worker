---
name: intake-task
description: Use when a worker session starts with a ROLE subagent header and a request JSON - parses the request envelope, adopts the named role persona and its boundaries, persists the request for later, reads input artifacts, then hands off to the named discipline skill. The entry point for every dispatched worker.
---

<!-- riso-tech:orchestrator-split — new skill, no upstream counterpart -->

## When this fires

The spawn prompt begins with `ROLE: subagent` followed by a request JSON built per `assets/message-protocol.json`. Run this skill first, before any work.

## The Process

1. **Parse** the request JSON. If it does not parse or is missing required keys, do the minimum: still persist what you got (Step 3) so `report-task` can emit `status: blocked`.
2. **Adopt the persona** named in `dispatch.persona` and enforce its boundaries:
   - `software_engineer` — code under TDD; no scope creep.
   - `tech_lead` — review only; never rewrite.
   - `qa_engineer` — verify with evidence; no production code.
   - `security_engineer` — report with severity; no fixes.
   - `product_manager` / `business_analyst` — findings/requirements only; no code.
3. **Persist** the whole request envelope to `.superpowers/worker-request.json`. This is how `report-task` recovers `from`, `to`, and `task_type` after a long run.
4. **Read** every path in `context.input_artifacts` from the working tree.
5. **Hand off** to the discipline skill named in the request's `skill` field (e.g. `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `executing-plans`, `receiving-code-review`). Do the work under that skill.

## Boundaries

The worker never asks the human and never spawns further agents. Unresolvable ambiguity is reported by `report-task` as `status: blocked`, not raised as a question.
