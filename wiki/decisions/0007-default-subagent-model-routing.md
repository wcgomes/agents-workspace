# ADR 0007: Default subagent model routing in the boot policy

## Status

Accepted (2026-11-27). Amends [ADR 0005](0005-skill-independence-and-lean-coordination.md)'s harness-agnostic bullet: the boot policy's routing section may name model families. Amended (2026-12-01) by [ADR 0008](0008-direct-execution-and-role-profiles.md): agent profiles carry no model or effort, so routing applies to every dispatch, and the Trivial fast path no longer dispatches. The tier table, selection, effort, overrides, and retry ladder moved to `orchestrate`'s Routing section, loaded before the first delegation; the boot policy keeps a one-line guard requiring explicit model and effort on every dispatch and the review floor, so the rule survives when the skill is not loaded. Amended (2026-12-20) by [ADR 0014](0014-three-tiers-and-per-model-effort.md): tiers are `light` / `scoped` / `standard` with per-model start effort; premium models (Fable, Astra, Carbon) sit above the tiers.

## Context

Tier and effort rules lived in an `orchestrate` reference (`references/effort.md`) and were lost after context compaction. The Trivial fast path bypasses `orchestrate`, so its dispatches got no effort rules at all.

## Decision

- **Location:** the [boot policy](../../templates/AGENTS.md) `### Subagent routing` section holds tiers (`light`/`standard`/`deep`), selection, effort, the retry ladder, and the review floor, and applies to every dispatch, including the Trivial fast path.
- **Default models** (light / standard / deep) by coordinator family: Claude → Haiku / Sonnet / Opus; OpenAI → Luna / Terra / Sol; Gemini → Hydrogen / Neon / Carbon; other families keep the current model. No tier above deep, provider switch, or fast/pro variant unless the user asks.
- **Overrides:** chat instruction > a `## Model routing` section in the project's or user's instruction file, outside the managed block (counts as the user's request; project wins) > defaults. The coordinator offers once to record a lasting chat override.
- **orchestrate defers:** it applies the boot policy's routing; `references/effort.md` was removed. Its Stuck rule exempts redispatches that follow the routing retry ladder.

## Rationale

- The boot policy survives compaction and covers every dispatch path, including those that skip `orchestrate`.
- OpenAI keeps Luna / Terra / Sol by user decision, for symmetry with excluding Claude's premium tier, even though Astra sits above Sol and Terra is positioned as a specialist.

## Consequences

- Review the model names in the boot policy whenever a provider's lineup changes.
- The model-name exception covers only the routing section; skills and other rules stay harness-agnostic.
- On reinstall, the installer removes the old `orchestrate/references/effort.md` via `RETIRED_PATHS` ([installation flow](../domain/installation-flow.md#retired-skills)).
