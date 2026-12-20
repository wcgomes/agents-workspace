# ADR 0015: Rename spec-builder to spec

## Status

Accepted (2026-12-20). Amends [ADR 0001](0001-adopt-spec-driven-development.md) (skill name).

## Context

The skill covers the whole spec lifecycle (propose, clarify, plan, analyze, verify, evolve, archive), and much of its use is on specs that already exist: `analyze` before implementation and `verify` at review. "Builder" suggested creation only and overlapped with the `builder` role profile and the `build` skill.

## Decision

- The skill is named `spec`, matching the one-word skill names and naming the artifact it maintains, as `wiki` does.
- `spec-builder` is listed in `RETIRED_PATHS` in [`tools/install.sh`](../../tools/install.sh), so reinstalls remove the old copy, and stays in the uninstaller's `SKILLS` list.

## Rejected

- **`specs`:** matches the `specs/` folder, but the plural breaks the skill naming pattern.
- **`contract` or `outcome`:** more abstract than the word users say ("write a spec").

## Consequences

- Wiki or ADR text naming `spec-builder` as a live skill is historical.
