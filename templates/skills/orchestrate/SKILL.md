---
name: orchestrate
description: "Use in the main session before the first delegation of a task (to a builder, reviewer, or researcher subagent) and before executing, continuing, or resuming a plan with several tasks: when and how to delegate, handoff format, subagent model and effort routing, review dispatch, integrating returns, and, for multi-task plans, the work ledger, evidence, and the final synthesis. Not for single-task work done entirely in the main session, and never in a delegated subagent session."
---

# Orchestrate

## Hard rules

1. **Explicit routing:** every dispatch sets model and effort, where the host allows, under [Routing](#routing). An omitted model inherits the main session's model.
2. **No shared writers:** parallel scopes never share files; shared state and merges cause about a third of parallel-agent failures. Give each writer a separate working copy (such as a git worktree), or let them share one only when none commits or runs copy-wide writes (installs, formatters, code generation, builds); run the full suite yourself after all return. State the choice in each handoff's `Constraints:`. Remove a separate copy once its changes are merged; ask before removing one whose changes were not.
3. **Readiness:** if the `Contract ref:` artifact, or the instructions that govern it, defines a pre-execution readiness check, run it and pass it before implementation; rerun after material contract changes.
4. **Ledger for plans:** before the first task of a plan with several tasks or subagents, create or read the work ledger ([references/plans.md](references/plans.md#ledger)). After compaction, trust the ledger and version-control history over memory; never redo work recorded as complete.

## When to delegate

Delegate only under the boot policy's delegation criteria (Execute directly by default). Keep in the main session work that depends on this conversation, needs back-and-forth with the user, has phases that lean on this conversation's context (a change you plan, implement, and test here), takes a few tool calls, or leaves the user waiting on a quick turn. Compare total cost (context, coordination, execution, verification, rework), not one step's cost. The main gain is a focused main context: reading, investigation, and long output kept out of it keep your planning and integration precise and compaction rare.

**Cost:** a cheaper [Routing](#routing) tier strengthens a delegation that a criterion already justifies; it never justifies one alone, and counts only when the host can set the subagent's model.

| Situation | Executor |
|---|---|
| Find every use of a symbol across a large codebase | `researcher`, light |
| Run a long suite and triage many failures, returning the failing tests with cited error output | `researcher`, light |
| Rename across many files once the decision is made, reading and editing each one | `builder`, scoped |
| Implement a settled design across many files, with long check output | `builder`, scoped |
| Investigate an unknown-cause bug that spans several components, returning the cause with cited evidence | `researcher`, standard, raised effort (`builder` told not to fix, if it must add temporary instrumentation) |
| Fix a bug just diagnosed in this conversation | main |
| Edit a few files already read | main |
| Make a design decision with the user | main |

### Splitting

- **Split by context, not specialty.** One agent owns a part end to end (implementation, tests, docs) and returns a short summary. A cheaper tier takes a whole self-contained part, never writing the tests or docs for work another agent does. Steps that wait on each other's results stay with one agent; cut only at a stable point (checks pass, part done, committed).
- **Parallel parts take settled designs.** Each action carries implicit decisions, and parallel agents deciding open questions build parts that conflict. Parallel parts share no open decisions; a part with an open costly design decision (see [Routing](#routing)) runs with no other part in flight, and parts that depend on that decision start once it is settled.
- **One subagent, one scope.** A new scope gets a new subagent. Fix rounds for a scope go back to its builder; if the host cannot continue it, a new builder gets the original handoff, the open findings, and the report file, if any.
- **Outgrown work.** If work you are doing outgrows its estimate, stop at a stable point, record progress, and delegate the rest.

## Profiles

| Profile | Use for |
|---|---|
| `builder` | Changing the deliverable within one scope |
| `reviewer` | Checking someone else's work; read-only except running checks |
| `researcher` | Factual questions answered read-only with citations, no recommendations; may run checks and triage failures (where the host gives it no command tool, send check runs to a `builder` told not to edit) |

If the host offers no such profile, use a general-purpose subagent with the same `Role:`, and restate the role's limits in `Constraints:` (for `builder`: change only in-scope files; for `reviewer` and `researcher`: do not edit files; for all: load the role's skill, if any, do not start subagents, and spell out the role's return shape).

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
- **Reviewer:** the inputs the review procedure lists, with:
  - lenses and the `lens-only` mark in `Constraints:` (see [Review dispatch](#review-dispatch));
  - decisions settled by the user, a spec, or an approved plan, and facts, in `Context:`; never the builder's reasoning or its own rulings;
  - on re-review, `Task:` saying so, and the open findings, the fix's diff or changed files, and the settled list in `Context:`.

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

- **Default:** one general reviewer carrying the relevant lenses; a small change (see [Routing](#routing)) gets one reviewer and no lenses.
- **Main risk:** when the change exists for one lens's area (such as authentication for `security`), add in parallel a **lens-only** reviewer for that lens; the general reviewer leaves it out.
- **Size:** when the change is too large for one careful pass, give each self-contained part its own general reviewer, which reads the interfaces its part shares with the others.
- **One round:** parallel reviewers form one round. Merge their reports, drop duplicates, and confirm each finding before any fix.

## Routing

Profiles carry no model or effort. Never change your own model. If the tool cannot set them, leave them unchanged and note it.

| Tier | Use for |
|---|---|
| light | reading and running only, with mechanically verifiable done criteria: search/locate, read and summarize, extraction, running tests and triaging logs |
| scoped | implementation whose decisions are all settled (a reader without this conversation could build it from the handoff), with its tests: a plan or spec task, a bug fix whose cause is known, already-specified mechanical edits |
| standard | default: implementation with open local choices, with its tests; debugging; reviews (which follow the **Review** rule below) |

Models and start effort by the main session's family:

| Family | light | scoped | standard | Above standard (user's choice only) |
|---|---|---|---|---|
| Claude | Haiku, `medium` | Sonnet, `medium` | Opus, `medium` | Fable, `high` |
| OpenAI | Luna, `high` | Terra, `medium` | Sol, `medium` | Astra, `medium` |
| Gemini | Helium, `low` | Helium, `high` | Neon, `high` | Carbon, `medium` |
| other | current, `low` | current, `medium` | current, `high` | — |

Unless the user asks, no provider switch, model above standard, or fast/pro variant. Other families keep the current model and set tiers by effort alone. If the host does not offer a tier's model, use the next tier up that it offers, at that tier's start effort; if it offers none, keep the current model and note it in your report. Start effort differs by model, so the rules below move it in levels, never to a fixed value; a model's highest level stands in for any level above it.

- **Selection:** when in doubt, standard. Light only when the subagent edits nothing and its done criteria are mechanically verifiable; scoped only when no implementation decision remains. Weigh cost per completed task, not per call: a cheaper tier that likely needs a retry is not cheaper.
- **Effort:** start at the table's effort. Raise one level (never more at dispatch, whatever the number of reasons), with the reason in the handoff, for reviews (except a small change reviewed by one reviewer without lenses), for a design decision with a high, hard-to-reverse cost of error (public contract, data migration, security design, concurrency design), for investigating a bug whose cause is unknown and spans several components (the fix, once the cause is known, is classified on its own), and for hard or high-impact implementation whose design is already decided (shared libs, cross-app changes, critical flows).
- **Small change:** all hold: Standard route; at most one production file; no concurrency, public API, security, data, contract, migration, or user-facing behavior; no unverified assumption. If in doubt, it is not small.
- **Overrides:** user in chat > a `## Model routing` section in the project's or user's instruction file, outside the managed block (counts as the user asking; project wins) > these defaults; unspecified parts fall back, and a model named without an effort starts at its own start effort in the table (or the tier's, if the table does not list it). Offer once to record a lasting chat override there.
- **Retry** on failure or `BLOCKED`: if the handoff lacked context, fix it and retry on the same model and effort. Otherwise, below standard, raise effort one level if it was close, no retry has raised it yet, and the model has a higher level; else move up one tier at its start effort. At standard, raise effort one level at a time up to `xhigh` (or the model's highest level); there, stop and report `BLOCKED`. If the next step would map to your own model, take the work back unless a boot-policy delegation criterion still applies; independent review always does.
- **Review** on a model no weaker than the strongest one that did the work: the main session's model for work it did (a model above standard included), or a builder's final tier after any escalation; never light. A weaker reviewer lowers a stronger author's results, and reviews are rare enough (once per delivery) to afford it.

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
