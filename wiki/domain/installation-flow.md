# Installation flow

> How consumers get skills and boot policy onto their machines. Source of truth is under `templates/` in the published archive.

## Summary

This repository is a **template distribution**. The installer installs **skills**, **agent profiles**, and **boot policy** whose sources of truth are `templates/skills/`, `templates/agents/`, and `templates/AGENTS.md` (inside the published archive). It does **not** create a consumer `wiki/`.

## Always from GitHub `main`

```text
curl/install.sh or ./tools/install.sh
        │
        ▼
  download agents-workspace main.zip
        │
        ▼
  templates/skills  ──►  global skill dirs per tool
  templates/agents   ──►  global agent dirs per tool (native format)
  templates/AGENTS.md ──► global instruction files (marker-upsert)
```

Even when run from a local clone, **local WIP is not installed**. For local testing, copy manually from `templates/`.

## Agent profiles

`install_agents` renders each `templates/agents/<name>.md` (single-line `name:` and `description:` frontmatter, portable body) into the tool's native format. Profiles carry no model or effort; the boot policy sets both per dispatch.

| Tool | Destination | Host-enforced fields |
|---|---|---|
| Antigravity | `~/.gemini/config/agents/<name>.md` | `subagent: true`, `mainAgent: false` |
| Claude Code | `~/.claude/agents/<name>.md` | `disallowedTools` (`Agent`; plus `Write, Edit, NotebookEdit` for `reviewer`/`researcher`); `skills` preloads `build` or `review` |
| Codex | `${CODEX_HOME:-~/.codex}/agents/<name>.toml` | `name`, `description`, `developer_instructions` only; custom agents cannot set a sandbox |
| Copilot | `~/.copilot/agents/<name>.agent.md` | `tools: ["read", "search"]` for `researcher`, so it cannot run checks there |
| Grok Build | `${GROK_HOME:-~/.grok}/agents/<name>.md` | none documented; `name` and `description` only |
| OpenCode | `~/.config/opencode/agents/<name>.md` | `mode: subagent`; `permissions` list (OpenCode 2 syntax; older versions may ignore it) denies `edit` for `reviewer`/`researcher` |

- **Ownership:** every rendered file carries the `agents-workspace:agent` marker. An existing destination without it is never overwritten; the installer warns and keeps it.
- Codex bodies are TOML multi-line literal strings; a body containing `'''` is refused.
- Logs go to stderr because callers capture the count from stdout.
- Earlier installs of agency-agents are neither updated nor deleted; the README shows how to find them by the old `agents-workspace-specialist` marker.

## Installer entry points

```bash
# Remote one-liner
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash

# From a clone (still installs published main, not the working tree)
./tools/install.sh
./tools/install.sh --opencode
./tools/install.sh --all
./tools/install.sh --list
```

## Interactive selector

Without tool flags in a terminal, `interactive_select` shows a menu and stores the choice in the global `SELECTED_TOOLS`; `main` copies it into its local `selected_tools`. All color variables, including `C_DIM`, are initialized in both color branches because the script runs with `set -u`.

## What is installed

| Source | Destination | Method |
|---|---|---|
| `templates/skills/*/` containing `SKILL.md` | Per-tool global skills dirs | Recursively copy skill contents, including resource subdirectories |
| `templates/AGENTS.md` | Per-tool global instruction file | Marker-upsert (or dedicated Copilot file) |
| Repo root `AGENTS.md` | — | Distribution-only meta — not for consumers |
| `templates/agents/*.md` | Per-tool global agent dirs | Rendered per tool by `render_agent`; never overwrites unmarked files ([agent profiles](#agent-profiles)) |

The six `install_*_ours` functions in [`tools/install.sh`](../../tools/install.sh) use `cp -rf "$skill_dir"*`: they copy `SKILL.md` and resources such as `references/`, `scripts/`, and `assets/`, not just the entry file. The glob excludes top-level dotfiles; copying merges into existing destinations without removing obsolete files, except entries listed for [retired-skill cleanup](#retired-skills).

### Retired skills

Every skill-installing target calls `remove_retired_paths` before copying. It processes one list in `tools/install.sh`, `RETIRED_PATHS` (currently `wiki-query`, `skill-builder`, `spec-builder`, `orchestrate/references/effort.md`, and the `orchestrate` references `team-templates.md`, `confirmation.md`, and `review-loop.md`), with entries relative to the target's skills dir: a dir entry is a retired skill, a file entry is a file deleted from a still-shipped skill.

- Entries must be plain relative paths: no leading or trailing slash, no `.` or `..` segments; other shapes are skipped.
- An entry is skipped if it is a symlink or any intermediate dir under the skills dir is a symlink.
- A directory is removed recursively and a regular file is removed; anything else, or a missing path, is a silent no-op.
- Success logs "Removed retired path"; failure warns "Could not remove retired path" and the install continues.

Retiring a skill, or deleting a file from a still-shipped skill, needs a `RETIRED_PATHS` entry, or consumers keep the stale copy.

The `install_*_ours` functions return their skill count on stdout, which callers capture with `$(...)`; any logging inside them or their helpers must go to stderr, or it corrupts the count.

### Skills destinations

| Tool | Skills path |
|---|---|
| Antigravity | `~/.gemini/config/skills/` |
| Claude Code | `~/.claude/skills/` |
| Codex | `~/.agents/skills/` |
| Copilot | `~/.copilot/skills/` |
| Grok Build | `${GROK_HOME:-~/.grok}/skills/` |
| OpenCode | `~/.config/opencode/skills/` |

### Boot policy destinations

| Tool | Boot policy path |
|---|---|
| Antigravity | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/CLAUDE.md` |
| Codex | `${CODEX_HOME:-~/.codex}/AGENTS.md` |
| Copilot | `~/.copilot/instructions/agents-workspace.instructions.md` |
| Grok Build | `${GROK_HOME:-~/.grok}/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |

Managed block markers: `<!-- agents-workspace:start -->` … `<!-- agents-workspace:end -->`.

## Uninstall

[`tools/uninstall.sh`](../../tools/uninstall.sh) removes, in every tool, the shipped skill folders (plus the retired `wiki-query`, `skill-builder`, and `spec-builder`), agent files carrying `agents-workspace:agent` or the old `agents-workspace-specialist` marker (an Antigravity Agency agent is a skill folder, removed whole), the managed boot-policy block (deleting a file left empty), and Copilot's dedicated instructions file. `--dry-run` lists without removing. It runs standalone (no download) and is safe to rerun. Codex copies of old Agency agents carry no marker and are not removed. When a skill is added or renamed, update its `SKILLS` list.

## Re-install / upgrade

Run the installer again. Removes [retired skills and skill files](#retired-skills), overwrites global skills from our template, and upserts the managed boot-policy block.

**Preserved:** consumer `wiki/`, `.agents/skills/`, project-root instruction files, content **outside** managed markers in global instruction files.

**Overwritten:** global skills under platform paths; managed marker block; Copilot dedicated instructions file; agent profiles that carry the installer's marker.

## Consumer first-time checklist

1. Run `install.sh` (skills, agent profiles, global boot policy).
2. Create/maintain workspace `wiki/` on first real work.
3. Work — skills load on demand from the global install; boot policy loads from the tool global file.

## Local WIP (developers of this distribution)

```bash
cp -r templates/skills/* ~/.config/opencode/skills/
# Boot policy: re-run a patched installer or manually upsert the marker block
# into the destinations above.
```

Never treat the distribution repo's root `AGENTS.md` as consumer boot policy.
