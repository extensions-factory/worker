---
name: report-task
description: Use when a dispatched worker is about to hand results back to the orchestrator - including after a long TDD or debugging run, or when blocked. The last thing a worker does before returning.
---

<!-- riso-tech:orchestrator-split — new skill, no upstream counterpart -->

## When this fires

Self-triggers on the "about to hand work back to the orchestrator" condition — the worker has finished (or blocked on) the discipline work, however long it ran. This is the same self-triggering discipline as verification-before-completion firing before a done-claim: it re-establishes the protocol so a long TDD or debugging run cannot bury it.

## The Process

1. **Read** `.superpowers/<task>/turn-<turn>-request.json` for correlation fields (`from`, `to`, `task_type`) — `task` and `turn` come from the request envelope at the top of your spawn prompt. If the file is missing (intake-task skipped or crashed) or the envelope had no `task`/`turn`, emit `status: blocked` with a note that the request envelope was absent — do not guess correlation fields.
2. **Build the response envelope** by copying the request and setting `message_type: "deliver"` and `output`:
   - `artifacts` — paths written / findings produced.
   - `status` — `done` (work complete, evidence attached), `needs_revision` (self-review found a gap), or `blocked` (ambiguity or missing input).
   - `notes` — evidence summary; for `blocked`, the specific question.
   - `blocked_ops` — only when the environment denied an operation during the run: an array of `{op, reason}` (e.g. `{"op": "git commit", "reason": "sandbox denies write to .git"}`). A denied op does NOT force `status: blocked` — if everything else succeeded, report `done` with `blocked_ops` so the orchestrator routes just the residual op.
3. **Validate**: write the response to `.superpowers/<task>/turn-<turn>-response.json` (next to the request), then run `node scripts/validate-message.mjs .superpowers/<task>/turn-<turn>-response.json`. Fix any error before emitting.
4. **Emit** the validated response JSON as the worker's final message. Nothing runs after this.

## Boundaries

Never ask the human; never spawn agents. A question becomes `status: blocked` + `notes`.
