---
name: orchestrate
description: "Use in the main session before the first delegation of a task (to a builder, reviewer, or researcher subagent) and before executing, continuing, or resuming a plan with several tasks: when and how to delegate, handoff format, subagent model and effort routing, review dispatch, the work ledger, integrating returns, evidence, and the final synthesis. Not for single-task work done entirely in the main session, and never in a delegated subagent session."
---

# Orchestrate

## Hard rules

1. **Explicit routing:** every dispatch sets model and effort under [Routing](#routing). An omitted model inherits the main session's model.
2. **No shared writers:** parallel scopes never share files. Parallel writers in one workspace need host isolation (such as worktrees) or sequential edits.
3. **Readiness:** if the `Contract ref:` artifact, or the instructions that govern it, defines a pre-execution readiness check, run it and pass it before implementation; rerun after material contract changes.
4. **Ledger for plans:** before the first task of a plan with several tasks or subagents, create or read the work ledger. After compaction, trust the ledger and version-control history over memory; never redo work recorded as complete.
5. **Delegated sessions never use this skill.** A subagent executes its scope directly.

## When to delegate

Delegate only under the boot policy's execute-directly criteria.

### Splitting

- **Split by context, not specialty.** One agent owns a part end to end (implementation, tests, docs) and returns a short summary. Steps that wait on each other's results stay with one agent; cut only at a stable point (checks pass, part done, committed).
- **One subagent, one scope.** A new scope gets a new subagent. Fix rounds for a scope go back to its builder.
- **Outgrown work.** If work you are doing outgrows its estimate, stop at a stable point, record progress, and delegate the rest.

## Profiles

| Profile | Use for |
|---|---|
| `builder` | Changing the deliverable within one scope |
| `reviewer` | Checking someone else's work; read-only except running checks |
| `researcher` | Factual questions answered read-only with citations, no recommendations |

If the host offers no such profile, use a general-purpose subagent with the same `Role:`, and restate the role's limits in `Constraints:` (for `builder`: change only in-scope files; for `reviewer` and `researcher`: do not edit files; for all: do not start subagents, and use the boot policy's subagent return shape).

## Handoff

Exact labels in this order; omit optional ones when empty. Read [references/handoff-example.md](references/handoff-example.md) for the first one.

```
Session type: DELEGATED
Role: builder | reviewer | researcher
Task: <what to do and why>
Scope: <what is in and out>
Done criteria: <measurable acceptance, including checks to run>
Constraints: <task-specific rules; report file path when the scope is long>
Context: <optional: task-critical facts, paths, decisions>
Contract ref: <optional: artifact that governs the task>
```

