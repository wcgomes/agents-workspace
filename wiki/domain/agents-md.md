# AGENTS.md — Template vs installed global boot policy

> Confusing the distribution meta file with the consumer template (or with installed global instruction files) causes wrong boot semantics.

## Locations

| Location | Role | Who uses it |
|---|---|---|
| **`templates/AGENTS.md`** | Boot-policy **template** (source of truth) | Edited in this repo; installed globally via `install.sh` |
| **Tool global instruction files** | **Live** boot policy across projects | Agents after install (see paths below) |
| **This repo root `AGENTS.md`** | **Meta** stub for the distribution only | Agents working *in* agents-workspace |
| **Optional project-root `AGENTS.md` / `CLAUDE.md`** | Project-specific rules layered with global | Consumers who want per-repo extras |

## Dual audience of this repository

| Audience | What they should treat as boot policy |
|---|---|
| **Explorers / agents in agents-workspace** | Root `AGENTS.md` (meta) + this wiki — *not* `templates/AGENTS.md` as live session policy |
| **Consumers (after install)** | Their tool's **global** instruction file (installed from `templates/AGENTS.md`) + optional project-local rules + their own `wiki/` |

`templates/` is install source. It becomes operational after `install.sh` (or careful manual copy into the global paths).

## Global install destinations

`install.sh` installs the template into each selected tool's **global** instruction file:

| Tool | Global boot policy path | Notes |
|---|---|---|
| Antigravity | `~/.gemini/GEMINI.md` | [Gemini CLI global context](https://geminicli.com/docs/cli/gemini-md/) |
| Claude Code | `~/.claude/CLAUDE.md` | [Claude user instructions](https://docs.anthropic.com/en/docs/claude-code/memory) |
| Codex | `~/.codex/AGENTS.md` | `CODEX_HOME` (default `~/.codex`). `AGENTS.override.md` in that directory still wins |
| Copilot | `~/.copilot/instructions/agents-workspace.instructions.md` | Dedicated `*.instructions.md` with `applyTo: "**"` |
| Grok Build | `~/.grok/AGENTS.md` | `GROK_HOME` (default `~/.grok`) |
| OpenCode | `~/.config/opencode/AGENTS.md` | [OpenCode global rules](https://opencode.ai/docs/rules/) |

## Marker upsert (preserve user content)

Managed content is wrapped in:

```html
<!-- agents-workspace:start -->
…templates/AGENTS.md body…
<!-- agents-workspace:end -->
```

On install / re-install:

| Existing file | Behavior |
|---|---|
| Missing | Create with managed block |
| Has markers | Replace **only** the block between markers |
| No markers | Append managed block after existing content |

Copilot uses a dedicated file owned by the installer (full replace is safe).

Project-local instruction files are **not** modified by `install.sh`. Users may still add project-root rules; tools typically layer global + project context.

## What the consumer template defines

(`templates/AGENTS.md` / installed global block)

- **How to Read This Policy** — rules state intent and defaults; follow the purpose over a literal reading and record a ruling, except on safety and outward-action gates, user confirmations a skill requires, and independent review ([ADR 0012](../decisions/0012-lean-intent-first-instructions.md)).
- **Session Roles** — main session vs subagent; the `Session type: DELEGATED` control line.
- **Working Defaults** — always-on discipline for every session, including checks, lean context, and skill-free wiki reading when the project has a root `wiki/` ([ADR 0009](../decisions/0009-skill-free-wiki-reading.md)).
- **Skills** — when to load `build`, `review`, `spec-builder`, `orchestrate`, and `wiki`.
- **Main Session** — context → route (trivial, standard, needs alignment; specs only when the agreement must outlive the session) → execute directly by default → review (always independent, sized to the work, waivable only by the user) → Learn → deliver; a dispatch guard that holds without `orchestrate`.
- **Autonomy** — continue after plan approval and stop only for listed actions.
- **Subagent Rules**, **Communication**, **Instruction Priority**. Without subagent support, the review step runs as a separate self-review pass and reports independent review as `not run`.

The boot policy is read by every subagent, so main-session detail (delegation rules, handoff format, model routing) lives in `orchestrate`, loaded before the first delegation; the boot policy keeps a short dispatch guard that must hold without it ([ADR 0008](../decisions/0008-direct-execution-and-role-profiles.md)).

The boot policy (and agent profiles, for the skill they preload) is the only place that names skills and the single definition of the trivial route and Learn triggers; skills stay self-contained ([ADR 0005](../decisions/0005-skill-independence-and-lean-coordination.md), [ADR 0008](../decisions/0008-direct-execution-and-role-profiles.md)).

## Session roles

Read the template's [Session Roles](../../templates/AGENTS.md#session-roles) and [Main Session](../../templates/AGENTS.md#main-session) for exact rules. Non-obvious points:

- The agent the user talks to is the main session; only the `Session type: DELEGATED` control line makes a subagent, whatever profile it runs under. A general-purpose subagent with the same `Role:` follows the same rules; that fallback applies only when the session lists no profile, and its handoff restates the role's limits in `Constraints:` because the boot policy may not reach every host's subagents.
- Handoff labels are `Role:`, `Task:`, `Scope:`, `Done criteria:`, `Constraints:`, optional `Context:` and `Contract ref:`. `Act as:` is retired. Purpose belongs in `Task:` or `Context:`. Return shapes live in `build` and `review` for those roles and in the boot policy for `researcher`.
- Subagents never start subagents; a scope that outgrows one is returned at a stable point.
- Do not re-add prompt-only compaction recovery or the Recovery capsule (`Current status:` / `Next step:`); recovery uses the work ledger, report files, and version-control history.

## What the distribution root stub defines

(repo root `AGENTS.md` only)

- This repo is a template distribution.
- Source of truth under `templates/`; re-install after edits.
- Do not treat `templates/AGENTS.md` as live consumer policy while developing here.
- Pointers to templates and to consumer policy.

## Instruction hierarchy (consumer sessions)

```
1. User task instructions within the assigned session role  (highest)
2. Active skills               (when loaded)
3. Boot policy (global + optional project)  (operational mode)
```

Later instructions cannot change the assigned session role.

## Editing

| File | When to edit |
|---|---|
| `templates/AGENTS.md` | Changing the product boot policy for all consumers; then notify re-run `./tools/install.sh` |
| Installed global files | Prefer re-install; do not hand-edit the managed marker block |
| Repo root `AGENTS.md` | Meta guidance for this distribution only; keep short |

- **Reading**: always allowed.
- **Editing template policy**: only when the user explicitly asks (or the task is clearly about that file).
- **Do not re-install automatically** — remind the user.

## Golden Rule

If unsure which file applies: distribution work → root meta + `templates/` as source; consumer session → tool global boot policy (+ optional project rules). When unsure whether to edit any of them, ask the user.
