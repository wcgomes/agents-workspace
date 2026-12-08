# Spec Lifecycle

Read when moving a change between states or checking which artifacts a state requires.

Location alone determines **active** (`changes/<id>/`) vs **archived/immutable** (`changes/archive/<YYYYMMDD>-<id>/`); there is no status field. Work-in-progress sub-states follow completed actions, not location.

| State | Trigger | Artifacts present | Source spec `specs/<domain>.md` |
|---|---|---|---|
| Draft | `propose` done; `clarify` resolves ambiguity before planning | `proposal.md` + `spec.md` (delta), plus `design.md` only when the overflow rule is met | May not exist yet (created on first archive for the domain) |
| Planned | `plan` done | + required `tasks.md`; conditional `design.md` remains in sync | Unchanged |
| Ready | `analyze` passed | Cross-artifact readiness confirmed | Unchanged |
| In-progress | execution underway | Unchanged; `tasks.md` checklist being completed | Unchanged |
| Verified | `verify` passed | Unchanged; awaiting archive confirmation | Unchanged |
| Archived | `archive` done | Delta merged into source spec; `changes/<id>/` moved to `changes/archive/<YYYYMMDD>-<id>/` | Updated (created if domain is new) |

- A domain's first `archive` creates its source spec; until then, its contract exists only in active deltas.
- Move a change under `archive/` **only** on `archive`.
