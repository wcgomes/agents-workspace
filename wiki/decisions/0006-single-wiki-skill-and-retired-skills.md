# ADR 0006: Single wiki skill and installer-retired skills

## Status

Accepted (2026-11-03). Amends [ADR 0004](0004-serialized-post-review-wiki-ingestion.md) and [ADR 0005](0005-skill-independence-and-lean-coordination.md) where they describe wiki consultation and ingest loading. Amended (2026-11-27) alongside [ADR 0007](0007-default-subagent-model-routing.md): retired skills and files deleted from still-shipped skills are unified as `RETIRED_PATHS` ([installation flow](../domain/installation-flow.md#retired-skills)). Amended (2026-12-02) by [ADR 0009](0009-skill-free-wiki-reading.md): `wiki` no longer covers consultation; reading is a boot-policy rule and `SKILL.md` drops navigation. Amended (2026-12-08) by [ADR 0012](0012-lean-intent-first-instructions.md): `skill-builder` retired through `RETIRED_PATHS`.

## Context

Wiki work was split across `wiki-query` (read-only consultation) and `wiki` (setup, maintenance, ingestion). The boot policy named both, their navigation and boundary rules overlapped, and a consultation could not flow into ingestion without loading a second skill. Removing a skill from `templates/skills/` also left its installed copy behind, because the installer copies by merge and never deletes.

## Decision

- **One skill:** `wiki` covers consultation, ingest evaluation, setup, maintenance, and lint; `wiki-query` is retired. The boot policy names only `wiki`.
- **Progressive disclosure:** `SKILL.md` holds write permission, boundaries, navigation, and routing; `references/ingest.md` owns the HARD-GATE ingest evaluation, `references/maintenance.md` the design principle, Index Entry Contract, setup, structure, maintenance, and lint, and `references/structure.md` the folder layout.
- **Read-only by default:** edits are allowed only on an explicit wiki request, the coordinator's post-review Learn step, or a delegated handoff that scopes wiki edits. Consultation never authorizes edits.
- **Learn step:** on a positive pre-check, the coordinator applies the skill's ingest procedure, loading `wiki` if not already loaded.
- **Retiring skills:** a skill removed upstream is added to `RETIRED_PATHS` in [`tools/install.sh`](../../tools/install.sh); every skill-installing target removes listed paths under its skills dir before copying. See [installation flow](../domain/installation-flow.md#retired-skills).

## Rationale

- One entry point removes duplicated rules and a second load; references keep activation cost near the old read-only skill.
- An explicit retired list cleans stale installs without making the merge copy destructive for unrelated skills.

## Consequences

- Wiki or ADR text naming `wiki-query` as a live skill is historical.
- Retiring or merging a skill requires a `RETIRED_PATHS` entry, or consumers keep the stale copy.
