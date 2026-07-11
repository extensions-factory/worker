---
name: report-task
description: Use when a worker is about to hand results back to the orchestrator - fires even after a long discipline-skill run, reads the persisted request, and emits the response envelope so the protocol is never forgotten. The counterpart to intake-task; the last thing a worker does.
---

<!-- riso-tech:orchestrator-split — new skill, no upstream counterpart -->

## When this fires

Self-triggers on the "about to hand work back to the orchestrator" condition — the worker has finished (or blocked on) the discipline work, however long it ran. This is the same self-triggering discipline as verification-before-completion firing before a done-claim: it re-establishes the protocol so a long TDD or debugging run cannot bury it.

## The Process

1. **Read** `.superpowers/worker-request.json` for correlation fields (`from`, `to`, `task_type`). If the file is missing (intake-task skipped or crashed), emit `status: blocked` with a note that the request envelope was absent — do not guess correlation fields.
2. **Build the response envelope** by copying the request and setting `message_type: "deliver"` and `output`:
   - `artifacts` — paths written / findings produced.
   - `status` — `done` (work complete, evidence attached), `needs_revision` (self-review found a gap), or `blocked` (ambiguity or missing input).
   - `notes` — evidence summary; for `blocked`, the specific question.
3. **Validate**: write the response to `.superpowers/worker-response.json`, then run `node scripts/validate-message.mjs .superpowers/worker-response.json`. Fix any error before emitting.
4. **Emit** the validated response JSON as the worker's final message. Nothing runs after this.

## Boundaries

Never ask the human; never spawn agents. A question becomes `status: blocked` + `notes`.
