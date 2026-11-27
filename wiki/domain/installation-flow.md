# Installation flow

> How consumers get skills and boot policy onto their machines. Source of truth is under `templates/` in the published archive.

## Summary

This repository is a **template distribution**. The installer installs **skills** and **boot policy** whose sources of truth are `templates/skills/` and `templates/AGENTS.md` (inside the published archive). It does **not** create a consumer `wiki/`.

## Always from GitHub `main`

```text
curl/install.sh or ./tools/install.sh
        │
        ▼
  download agents-workspace main.zip
        │
        ▼
  templates/skills  ──►  global skill dirs per tool
  templates/AGENTS.md ──► global instruction files (marker-upsert)
        │
        ▼
  (optional) download agency-agents + their install
```

Even when run from a local clone, **local WIP is not installed**. For local testing, copy manually from `templates/`.

## Agency-agent frontmatter normalization

In the `agency-agents` flow, the installer normalizes agent-file frontmatter before dest writes (Agency `install.sh` copies/moves, or the Grok fallback conversion). Only plain, single-line scalar `description` values are rewritten with explicit quotes. Already-quoted values, block scalars, quoted multiline values, flow collections, aliases, anchors, tags, and indented structures remain unchanged to avoid semantic changes. The normalization is idempotent. In the same phase, after successful description normalization and before dest writes, the installer upserts a marked delegated-specialist block on converted/source agency markdown (not installed dests): Antigravity convert tree (including frontmatter `SKILL.md`); OpenCode convert tree; Claude, Copilot, and Grok-fallback source tree (skip `SKILL.md`).

## Grok agency fallback

If Agency exposes a grok target (`tools.json` key `grok` or `grok-build`, or `integrations/grok{,-build}`), use native Agency `install.sh` with that tool. Do not call Agency `convert.sh --tool grok` (absent on Agency main). Do not package agency agents as Grok skills.

When no grok target exists, after those same helpers the installer converts Claude-native division `*.md` into `~/.grok/agents/`. Filename stem and frontmatter `name` stay the source name, with `/` and `:` replaced, because Grok looks up `spawn_subagent` as `{name}.md` and lists that same string. Example: `Frontend Developer` → `Frontend Developer.md` / `name: 'Frontend Developer'`. A previous kebab-case file for that name is removed when this run did not claim it. Keep quoted `description` and the body (including the delegated-specialist block). Drop Claude-only `color`/`emoji`/`vibe`. Body content after the first two `---` fences is preserved, including later `---` in the template. If the source basename differs from the dest stem, remove leftover `~/.grok/agents/<source-basename>.md` unless this run already claimed that dest. Unique-ify intra-run dest collisions as `<division>-<name>`.

## Installer entry points

```bash
# Remote one-liner
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash

# From a clone (still installs published main, not the working tree)
./tools/install.sh
./tools/install.sh --opencode
./tools/install.sh --all --no-agency
./tools/install.sh --list
```

## Known limitation

The interactive selector can abort when it renders an undetected or deselected tool: `install.sh` enables `set -u` but does not initialize the `C_DIM` color variable used for those rows. Documentation and testing should use an explicit tool flag such as `--opencode` instead of relying on the selector until this is fixed.

## What is installed

| Source | Destination | Method |
|---|---|---|
| `templates/skills/*/` containing `SKILL.md` | Per-tool global skills dirs | Recursively copy skill contents, including resource subdirectories |
| `templates/AGENTS.md` | Per-tool global instruction file | Marker-upsert (or dedicated Copilot file) |
| Repo root `AGENTS.md` | — | Distribution-only meta — not for consumers |
| agency-agents (optional) | Tool agent/skill paths | Via their `install.sh` when a native target exists; Codex uses Agency `--tool codex` (`~/.codex/agents/`); Grok fallback converts Agency markdown into `~/.grok/agents/` |

The six `install_*_ours` functions in [`tools/install.sh`](../../tools/install.sh) use `cp -rf "$skill_dir"*`: they copy `SKILL.md` and resources such as `references/`, `scripts/`, and `assets/`, not just the entry file. The glob excludes top-level dotfiles; copying merges into existing destinations without removing obsolete files, except entries listed for [retired-skill cleanup](#retired-skills).

### Retired skills

Every skill-installing target calls `remove_retired_paths` before copying. It processes one list in `tools/install.sh`, `RETIRED_PATHS` (currently `wiki-query` and `orchestrate/references/effort.md`), with entries relative to the target's skills dir: a dir entry is a retired skill, a file entry is a file deleted from a still-shipped skill.

- Entries must be plain relative paths: no leading or trailing slash, no `.` or `..` segments; other shapes are skipped.
- An entry is skipped if it is a symlink or any intermediate dir under the skills dir is a symlink.
- A directory is removed recursively and a regular file is removed; anything else, or a missing path, is a silent no-op.
- Success logs "Removed retired path"; failure warns "Could not remove retired path" and the install continues.

Retiring a skill, or deleting a file from a still-shipped skill, needs a `RETIRED_PATHS` entry, or consumers keep the stale copy.

The `install_*_ours` functions return their skill count on stdout, which callers capture with `$(...)`; any logging inside them or their helpers must go to stderr, or it corrupts the count.

### Skills destinations

| Tool | Skills path |
|---|---|
| Antigravity | `~/.gemini/antigravity/skills/` |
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
| Grok Build | `~/.grok/AGENTS.md` |
| OpenCode | `~/.config/opencode/AGENTS.md` |

Managed block markers: `<!-- agents-workspace:start -->` … `<!-- agents-workspace:end -->`.

## Re-install / upgrade

Run the installer again. Removes [retired skills and skill files](#retired-skills), overwrites global skills from our template, and upserts the managed boot-policy block.

**Preserved:** consumer `wiki/`, `.agents/skills/`, project-root instruction files, content **outside** managed markers in global instruction files.

**Overwritten:** global skills under platform paths; managed marker block; Copilot dedicated instructions file; global agents from agency-agents when installed.

## Consumer first-time checklist

1. Run `install.sh` (skills + global boot policy).
2. Optionally install agency-agents divisions.
3. Create/maintain workspace `wiki/` on first real work.
4. Work — skills load on demand from the global install; boot policy loads from the tool global file.

## Local WIP (developers of this distribution)

```bash
cp -r templates/skills/* ~/.config/opencode/skills/
# Boot policy: re-run a patched installer or manually upsert the marker block
# into the destinations above.
```

Never treat the distribution repo's root `AGENTS.md` as consumer boot policy.
