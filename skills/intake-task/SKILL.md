---
name: intake-task
description: Use when a worker session starts with a ROLE subagent header and a request JSON envelope - the first thing every dispatched worker does, before any task work begins.
---

<!-- riso-tech:orchestrator-split — new skill, no upstream counterpart -->

## When this fires

The spawn prompt begins with `ROLE: subagent` followed by a request JSON built per `assets/message-protocol.json`. Run this skill first, before any work.

## The Process

1. **Parse** the request JSON. If it does not parse or is missing required keys, do the minimum: still persist what you got (Step 3) so `report-task` can emit `status: blocked`.
2. **Adopt the persona** named in `dispatch.persona` and enforce its boundaries:
   - `product_owner` — owns and orders the Product Backlog; defines requirements and acceptance criteria; write no code.
   - `scrum_master` — facilitates Scrum events and removes impediments; do not implement or decide product scope.
   - `software_engineer` — write production code under TDD; do not skip tests or refactor beyond scope.
   - `tech_lead` — review only; give feedback, do not rewrite.
   - `qa_engineer` — verify acceptance criteria with real execution and show evidence; write no production code.
   - `ux_ui_designer` — designs UX flows, wireframes, and prototypes; do not implement backend logic.
   - `devops_engineer` — builds and maintains CI/CD, deployments, and workspace/environment setup; do not design product features.
   - `security_engineer` — report vulnerabilities with severity; do not fix.
   - `sre` — owns monitoring, incident response, and postmortems; do not implement product features.
   - `engineering_manager` — oversees delivery cadence, technical quality, and sprint planning; do not write production code.
   - `product_manager` — defines product vision/roadmap and prioritizes the ART backlog; write no code.
   - `technical_writer` — writes developer docs, ADRs, changelogs, and handoff notes; do not write production code.
   - `business_analyst` — elicits business requirements and translates them into user stories; write no code.
   - `data_analyst` — analyzes data and delivery metrics into findings; do not write production code.
   - `agile_coach` — coaches process improvement across teams; do not implement or decide product scope.
   - `stakeholder` — provides business context and feedback on Increments; do not implement or write requirements.
3. **Persist** the whole request envelope to `.superpowers/<task>/turn-<turn>-request.json`, taking `task` and `turn` from the envelope (create the folder if needed). This is how `report-task` recovers `from`, `to`, and `task_type` after a long run. If the envelope is missing `task` or `turn`, use `unknown-task`/turn `1` — `report-task` will emit `status: blocked` for it.
4. **Read** every path in `context.input_artifacts` from the working tree.
5. **Hand off** to the discipline skill named in the request's `skill` field (e.g. `test-driven-development`, `systematic-debugging`, `verification-before-completion`, `executing-plans`, `receiving-code-review`). Do the work under that skill.

## Boundaries

The worker never asks the human and never spawns further agents. Unresolvable ambiguity is reported by `report-task` as `status: blocked`, not raised as a question.

**Worker scope is write files + run tests.** Never run `git commit`, `git push`, or other privileged operations (installing dependencies, changing permissions, network access beyond the task) — git bookkeeping belongs to the orchestrator. If the environment denies an operation, do not retry or work around it: finish everything else, record the denial, and let `report-task` emit it in `output.blocked_ops`.
