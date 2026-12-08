# ADR 0008: Direct execution, role profiles, and shared skills

## Status

Accepted (2026-12-01). Amended by [ADR 0010](0010-tier-aware-delegation.md) and [ADR 0011](0011-review-attention-and-orchestrate-disclosure.md) (2026-12-02). Supersedes the "coordinator never executes" rule, specialist matching, and `Act as:` from [ADR 0005](0005-skill-independence-and-lean-coordination.md). Amends [ADR 0003](0003-empirical-validation.md) (evidence rules move to the boot policy's Working Defaults), [ADR 0004](0004-serialized-post-review-wiki-ingestion.md) (the single wiki writer is the main session or one `builder`), and [ADR 0007](0007-default-subagent-model-routing.md) (profiles carry no model or effort). Amended (2026-12-08) by [ADR 0012](0012-lean-intent-first-instructions.md): mandatory independent review with a reviewer model floor; dispatch guard and return shapes consolidated.

## Context

The main session delegated every unit of work, even one-line tasks, to a catalog of profession-named specialists installed from agency-agents. Local session logs (2026-10-30 to 2026-12-01, 54 sessions, 408 subagents) showed:

- Subagents were 86% of cost. Each started with a median of ~55k tokens of context, so many small dispatches paid the startup repeatedly.
- One session with 67 subagents was 56% of total cost. Reused reviewers accumulated context across rounds, against the fresh-reviewer rule.
- After ADR 0007, 77 of 289 dispatches still set no model and inherited the session's most expensive one.
- Four specialist types did 61% of the work; 25+ others shared the rest.
- First-pass independent reviews found a blocker or major finding in 30 of 68 cases (unvalidated), so independent review earns its cost.
- Typical implementation subagents grew their context by ~52k tokens; the largest tenth grew by ~540k. Most work fits the main session; a tail does not.

External evidence pointed the same way: subagents help on parallel, context-heavy, or review work and cost 2-4x on tightly coupled work; expert personas do not reliably improve accuracy; splitting by problem type causes lossy handoffs; Anthropic recommends folding subagents into the main loop with skills and keeping subagents for context isolation, parallelism, and verification. Comparable frameworks (Superpowers, BMAD, Elephant-Goldfish) let the main session implement and keep subagents for isolated implementation and fresh-context review.

## Decision

- **Direct execution by default.** The main session executes work itself and delegates only when a scope needs context it will not reuse (broad reading, open-ended investigation, several phases, long output), can run in parallel without shared files or open decisions, or is an independent review.
- **Split by context, not specialty.** One agent owns a part end to end and returns a short summary. Dependent steps stay with one agent; cuts happen only at stable points (checks pass, part done, committed). One subagent per scope; fix rounds return to the same builder; each review point gets a new reviewer, and re-review of its fixes goes back to that reviewer.
- **Three role profiles,** defined by tools, permissions, and return contract, not profession: `builder` (changes the deliverable), `reviewer` (read-only check of others' work; may run checks), `researcher` (read-only answers with cited facts, no recommendations). A new profile needs a different tool set, permission, return contract, isolation, or environment that a skill cannot provide; profession or domain alone never qualifies.
- **Instructions live once.** Rules for every session stay in the boot policy. Procedures live in skills used by both the main session and subagents: `build` (producing or changing a deliverable) and `review` (reviewing, plus finding resolution). Profiles hold only subagent-specific content and preload their skill where the host supports it.
- **Dynamic routing stays.** Profiles carry no model or effort; every dispatch sets both explicitly.
- **Lean boot policy.** The boot policy is read by every subagent, so it keeps only rules for every session, skill triggers, the main session's routes and review triggers, one-line dispatch guards (handoff first lines, explicit model and effort, review floor, new reviewer per review point), autonomy stops, and subagent rules. Delegation detail, the handoff format, and model routing live in `orchestrate`, which the main session loads before the first delegation. Procedures duplicated in `build` and `review` (reproduce first, evidence detail, reviewer inputs) live only there.
- **No nested delegation.** Subagents never start subagents. Hosts that support it block the spawn tool in the profile; the boot policy and handoff state it everywhere else. A scope that outgrows a subagent is returned to the main session at a stable point.
- **Review once, at delivery.** Checks run on every change; a fresh reviewer runs at delivery, and earlier only before an irreversible or outward-facing action or before other work builds on something costly to change. Never per task, step, or commit. Re-review covers only blocker and major fixes, by the reviewer that raised them.
- **Autonomy after approval.** Once the user approves a plan, the main session continues without check-ins, records rulings for unsettled choices, and stops only for irreversible, security-sensitive, or outward-facing actions, or a plan where every path is a guess.
- **Agency removed.** The installer no longer installs agency-agents. It installs the three profiles in each tool's native agent format and never overwrites an agent file it did not create.
- **Domain know-how without profiles.** Design and UX get no profile and no generic skill: review gains an `experience` lens (run the interface, states, accessibility, consistency), and specs cover interface flows and states. A design skill is added only on recurring review findings, preferably project-specific (design system, patterns) in the project's own skills or wiki.
- **Composition points.** The boot policy and agent profiles may name skills; skills still never name other skills.

## Rationale

- Delegation pays for a fresh context; it is worth it when the context is large and disposable, the work is parallel, or independence matters. Otherwise it adds startup cost, lossy summaries, and routing errors.
- Keeping procedures in skills avoids two copies of the same instructions and lets the main session work like a builder.
- Role profiles keep the guarantees a skill cannot give: tool limits, no nesting, and a fixed return shape.

## Consequences

- The Trivial fast path no longer dispatches; trivial work is done directly with self-verification.
- `orchestrate` becomes the main session's coordination skill (delegation, handoffs, routing, multi-task plans); specialist discovery, rosters, team templates, and the confirmation presentation are retired via `RETIRED_PATHS`.
- Agent files from earlier agency installs stay on consumer machines; the README explains how to remove them.
- Host limits: Codex cannot make a custom agent read-only, and Grok's agent fields are undocumented, so read-only there rests on instructions. Effort per dispatch depends on host support.
- No baseline evaluation was run before this change; cost and quality effects are observed in use. Revisit if review findings, compactions, or cost rise.
