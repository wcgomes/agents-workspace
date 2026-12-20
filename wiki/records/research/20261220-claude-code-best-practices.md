# Claude Code Best Practices Article: Fit With the Templates

[Rethinking Claude Code best practices](https://claude.dev/blog/rethinking-claude-code-best-practices/) (Lydia Hallie, 2026-12-16), read on 2026-12-20 through a fetch summary, not the full text; check the wording before quoting it. Informs [ADR 0013](../../decisions/0013-honest-checks-and-agreed-verification.md).

Thesis: with models that run for hours, practice moves from how you prompt to how you set up the environment; what the human used to do passes to the model, the harness, or the environment.

| Article | Templates |
|---|---|
| Drop all-caps emphasis and step-by-step procedures; explain why a rule exists; keep only what the code does not show | Already there: [ADR 0012](../../decisions/0012-lean-intent-first-instructions.md), [ADR 0009](../../decisions/0009-skill-free-wiki-reading.md) |
| Stop test: "if this goes wrong once, can you take it back?" | Already there: the boot policy's Autonomy stops |
| A fresh reviewer that did not write the code; cap nits to avoid review loops | Already there: independent review at delivery, round limits |
| Instructions can vanish after compaction | Already there: ledger and report file win over memory |
| Effort through the setting, not "think hard" | Already there: explicit model and effort per dispatch |
| A coordinator states what done means and what is off limits | Already there: `Done criteria:` and `Constraints:` in the handoff |
| Acceptance tests written and reviewed before code | Adopted as intent: ADR 0013, agreed verification |
| Test files protected from edits | Adopted as intent: ADR 0013, honest checks |
| Auto mode, deny rules, sandbox, cloud sessions, Stop hooks, CODEOWNERS, branch protection | Out of scope: environment configuration |
| Remove fixes for old model mistakes; rerun `/doctor prompt-audit` per model | Open: not measured for the Working Defaults |

The article's coordinator with one thread per subtask covers independent tasks in parallel; it does not argue against executing directly within one task.
