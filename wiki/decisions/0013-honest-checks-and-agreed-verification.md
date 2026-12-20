# ADR 0013: Honest checks and agreed verification

## Status

Accepted (2026-12-20). Amends [ADR 0012](0012-lean-intent-first-instructions.md) (what Needs-alignment work agrees before executing).

## Context

A comparison of `templates/` with [Rethinking Claude Code best practices](../records/research/20261220-claude-code-best-practices.md) found the templates already aligned on steering, stop criteria, fresh review, and compaction. Two gaps remained: nothing told a builder not to make a failing check pass by loosening the test, and Needs-alignment work agreed the outcome and plan but not how the outcome would be proven. The article closes both with environment controls (edit deny rules on test files, acceptance tests reviewed before any code).

## Decision

- **Honest checks:** `build` says a failing check is fixed in the deliverable, and a test is weakened, skipped, or removed only when it is wrong or the contract changed, reported with its reason. `review` treats such a change without a reason the brief supports as a finding.
- **Agreed verification:** the Needs-alignment route agrees the outcome, the checks that will prove it, and the plan with the user before executing. `spec-builder` already did this through acceptance scenarios; the rule now covers alignment without a spec.
- **Intent here, enforcement in the environment:** the templates state workflow intent only. Permissions, deny rules, sandboxing, hooks, CI, and branch protection stay out of the templates and the README; they belong to each user's environment and differ per host.

## Rationale

- When nobody reviews every change, the checks are what holds the result; a check edited until it passes proves nothing.
- Checks agreed before the work cannot be fitted to the result afterwards.
- Environment controls are host-specific, and prose rules that imitate them would add the virtual restrictions the templates avoid.

## Rejected

- Trimming the boot policy's Working Defaults (`Asked-only`, `Surgical edits`) as fixes for old model behavior: the templates serve several hosts and model families, and no measurement supports it yet. The article's `/doctor prompt-audit` could supply one for Claude models.
