---
name: orchestrate
description: "Use in the main session before the first delegation of a task (to a builder, reviewer, or researcher subagent) and before executing, continuing, or resuming a plan with several tasks: when and how to delegate, handoff format, subagent model and effort routing, review dispatch, integrating returns, and, for multi-task plans, the work ledger, evidence, and the final synthesis. Not for single-task work done entirely in the main session, and never in a delegated subagent session."
---

# Orchestrate

## Hard rules

1. **Explicit routing:** every dispatch sets model and effort, where the host allows, under [Routing](#routing). An omitted model inherits the main session's model.
2. **No shared writers:** parallel scopes never share files. Parallel writers may share a working copy (a checkout folder of the project) when each one runs only its scope's checks, commits nothing, and runs no copy-wide writes (installs, formatters, code generation, builds); state these limits in each handoff's `Constraints:`, and run the full suite yourself after all return. A subagent that runs a suite or build in that copy waits until the writers return. Otherwise give each one a separate working copy (such as a git worktree) or run them one after another; say which in each handoff's `Constraints:`. Once a separate copy's changes are merged, remove it unless the host already did; ask the user before removing one whose changes were not merged, and report any you keep.
3. **Readiness:** if the `Contract ref:` artifact, or the instructions that govern it, defines a pre-execution readiness check, run it and pass it before implementation; rerun after material contract changes.
4. **Ledger for plans:** before the first task of a plan with several tasks or subagents, create or read the work ledger ([references/plans.md](references/plans.md#ledger)). After compaction, trust the ledger and version-control history over memory; never redo work recorded as complete.
5. **Delegated sessions never use this skill.** A subagent executes its scope directly.

## When to delegate

Delegate only under the boot policy's delegation criteria (Execute directly by default). Keep in the main session work that depends on this conversation, needs back-and-forth with the user, has phases that lean on this conversation's context (a change you plan, implement, and test here), takes a few tool calls, or leaves the user waiting on a quick turn. Compare total cost (context, coordination, execution, verification, rework), not one step's cost. The main gain is a focused main context: reading, investigation, and long output kept out of it keep your planning and integration precise and compaction rare.

**Cost:** a [Routing](#routing) tier that maps, after overrides, to a cheaper model than yours adds weight to delegating work that already meets a criterion; it is never a reason alone, and counts only when the host can set the subagent's model. A tier that maps to your own or a stronger model adds no weight either way: a criterion that applies still justifies the dispatch at that tier, deep included.

| Situation | Executor |
|---|---|
| Find every use of a symbol across a large codebase | `researcher`, light, `low` |
| Run a long suite and triage many failures, returning the failing tests with cited error output | `researcher`, light |
| Rename across many files once the decision is made, reading and editing each one | `builder`, light |
| Implement a settled design across many files, with long check output | `builder`, standard |
| Investigate an unknown-cause bug that spans several components, returning the cause with cited evidence | `researcher`, deep (`builder` told not to fix, if it must add temporary instrumentation) |
| Fix a bug just diagnosed in this conversation | main |
| Edit a few files already read | main |
| Make a design decision with the user | main |

### Splitting

- **Split by context, not specialty.** One agent owns a part end to end (implementation, tests, docs) and returns a short summary. A cheaper tier takes a whole self-contained part, never writing the tests or docs for work another agent does. Steps that wait on each other's results stay with one agent; cut only at a stable point (checks pass, part done, committed).
- **Parallel parts take settled designs.** Each action carries implicit decisions, and parallel agents deciding open questions build parts that conflict. Parallel parts share no open decisions; a part with an open deep decision runs with no other part in flight, and parts that depend on that decision start once it is settled.
- **One subagent, one scope.** A new scope gets a new subagent. Fix rounds for a scope go back to its builder; if the host cannot continue it, a new builder gets the original handoff, the open findings, and the report file, if any.
- **Outgrown work.** If work you are doing outgrows its estimate, stop at a stable point, record progress, and delegate the rest.

## Profiles

| Profile | Use for |
|---|---|
| `builder` | Changing the deliverable within one scope |
| `reviewer` | Checking someone else's work; read-only except running checks |
| `researcher` | Factual questions answered read-only with citations, no recommendations; may run checks and triage failures (where the host gives it no command tool, send check runs to a `builder` told not to edit) |

If the host offers no such profile, use a general-purpose subagent with the same `Role:`, and restate the role's limits in `Constraints:` (for `builder`: change only in-scope files; for `reviewer` and `researcher`: do not edit files; for all: load the skill the boot policy's Skills section names for the role, if any, do not start subagents, and spell out the boot policy's return shape for the role).

## Handoff

Exact labels in this order; omit optional ones when empty. Read [references/handoff-example.md](references/handoff-example.md) for the first one.

```
Session type: DELEGATED
Role: builder | reviewer | researcher
Task: <what to do and why; researcher: why only when it cannot bias the answer>
Scope: <what is in and out>
Done criteria: <measurable acceptance, including checks to run>
Constraints: <task-specific rules; report file path when the scope is long>
Context: <optional: task-critical facts, paths, decisions>
Contract ref: <optional: artifact that governs the task>
```

- Pass paths, never pasted diffs, files, or accumulated history. Include interfaces and decisions from earlier work, and the wiki pages, that the scope needs.
- Name a report file in `Constraints:` for long scopes.
- **Researcher:** ask factual questions; omit the goal when it could bias the answer.
- **Reviewer:** give only the deliverable or diff path, scope, done criteria, constraints, contract ref, readable paths, lenses to apply (see [Review dispatch](#review-dispatch)), decisions settled by the user, a spec, or an approved plan, and facts, in `Context:` (never the builder's reasoning or its own rulings), and on re-review the open findings, the fix's diff or changed files, and the settled list. Lenses and the `lens-only` mark go in `Constraints:`; on re-review, `Task:` says it is a re-review and `Context:` holds the findings and settled list.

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

- **Default:** one reviewer does the general review plus at most two lenses; `verification` does not count toward the two, since the general review already runs the checks and the deliverable.
- **Split by lens:** whenever one lens covers the change's main risk (the change exists for that area, such as authentication for `security`), dispatch in parallel a **lens-only** reviewer for it; also, when more lenses remain than the general reviewer may carry, for the highest-risk ones until it carries at most two.
- **Split by part:** when the change is too large for one careful pass (such as several components, each with its own tests), give each self-contained part its own general reviewer, which carries at most two lenses for its part and reads the interfaces its part shares with the others. Lens-only reviewers still cover the whole change: the main-risk lens, plus any lens that would put a part's reviewer over two.
- **One round:** parallel reviewers form one round. Merge their reports, drop duplicates, and confirm each finding before any fix. A reviewer counted as `not run` keeps the round open.
- **Re-review:** each `blocker` or `major` fix goes back to the reviewer that raised it, limited to the fix; if the host cannot continue that reviewer, one new reviewer with the original brief, the open findings, the fix, the settled list, and only those findings' lenses.

## Routing

Profiles carry no model or effort. Never change your own model. If the tool cannot set them, leave them unchanged and note it.

| Tier | Use for |
|---|---|
| light | search/locate, read and summarize, extraction, running tests and triaging logs, already-specified mechanical edits |
| standard | default: implementation, writing tests, review, other debugging |
| deep | design decisions with a high, hard-to-reverse cost of error: public contract, data migration, security design, concurrency design; investigating a bug whose cause is unknown and spans several components (the fix, once the cause is known, is classified on its own) |

Models (light / standard / deep) by the main session's family: Claude → Haiku / Sonnet / Opus; OpenAI → Luna / Terra / Sol; Gemini → Hydrogen / Neon / Carbon; other → keep current. Unless the user asks, no provider switch, tier above deep, or fast/pro variant.

- **Selection:** when in doubt, standard. Light only when done criteria are mechanically verifiable and no implementation decisions remain. Weigh cost per completed task, not per call: a cheaper tier that likely needs a retry is not cheaper. Deep only when the task meets a deep criterion (name it in the handoff), on escalation, when the user asks, or to review deep work.
- **Effort:** `medium` by default; `low` for search/locate only; `high` for reviews and for hard or high-impact implementation whose design is already decided (shared libs, cross-app changes, critical flows), with the reason in the handoff.
- **Overrides:** user in chat > a `## Model routing` section in the project's or user's instruction file, outside the managed block (counts as the user asking; project wins) > these defaults; unspecified parts fall back. Offer once to record a lasting chat override there.
- **Retry** on failure or `BLOCKED`: if the handoff lacked context, fix it and retry on the same model and effort. Otherwise raise effort (max `high`) if it was close; move up one tier if it misread or effort is already `high` (at deep, raise effort). At deep with `high`, stop and report `BLOCKED`. If the next step would map to your own model, take the work back unless a boot-policy delegation criterion still applies; independent review always does.
- **Review** at the work's routing tier or above, never light; work the main session did is classified like a dispatch, standard unless it meets a deep criterion.

## Plans with several tasks

Before executing, continuing, or resuming a plan with several tasks or subagents, read [references/plans.md](references/plans.md): executor per task, review points, the work ledger, evidence, and the final synthesis.

## Integrate

For each return, check status and evidence: scope fit, done criteria with reported checks, no nested delegation, no silent scope growth. Verify claims the next step depends on against the files or results. Resolve conflicts between parallel outputs. Update the ledger when there is one. A missing, timed-out, empty, or malformed return counts as `not run`: retry once, then report the gap. Outside a plan, the boot policy's Deliver step is the final report.

| Status | Action |
|---|---|
| `DONE` | Gate-check; review if at a review point |
| `DONE_WITH_CONCERNS` | Read concerns first; send the remainder to a new builder or decide it |
| `NEEDS_CONTEXT` | Re-dispatch with the missing information |
| `BLOCKED` | Add context, split the task, or raise effort or tier under [Routing](#routing) |

**Stuck:** two consecutive dispatches of a scope return `NEEDS_CONTEXT` or `BLOCKED` with no new deliverable, check result, or settled finding, or the retry ladder ends. Stop redispatching; decompose differently, record a ruling, or ask the user when every path is a guess.
