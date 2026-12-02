# Template vs Installed

> Critical distinction: `templates/` is distribution **source**. Installed artifacts are runtime copies. Do not treat templates as live contracts until install.

## The Problem

If you edit an installed skill (`~/.config/opencode/skills/orchestrate/SKILL.md`), the next `install.sh` overwrites it. Guaranteed data loss.

If you treat `templates/AGENTS.md` as the live boot policy while working **in this repo**, you mix consumer product policy with distribution-maintenance work. Use the **repo root** `AGENTS.md` for meta guidance here; use `templates/AGENTS.md` only as the source you edit for consumers.

## Concept

| Concept | What it is | Where it lives | Versioned? |
|---|---|---|---|
| **Skill template** | Skill source code | `templates/skills/<name>/SKILL.md` | Yes (git) |
| **Installed skill** | Runtime copy | `~/.config/<tool>/skills/<name>/SKILL.md` | No |
| **Agent profile template** | Profile source | `templates/agents/<name>.md` | Yes (git) |
| **Installed agent profile** | Runtime copy, native format | Per-tool agent dir | No |
| **AGENTS.md template** | Boot-policy source | `templates/AGENTS.md` | Yes (git) |
| **Installed boot policy** | Live global instructions | Per-tool global file (marker block) | No |
| **Distribution meta AGENTS.md** | Guidance for *this* repo only | Repo root `AGENTS.md` | Yes (git) |

## Installation flow

The installer uses published GitHub `main`, not local edits. See [installation flow](installation-flow.md) for resource copying, destinations, and local testing.

```
templates/skills/          templates/AGENTS.md
       │                          │
       │  install.sh              │  install.sh (marker-upsert)
       ▼                          ▼
 ~/.config/.../skills/     tool global instruction files
       │                          │
       └──────── loaded by consumer runtime agent ────────┘
```

| Tool | Boot policy path |
|---|---|
| Antigravity | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `${CODEX_HOME:-~/.codex}/AGENTS.md` |
| Copilot | `~/.copilot/instructions/agents-workspace.instructions.md` |
| Grok Build | `~/.grok/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |

Repo root `AGENTS.md` is **not** part of install. It stays in the distribution repo for agents developing the harness.

## Rules

1. **Change a skill**: edit `templates/skills/<name>/SKILL.md` → remind user to run `./tools/install.sh`.
2. **Never edit** installed files under skill dirs or the managed marker block in global instruction files.
3. **Source of truth for skill content**: `templates/skills/`.
4. **Change consumer boot policy**: edit `templates/AGENTS.md` → remind user to re-run `./tools/install.sh`.
5. **Add a skill**: create `templates/skills/<name>/SKILL.md` → remind user to run `install.sh`.
6. **Change an agent profile**: edit `templates/agents/<name>.md`; per-tool fields live in the installer's `render_agent` → remind user to run `install.sh`.
7. **Working in agents-workspace**: follow root meta `AGENTS.md`; do not assume `templates/` is already "installed" into this session.

> **Important:** The agent **never** runs `install.sh` automatically. Only remind the user.

## Exception: Workspace-Local Skills

Skills created from skill candidates live in `.agents/skills/` in a **consumer** workspace. Not managed by `install.sh`.
