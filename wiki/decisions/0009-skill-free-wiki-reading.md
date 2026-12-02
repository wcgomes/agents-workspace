# ADR 0009: Skill-free wiki reading and the workspace-is-memory principle

## Status

Accepted (2026-12-02). Amends [ADR 0004](0004-serialized-post-review-wiki-ingestion.md) (consultation, Learn ordering) and [ADR 0006](0006-single-wiki-skill-and-retired-skills.md) (the `wiki` skill no longer covers consultation).

## Context

The boot policy made the main session load the `wiki` skill and consult the wiki "first, before other lookups", while subagents consulted under the same skill. Loading a skill with write rules and a HARD-GATE just to read cost context on every task, and the ritual added little over reading the index. Learn sat after Deliver in the boot policy, contradicting `ingest.md` and the `orchestrate` trace line, which expect it before the final response. Agent profiles claimed to hold without the boot policy yet omitted the `Durable discovery:` return line, so discoveries could be lost. The rule against restating source material lived as one style line in `maintenance.md`.

## Decision

- **Reading is boot policy, not skill:** the Working Defaults define the wiki gate and a Wiki reading rule that is pull-based and the same for every session: the wiki is the project's knowledge base and memory, and when a session needs project context it starts at `wiki/index.md` before exploring broadly, follows links by keywords only to relevant pages, stops once it has enough, and never widens scope or fixes the wiki in passing. No session must read it on every task. Recorded entries are followed unless the handoff, specs, or current artifacts contradict them. The boot policy does not say reading needs no skill; the Skills section loads `wiki` only for writing, and the skill description alone carries that negative trigger.
- **`wiki` is the write skill:** setup, add/update/reorganize/remove, lint, post-review ingest, and explicit requests. On the Learn path it writes in one consolidated pass at the end of the work, verifying subagent discoveries first; an explicit request to add, change, or remove content decides what is written, with a warning instead of a refusal when it fails the criteria.
- **The workspace is memory too:** `SKILL.md` states the principle once (do not record what code, configs, docs, specs, or git history show with one search or one file read; record rationale, rejected alternatives, invisible constraints, and maps); `maintenance.md` and `ingest.md` link to it, and specs are treated as one case of it. The boot policy keeps a one-clause copy for readers who never load the skill.
- **Learn before Deliver:** Learn runs after review and before the Deliver report, which includes the Learn result (`skipped`, `no trigger`, `no write`, or pages changed).
- **Discovery line in profiles:** `builder`, `researcher`, and `reviewer` may each end with one `Durable discovery:` line.

## Rationale

- Knowing the wiki exists and what it holds is enough for an agent to use it when it needs context; "start at the index before exploring broadly" keeps it ahead of costly code exploration without a per-task obligation.
- A mandatory index read before non-trivial work (main session) with a conditional rule for subagents was tried first and dropped: it read as an obligation, split the rule by role, and made subagents unsure whether they could read at all.
- Accepted risk: a task that looks simple may hit an invisible constraint the agent never looked up; delivery review and Learn catch and record it.
- Restated workspace facts go stale silently; one principle gives ingest a simple filter.

## Consequences

- Text that says the `wiki` skill handles consultation or lookup is historical.
- The main session no longer has a skill rule to pass wiki context in handoffs; the `orchestrate` handoff names the wiki pages a scope needs, and subagents read on their own when they need more.
