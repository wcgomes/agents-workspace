# Finding resolution and convergence

For the session that owns the work and receives review findings.

## Hard limits

- **Cap:** three review rounds per scope. At the cap, stop dispatching and adjudicate (below).
- **Churn:** if reverting an earlier fix would resolve a new finding, stop and decide which outcome the contract requires; if neither does, ask the user.
- **New reviewers per review point;** re-review goes back to the reviewer that raised the findings. The builder never reviews its own work while subagents are available; without them, see [Convergence](#convergence).

## Before acting

Confirm each finding against the work. Re-grade severity only with evidence (a file, check output, or contract clause) that the reviewer could check.

## Resolution

Every finding gets exactly one:

- **fix:** send the open findings, verbatim, to whoever built the scope; it fixes, re-runs the covering checks, and reports them.
- **contest:** cite checkable evidence; the next round's reviewer sees the contest with the settled list.
- **escalate:** only when knowledge the reviewer cannot have would change the finding; ask the user.
- **accept:** non-blocking `minor` only, with a one-line reason.
- **decline:** `nit` only, with a one-line reason.

Acceptance never waives done criteria, requirements, or required verification.

## Re-review

- Re-review only fixes to `blocker` or `major` findings; confirm `minor` and `nit` fixes with the covering checks.
- Send it to the reviewer that raised the findings, limited to the fix: the open findings, the fix's diff or changed files, and the settled list. If the host cannot continue that reviewer, start a new one with the same inputs plus the original brief.
- Record its out-of-scope notes for the final review, not this loop.
- Before dispatching it, confirm the fix report lists the covering checks, commands, and results.

## Convergence

- Keep a **settled list** across rounds: fixed and confirmed, contest accepted, user-decided, accepted `minor`, or declined `nit`. Do not relitigate settled items unless later changes or new evidence invalidate them.
- A **clean round** has no unsettled `blocker` or `major` and no reviewer return counted as `not run`.
- One clean round converges the scope. Fixes to `minor` or `nit` after convergence need no new round unless they touch a `blocker` or `major` scope.
- A missing, timed-out, empty, or malformed reviewer return counts as `not run`, never as zero findings: retry once, then report the gap.
- Without subagents, the main session's separate review pass is a round and can converge; its independent review `not run` is a delivery label, not an open round.

## At the cap

Adjudicate each open finding and record a ruling (decision, reason, cost if wrong):

- **Reviewer wrong or contestable:** record why the work stands.
- **Real, nothing depends on it:** record it as a known open issue for delivery.
- **Real and load-bearing** (later work builds on it, or it shows the plan is wrong): decide the smallest change that unblocks dependents; if every option is a guess, stop and ask the user.

Report every ruling and open finding at delivery.
