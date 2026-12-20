# ADR 0012: Lean, intent-first instructions

## Status

Accepted (2026-12-08). Amends [ADR 0001](0001-adopt-spec-driven-development.md) (when specs apply), [ADR 0008](0008-direct-execution-and-role-profiles.md) (review and dispatch guard), [ADR 0010](0010-tier-aware-delegation.md) (cost sentence location), [ADR 0006](0006-single-wiki-skill-and-retired-skills.md) (`skill-builder` retired), and [ADR 0011](0011-review-attention-and-orchestrate-disclosure.md) (lens counting; reviewer model floor). Amended (2026-12-20) by [ADR 0013](0013-honest-checks-and-agreed-verification.md): Needs-alignment work also agrees the checks that will prove the outcome.

## Context

An evaluation of `templates/` against the goal "guide a methodology without getting in the agent's way" found three patterns that cost judgment and context: rules that count and branch instead of stating intent (lens limits, the shared-working-copy exceptions), the same rule restated in several files (subagent return shape in five places), and gate language (`HARD-GATE`, `MUST`, exact strings) on steps that are not safety gates. Strong gate wording tends to make current models over-apply a rule. Every Standard bug fix also got an independent reviewer subagent, and every security-sensitive or long-running change got the full spec procedure.

## Decision

- **Intent over script:** the boot policy opens by saying its rules, and the skills they load, state intent and defaults. When a literal reading defeats a rule's purpose, the agent follows the purpose and records a ruling. Gates on irreversible, destructive, security-sensitive, or outward-facing actions, confirmations a skill requires from the user, and independent review never flex.
- **Alignment is not a spec:** Needs-alignment work agrees the outcome and plan with the user. `spec-builder` applies only when that agreement must outlive the session (several sessions or handoffs, a public contract) or the user asks for a spec.
- **Review stays independent, sized to the work:** every Standard and Needs-alignment delivery gets fresh reviewers; only the user can waive them, and independent review is on the never-flex list. Cost is controlled by frequency (Trivial skips review; one review per delivery; earlier only under the cost test) and by size: a small change (defined objectively in `orchestrate` Routing, after the Elephant-Goldfish Model's spec-gating criteria; if in doubt, not small) gets one reviewer, no lenses, effort `medium`. A same-context pass replaces it only without subagents, reported as `not run`. An interim draft of this ADR let small low-risk work self-review; it was reverted because the author judging its own work is the bias review exists to remove, and the [Elephant-Goldfish Model](https://github.com/google/elephant-goldfish-model) likewise holds that a same-context review is not a review.
- **Reviewer model floor:** a reviewer never runs on a weaker model than the strongest one that did the work (the main session's model for its own work, a builder's final tier after escalation); never light. The previous floor, the work's routing tier, let a Sonnet reviewer check Opus work, the case [Xiang et al.](https://arxiv.org/abs/2607.21656) found harmful. Opus 5.5 costs 2x Sonnet 5.5 in every token category, so the floor doubles a review's cost; reviews are rare enough to afford it, and effort (thinking tokens are billed as output) is the remaining cost lever.
- **Reviewer split by intent:** one general reviewer carries the relevant lenses. A lens-only reviewer takes the lens the change exists for. A change too large for one careful pass gets one general reviewer per part. There is no lens count.
- **One owner per rule:** each subagent role's return shape lives in its skill (`build`, `review`) or, for `researcher`, in the boot policy. `build` no longer restates boot-policy working defaults. The dispatch guard keeps only the handoff header, explicit model and effort, the reviewer model floor, and "a builder never reviews its own work". The other review-routing details live in `orchestrate`; re-review and convergence live only in `review/references/resolution.md`, where the main session's separate pass, used only without subagents, counts as a round. Agent profiles point to their skill's report shape instead of copying it.
- **Plain confirmation:** spec creation and archive keep a user confirmation, written as plain rules, not `HARD-GATE`. The wiki ingest file drops the label as well. RFC 2119 keywords appear only inside spec artifacts, and a mid-work spec change reruns only the affected `analyze` checks, with a fresh-context read only for material changes.
- **No legacy handling in instructions:** the spec legacy-migration procedure and legacy wording in wiki maintenance are removed. Spec state details move to `spec-builder/references/lifecycle.md`.
- **`skill-builder` retired:** current hosts ship their own skill authoring guidance, so the distribution stops carrying one. The skill is listed in `RETIRED_PATHS` so reinstalls remove stale copies, and it stays in the uninstaller list.
- **No invalid-control-line rule:** the exact `NEEDS_CONTEXT` reply for a malformed `Session type` line is removed as an edge case the user controls; a malformed line now makes a main session.
- **Learn reports only writes:** Deliver names the wiki pages changed, if any, not a `skipped`/`no trigger` label.
- **Quoted descriptions:** skill frontmatter descriptions are double-quoted; an unquoted one containing `: ` fails strict YAML parsing.
- **Size discipline:** detail goes to `references/`, and a change to the boot policy or a `SKILL.md` should not add net length without a reason. At this decision the boot policy was about 1100 words, `orchestrate` 1900, and `spec-builder` 1700.

## Rationale

- An agent that understands the intent handles the edge cases that enumerated rules miss. Short "why" clauses (shared state and merges cause about a third of parallel failures; per-step review costs more than it finds) support that judgment.
- Duplicated rules drift and cost context in every session that loads them.
- The 30-of-68 independent-review finding (ADR 0008) shows fresh reviewers catch real defects often enough to keep them on every non-trivial delivery.

## Consequences

- When the main session runs on the strongest model, every review runs on it too; small reviews offset this with effort `medium`.
- The boot policy's dispatch guard carries the reviewer model floor; tier mapping and effort details stay in `orchestrate`.
- The multi-family model mapping stays in `orchestrate` Routing. Removing it would drop routing on non-Claude hosts.
