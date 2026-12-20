---
name: build
description: "Use before producing or changing a non-trivial deliverable (code, tests, documents, analyses, configuration), whether working directly or as a delegated builder: read the governing plan, reproduce defects, work in verifiable steps, keep context lean, stop at stable points when work outgrows its estimate, and report checks and gaps. Also use to resume interrupted build work. Not for reviewing someone else's work."
---

# Build

Rules that stop or bound the work come first; follow them even after context compaction.

## Hard rules

1. **Scope:** change only what the task or handoff scopes. Record an unsettled choice that does not change the outcome as a ruling (decision, reason, cost if wrong); for one that does, ask, or return `NEEDS_CONTEXT` when you were handed the scope. Never widen scope silently.
2. **Stable-point stop:** when work outgrows its estimate (the next phase is large, reading far exceeds the plan, or two hypotheses failed), stop at a stable point: checks pass or the part is done, and progress is recorded. Then hand the rest on, or return it as `DONE_WITH_CONCERNS` or `BLOCKED` with what remains when you were handed the scope.
3. **Evidence:** "done" needs the checks run and their results. Writing a test is not evidence that it ran.

## Start or resume

- Read the task, done criteria, and any `Contract ref:` or plan. A plan that names a spec argues from it; the spec wins conflicts.
- When resuming or after compaction, read the report file, the ledger, and version-control history first, and trust them over memory. Never redo work they record as complete.

## Work

- **Defects:** reproduce first, find the cause, then fix. Add a check that would have caught it when proportionate.
- **Small verified steps:** change, then run the narrowest relevant check, then continue. When the contract is known, write or update the test first and watch it fail.
- **Honest checks:** when a check fails, fix the deliverable, not the check. Weaken, skip, or remove a test only when the test is wrong or the contract changed, and report each one with its reason; a check edited until it passes proves nothing.
- **Full verification before done:** run the project's relevant suite and checks, not only the new test, unless the handoff limits checks to its scope. Report every failure by name, including pre-existing ones.
- **Observable behavior:** when safe and proportionate, run or observe the deliverable in use; cover the normal path, relevant edge cases, and controls for identified critical risks.
- **Pass paths:** never paste large diffs or files into messages or reports.
- **Long scopes:** after each stage, append progress, decisions, checks, and what remains to the report file when one is named. Make version-control commits at stable points only when the task allows commits.

## Report

- Status: `DONE`, `DONE_WITH_CONCERNS`, `NEEDS_CONTEXT`, or `BLOCKED`.
- Summary of what changed, at most ~10 bullets.
- Checks run, each with its result; anything not run and why.
- Files touched.
- Rulings made and open concerns.
