# Editing Rules

> What to edit, what never to edit, how to keep distribution source and consumer runtime consistent.

## User intent: "Edit a skill" = edit the template

When the user asks to modify, update, fix, or create a skill, they mean the source under `templates/skills/` in this distribution repo. Never edit the installed copy in `~/.config/opencode/skills/` for a user-requested change.

- After editing a skill template, remind the user to run `./tools/install.sh` (the agent never runs it automatically).
- Installed copies are build artifacts, not editable sources.

## Editing matrix

| File/Directory | Edit? | How |
|---|---|---|
| `templates/skills/<name>/SKILL.md` | **Yes** | Source of truth; remind `install.sh` |
| `~/.config/opencode/skills/` (installed) | **Never** | Edit template + re-install |
| `templates/agents/<name>.md` | **Yes** | Agent profile source; remind `install.sh` |
| `templates/AGENTS.md` | **Yes, when requested** | Boot-policy template; remind re-run `install.sh` |
| Repo root `AGENTS.md` | **Yes, when requested** | Meta for this distribution only; keep short |
| Installed global boot-policy files | **Never** (managed block) | Edit template + re-install |
| Optional project-root AGENTS.md | **Yes, when requested** | Project-local layer only |
| `wiki/` (any workspace) | **Yes** | Gated ingestion by one serialized writer, or explicit wiki request |
| `.agents/skills/` (consumer) | **Yes** | Workspace-local skills |

## Detailed rules

### Installed skills — NEVER edit

```
~/.config/opencode/skills/orchestrate/SKILL.md   ← DO NOT EDIT
~/.config/opencode/skills/wiki/SKILL.md           ← DO NOT EDIT
~/.config/opencode/skills/skill-builder/SKILL.md  ← DO NOT EDIT
~/.config/opencode/skills/spec-builder/SKILL.md   ← DO NOT EDIT
```

**Why:** `install.sh` overwrites these files.

**What to do:** Edit `templates/skills/`. Remind the user to run `./tools/install.sh` manually.

### Templates — edit with care

```
templates/skills/*/SKILL.md   ← skill source of truth
templates/AGENTS.md           ← consumer boot-policy source
```

After skill edits:

```bash
./tools/install.sh
```

After `templates/AGENTS.md` edits:

```bash
./tools/install.sh
```

(Upserts the managed marker block into each tool's global instruction file.)

> The agent **never** runs `install.sh` automatically.

### AGENTS.md — template, meta, and installed

| Path | Intent |
|---|---|
| `templates/AGENTS.md` | Product boot policy source for consumers |
| Repo root `AGENTS.md` | Meta for agents working **in** agents-workspace |
| Tool global files (after install) | Live boot policy across projects |

Do not treat `templates/AGENTS.md` as the live session policy while developing this distribution. Do not edit any `AGENTS.md` unless the user asked (or the task clearly targets that file).

### Template authoring constraints

- A skill never names another skill; only `templates/AGENTS.md` and agent profiles (for the skill they preload) may. Add integration through generic handoff fields or artifact-declared checks.
- An agent profile holds only what exists because it is a subagent (tool limits, no nesting, return shape); procedures shared with the main session belong in skills. A new profile needs a different tool set, permission, return contract, isolation, or environment; profession or domain alone never qualifies ([ADR 0008](../decisions/0008-direct-execution-and-role-profiles.md)).
- Rules name no harness or model; the only agent names are the three role profiles.
- Exception: `orchestrate`'s `## Routing` section names default model families per main-session model family; review them when provider lineups change. It is the only skill text that names models.
- Rationale: [ADR 0005](../decisions/0005-skill-independence-and-lean-coordination.md), [ADR 0007](../decisions/0007-default-subagent-model-routing.md), [ADR 0008](../decisions/0008-direct-execution-and-role-profiles.md).

### Wiki — gated, serialized writes

Each workspace (including this distribution repo) owns its own `wiki/`. Writes follow the [wiki skill](../../templates/skills/wiki/SKILL.md): after a positive Learn (pre-check), or on explicit request, through one serialized writer; executors edit it only when explicitly scoped.

### Workspace-local skills

```
.agents/skills/<name>/SKILL.md
```

Consumer-only. Not managed by `install.sh`. Editable freely.

## Maintenance checklist

When changing the distribution repository:

- [ ] Template skill changed in `templates/skills/`? → Remind user to run `install.sh`
- [ ] New skill under `templates/skills/`? → Remind user `install.sh` discovers via `templates/skills/*/SKILL.md`
- [ ] Agent profile changed or added under `templates/agents/`? → Check `render_agent` per tool; remind user to run `install.sh`
- [ ] File removed from a shipped skill, or a skill retired? → Add a `RETIRED_PATHS` entry
- [ ] Skill added, renamed, or retired? → Update the `SKILLS` list in `tools/uninstall.sh`
- [ ] `templates/AGENTS.md` changed? → Notify re-run `install.sh` (global marker-upsert)
- [ ] Root meta `AGENTS.md` changed? → Keep short; no consumer install impact
- [ ] Wiki page added/removed? → Update `wiki/index.md`
- [ ] Breaking change? → Document in README.md

## Common errors

| Error | Consequence | Fix |
|---|---|---|
| Editing installed skill | Loss on next install | Edit `templates/skills/` |
| Treating `templates/AGENTS.md` as live policy here | Wrong boot semantics in distribution work | Use root meta; edit templates only as product source |
| Editing any `AGENTS.md` without request | Workflow breakage | Ask the user |
| Not re-installing after skill template edit | Stale runtime skills | Remind user to run `install.sh` |
| Copying `wiki/` between workspaces | Wrong knowledge in target | Each workspace owns its wiki |
