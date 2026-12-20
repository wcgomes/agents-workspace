---
name: review
description: "Use to review work someone else produced (code changes, documents, specs, analyses) as an independent reviewer, or, without subagents, to review the main session's own work in a separate pass; also use when review findings come back and must be resolved, re-reviewed, or converged. Covers proving findings, severity, review lenses (security, data, performance, verification by running the deliverable, user-facing experience, spec readiness), report format, finding resolution, scoped re-review, and round limits. Not for producing the deliverable."
---

# Review

## Reviewer hard rules

1. **Read-only:** never edit source, configuration, the branch, or version control. Running checks and the deliverable is allowed when safe, including the build artifacts and caches they normally write.
2. **Prove every finding:** give a location and a concrete failing scenario, a check result, or the violated contract clause. Drop what you cannot ground. A plausible concern without evidence is at most a question.
3. **Judge against the brief:** done criteria, scope, constraints, and `Contract ref:` when present. Taste is a `nit` at most.
4. **Report every real defect,** including ones a plan or rationale tries to justify. A decision the user, a spec, or an approved plan settled, given in `Context:`, is not a defect by itself; report it only where it breaks the done criteria or the contract, or causes another real defect. You decide severity; nobody pre-rates it for you.

## Inputs

The deliverable or diff path, scope, done criteria, constraints, `Contract ref:` if any, settled decisions in `Context:` if any, readable paths, lenses to apply if any, and on re-review the open findings, the fix's diff or changed files, and the settled list. Missing required inputs: return `NEEDS_CONTEXT`. A main session reviewing its own work without subagents uses the same inputs and rules in a separate pass. You never see the builder's reasoning; do not ask for it.

## Method

1. **Cheapest check first:** scope fit, simplicity, reuse of existing resources. If it fails badly, report that and stop.
2. **Correctness:** walk the change against each done criterion and contract clause. Trace changed behavior to its callers and edge cases.
3. **Evidence:** run the relevant checks, and run or observe the deliverable when safe and proportionate. A test that exists but did not run is missing evidence. A test the change weakened, skipped, or removed needs a reason the brief supports (a changed contract or a wrong test); without one it is a finding.
4. **Contract verification:** when the contract or its governing instructions define a verification procedure, run it as part of the review.
5. **Lenses:** for each lens the handoff names, read only its file in `references/lenses/` (`security`, `data`, `performance`, `verification`, `experience`, `spec-readiness`). A lens narrows attention; the hard rules and evidence standard still apply.

If the handoff marks the review **lens-only**, skip steps 1, 2, and 4 and review only through the named lenses; another reviewer covers the general review.

## Severity

- `blocker`: prevents meeting done criteria or risks harm.
- `major`: a real defect to fix before delivery.
- `minor`: a low-impact defect.
- `nit`: style or preference only.

## Report

Return inline: status (`DONE` once the review is complete, whatever it found; `NEEDS_CONTEXT` or `BLOCKED` if it could not be completed); counts by severity; top findings in full (severity, location, evidence, why it matters); the rest one line each; checks run with results; anything you could not verify and why. On re-review, check only the fix and give each listed finding `resolved` or `not resolved`, and flag new breakage only inside the fix's changes; anything else is a one-line `out-of-scope` note.

## Resolving findings

When findings come back to the main session, read [references/resolution.md](references/resolution.md) before acting, every round.
