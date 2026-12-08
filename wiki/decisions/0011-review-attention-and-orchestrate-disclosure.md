# ADR 0011: Review attention and orchestrate disclosure

## Status

Accepted (2026-12-02). Amends [ADR 0008](0008-direct-execution-and-role-profiles.md) (review dispatch, `orchestrate` layout). Amended (2026-12-08) by [ADR 0012](0012-lean-intent-first-instructions.md): no lens count, small changes get a smaller review (one reviewer, no lenses, effort `medium`, never a self-review), and reviewers run on a model no weaker than the author's; review effort stays `high` otherwise.

## Context

An independent review of the workflow against Anthropic's guidance on folding subagents into the main loop and the Claude Code subagent docs found clarity gaps (fixed in place: return shapes, re-review and builder fallbacks, reviewer handoff fields, host-dependent routing) and four design questions. The lens split rule did not say which lenses split, counted `verification` (which the general review already does) toward the two-lens limit, and left a large change with few lenses on one reviewer. Every delegation loaded plan machinery (executor table, ledger, evidence, final synthesis) that only multi-task plans use.

## Decision

- **Reviewer attention over reviewer count:** a general reviewer carries at most two lenses, not counting `verification`. A lens-only reviewer takes the lens that covers the change's main risk, and the highest-risk remaining lenses until the general reviewer carries at most two. A change too large for one careful pass gets one general reviewer per self-contained part, each carrying at most two lenses for its part and reading the interfaces it shares with other parts; lens-only reviewers still cover the whole change, taking the main-risk lens and any lens that would put a part's reviewer over two.
- **Main-risk lens always splits:** whenever one lens covers the change's main risk, it gets a lens-only reviewer; the boot policy speaks of one review round of fresh reviewers, not one reviewer.
- **Settled decisions reach the first review:** the reviewer handoff carries decisions the user, a spec, or an approved plan settled, and facts, in `Context:`, never the builder's reasoning or its own rulings, so deliberate choices made in conversation are not flagged as defects.
- **Review stays independent:** every Standard and Needs-alignment change gets a fresh reviewer with no builder context; no self-review shortcut for small changes. Review effort stays `high`.
- **Progressive disclosure in `orchestrate`:** the executor table, review-point planning, ledger, evidence, and final synthesis live in `orchestrate/references/plans.md`, read only for plans with several tasks or subagents; outside a plan, the boot policy's Deliver step is the final report. The ledger hard rule stays in `SKILL.md` so it survives compaction.
- **Self-review converges:** without subagents, the main session's separate review pass is reported as independent review `not run`, and that round can still converge.
- **No trace line:** the final synthesis drops the `executors: …; contract: …; review: …; wiki: …` line. Review status and the Learn result are already in the boot policy's Deliver report, and delegation cost is measured from session logs, which record every subagent exactly.
- **Session role unchanged:** the `Session type: DELEGATED` control line stays the only subagent signal; profiles do not override it.

## Rationale

- Splitting reviewers by lens or part is a split by context: each reviewer gets less to hold, which is the attention concern, and stays independent.
- The review found a blocker or major issue in 30 of 68 first-pass reviews (ADR 0008), so independence is worth its cost.
- A lost control line has limited impact where the host blocks nested spawns in profiles, and changing role precedence would touch the core of the boot policy.

## Consequences

- Large or multi-risk changes may get more reviewers per round; cost rises in exchange for attention.
- Installers copy the new reference with the skill; no retired path is needed.
