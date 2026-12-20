# ADR 0014: Three routing tiers and per-model start effort

## Status

Accepted (2026-12-20). Amends [ADR 0007](0007-default-subagent-model-routing.md) (tiers, default models, effort) and [ADR 0010](0010-tier-aware-delegation.md) (tier marks in spec plans).

## Context

The tiers were `light` / `standard` / `deep` (Claude: Haiku / Sonnet / Opus) with `medium` effort everywhere. Each provider's own guidance ([references](../records/research/20261220-model-provider-guidance.md)) now names the mid-priced model (Opus, Sol, Neon) as the default for most agentic work, a cheaper model for well-scoped tasks, and a premium model (Fable, Astra, Carbon) only when the default at its highest effort falls short. Default effort also differs by model: Sonnet and Neon default to `high`, Opus to `medium`.

## Decision

- **Tiers:** `light` (reads and runs only; mechanically verifiable), `scoped` (implementation whose decisions are all settled), `standard` (default, reviews included). `deep` is removed: its criteria (costly design decisions, unknown-cause multi-component bugs) become `standard` with effort raised one level.
- **Models and start effort:** Claude Haiku `medium` / Sonnet `medium` / Opus `medium`; OpenAI Luna `high` / Terra `medium` / Sol `medium`; Gemini Helium `low` / Helium `high` / Neon `high`; other families keep the current model at `low` / `medium` / `high`. Effort rules move levels relative to that start, never to fixed values, and raise at most one level at dispatch.
- **Above standard:** Fable (`high`), Astra (`medium`), and Carbon (`medium`) belong to no tier. They run only when the user asks, or as the reviewer floor when the main session runs on one; the start effort serves those dispatches. The README recommends the main session run on the standard model or above.
- **Retry:** below standard, raise effort once if close, else move up one tier at its start effort; at standard, raise up to `xhigh` (or the model's highest level), then `BLOCKED`. The take-back rule is unchanged: when the next step would map to the main session's own model, the main session takes the work back unless a delegation criterion still applies; a main session above standard is never reached by the ladder, so it decides after `BLOCKED`.
- **Host fallback:** a host that lacks a tier's model uses the next tier up it offers, else keeps the current model and says so.
- **Spec plans:** `tasks.md` marks `light`, `scoped`, or `standard`, plus `effort: raised` while a costly design decision is open; `orchestrate` reads a legacy `deep` mark as `standard` with `effort: raised`.

## Rationale

- Anthropic measured Opus orchestrating Sonnet subagents at the same score for about a third less; Fable as orchestrator cost 19% more for the same score.
- Anthropic's retry rule is "if you lowered effort, restore it; otherwise try the next tier up at its default effort", and Opus at `xhigh` matched Fable at `high` for about half the cost.
- Sonnet starts at `medium` because Anthropic recommends it for well-specified agentic coding; it scored about 7 points below `high`, so a close miss is retried at `high`, and any other miss moves to Opus.
- Haiku `low` skips searches and checks in long agent prompts, so the old `low` for search was dropped.
- Haiku coding subagents were "an alternative to lowering effort, not better", so mechanical edits moved from `light` to `scoped`.
- Gemini's `high` is the stated default for agentic execution; `medium` is for latency-sensitive work, which subagents are not. Light starts at `low`, which Google recommends for high-throughput work and calls "still capable on agentic tasks"; with Helium in both lower tiers, effort is the only difference between them.
- Above-standard start efforts are each API's default (Fable, Carbon) or OpenAI's general `medium` default (Astra, whose page states none); Carbon's default is unconfirmed.

## Rejected

- **Fable as a deep tier:** the default model at higher effort covers most such work for less; the premium model is the user's choice for the main session.
- **Hydrogen for Gemini light:** Helium replaces it at the same price and is better; Flash-Lite is not offered in Antigravity.
- **Sol at `medium` for OpenAI scoped:** simpler, but Terra at `medium` is documented for "focused fixes you can verify" at half the price; the retry ladder bounds the risk. No Terra-versus-Sol cost-per-task data exists.
- **Four tiers with `deep` as standard plus effort:** a tier that is only an effort setting duplicates the retry ladder.

## Consequences

- Review the model table and start efforts at each provider release.
- Existing spec plans marked `deep` read as `standard` with `effort: raised` (stated in `orchestrate`'s plans reference).
