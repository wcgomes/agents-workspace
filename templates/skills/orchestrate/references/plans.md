# Plans with several tasks

Read before executing, continuing, or resuming a plan with several tasks or subagents.

Use the plan's executor, tier, and effort marks when present (a legacy `deep` tier reads as `standard` with `effort: raised`); otherwise mark each task from what you already know, without further reading:

| Signal | Executor |
|---|---|
| Files and decisions already known, localized change, depends on this conversation | main |
| Broad reading or open-ended investigation needed first | researcher, then decide |
| Several phases, many files, or long output, and self-contained | builder (a cheaper tier adds weight; see [When to delegate](../SKILL.md#when-to-delegate)) |
| Parts with no shared files or open decisions | builders in parallel, under the skill's hard rule 2 |

- Group dependent steps into one task; batch small same-kind edits into one task.
- Plan one review at delivery. Add an earlier review point only where the boot policy's cost test holds, and name the reason in the ledger; never one per task.
- Dispatch independent scopes in parallel; sequence only real output dependencies.

## Ledger

Keep `.agents/work/<task-slug>/ledger.md` in the project; in a git repository, exclude it locally through `.git/info/exclude`, never through a tracked file. First line: `# Ledger — <plan or request>`. Record the plan and spec paths; per task its executor, status, commits or changed files, and checks; rulings as `Ruling: <decision> — <reason> — <cost if wrong>`; and open findings. Report files for long scopes live in the same folder, named after the task.

## Evidence

Per criterion, record evidence as `complete`, `partial`, `blocked`, or `N/A` (no criterion needs it); explain every gap. Missing required verification blocks the affected conclusion; rerun affected checks after changes.

## Final synthesis

- Status: `DONE` if all criteria are met; `DONE_WITH_CONCERNS` for non-blocking gaps; `NEEDS_CONTEXT` if specific information or access can unblock; `BLOCKED` otherwise.
- What changed and checks with observed results.
- Every ruling, each with its cost if wrong.
- Gaps, causes, and remaining concerns.