- Pass paths, never pasted diffs, files, or accumulated history. Include interfaces and decisions from earlier work, and the wiki pages, that the scope needs.
- Name a report file in `Constraints:` for long scopes.
- **Researcher:** ask factual questions; omit the goal when it could bias the answer.
- **Reviewer:** give only the deliverable or diff path, scope, done criteria, constraints, contract ref, readable paths, lenses to apply (see [Review dispatch](#review-dispatch)), and the settled list on re-review; never the builder's reasoning.

## Review dispatch

A lens applies when the change touches its area:

| Lens | Area |
|---|---|
| `security` | authentication, permissions, secrets, external input |
| `data` | schema, migration, integrity, concurrent writes |
| `performance` | hot paths, data volume, I/O, or a performance requirement |
| `verification` | behavior that can be observed by running it |
| `experience` | a user-facing interface |
| `spec-readiness` | a spec or plan before implementation |

- **Default:** one reviewer does the general review plus at most two lenses.
- **Split:** when three or more lenses apply, or one lens covers the change's main risk (the change exists for that area, such as authentication for `security`), dispatch in parallel one **lens-only** reviewer per split lens, plus one reviewer for the general review and any remaining lenses (at most two).
- **One round:** parallel reviewers form one round. Merge their reports, drop duplicates, and confirm each finding before any fix. A reviewer counted as `not run` keeps the round open.
- **Re-review:** each `blocker` or `major` fix goes back to the reviewer that raised it, limited to the fix; if the host cannot continue that reviewer, one new reviewer with only those findings' lenses.

## Routing

Profiles carry no model or effort. Never change your own model. If the tool cannot set them, leave them unchanged and note it.

| Tier | Use for |
|---|---|
| light | search/locate, read and summarize, extraction, running tests and triaging logs, already-specified mechanical edits |
| standard | default: implementation, writing tests, review, debugging |
| deep | design decisions with a high, hard-to-reverse cost of error: public contract, data migration, security design, concurrency design |

Models (light / standard / deep) by the main session's family: Claude → Haiku / Sonnet / Opus; OpenAI → Luna / Terra / Sol; Gemini → Hydrogen / Neon / Carbon; other → keep current. Unless the user asks, no provider switch, tier above deep, or fast/pro variant.

- **Selection:** when in doubt, standard. Light only when done criteria are mechanically verifiable and no implementation decisions remain. Deep only when the task meets a deep criterion (name it in the handoff), on escalation, when the user asks, or to review deep work.
- **Effort:** `medium` by default; `low` for search/locate only; `high` for reviews and for hard or high-impact implementation whose design is already decided (shared libs, cross-app changes, critical flows), with the reason in the handoff.
- **Overrides:** user in chat > a `## Model routing` section in the project's or user's instruction file, outside the managed block (counts as the user asking; project wins) > these defaults; unspecified parts fall back. Offer once to record a lasting chat override there.
- **Retry** on failure or `BLOCKED`: if the handoff lacked context, fix it and retry on the same model and effort. Otherwise raise effort (max `high`) if it was close; move up one tier if it misread or effort is already `high` (at deep, raise effort). At deep with `high`, stop and report `BLOCKED`.
- **Review** at the work's routing tier or above, never light; work the main session did is classified like a dispatch, standard unless it meets a deep criterion.

## Plans with several tasks

Use the plan's executor marks when present; otherwise mark each task from what you already know, without further reading:

| Signal | Executor |
|---|---|
| Files and decisions already known, localized change, depends on this conversation | main |
| Broad reading or open-ended investigation needed first | researcher, then decide |
| Several phases, many files, or long output, and self-contained | builder |
| Parts with no shared files or open decisions | builders in parallel |

- Group dependent steps into one task; batch small same-kind edits into one task.
- Plan one review at delivery. Add an earlier review point only where the boot policy's cost test holds, and name the reason in the ledger; never one per task.
- Dispatch independent scopes in parallel; sequence only real output dependencies.
- Compare total cost (context, coordination, execution, verification, rework), not one step's cost.

### Ledger

Keep `.agents/work/<task-slug>/ledger.md` in the project; in a git repository, exclude it locally through `.git/info/exclude`, never through a tracked file. First line: `# Ledger — <plan or request>`. Record the plan and spec paths; per task its executor, status, commits or changed files, and checks; rulings as `Ruling: <decision> — <reason> — <cost if wrong>`; and open findings. Report files for long scopes live in the same folder, named after the task.

## Integrate

For each return, check status and evidence: scope fit, done criteria with reported checks, no nested delegation, no silent scope growth. Verify claims the next step depends on against the files or results. Resolve conflicts between parallel outputs. Update the ledger when there is one. A missing, timed-out, empty, or malformed return counts as `not run`: retry once, then report the gap.

| Status | Action |
|---|---|
| `DONE` | Gate-check; review if at a review point |
| `DONE_WITH_CONCERNS` | Read concerns first; send the remainder to a new builder or decide it |
| `NEEDS_CONTEXT` | Re-dispatch with the missing information |
| `BLOCKED` | Add context, split the task, or raise effort or tier under [Routing](#routing) |

**Stuck:** two consecutive dispatches of a scope return `NEEDS_CONTEXT` or `BLOCKED` with no new deliverable, check result, or settled finding, or the retry ladder ends. Stop redispatching; decompose differently, record a ruling, or ask the user when every path is a guess.

## Evidence

Per criterion, record evidence as `complete`, `partial`, `blocked`, or `N/A` (no criterion needs it); explain every gap. Missing required verification blocks the affected conclusion; rerun affected checks after changes.

## Final synthesis

- Status: `DONE` if all criteria are met; `DONE_WITH_CONCERNS` for non-blocking gaps; `NEEDS_CONTEXT` if specific information or access can unblock; `BLOCKED` otherwise.
- What changed and checks with observed results.
- Every ruling, each with its cost if wrong.
- Gaps, causes, and remaining concerns.
- One trace line: `executors: main|builder×N|researcher×N; contract: none|<ref>; review: <points>|not run; wiki: <Learn result>`.
