<div align="center">

# Agents Workspace

**You ask. Your assistant does the work, delegates what earns it, and checks the result.**

[Quick Start](#quick-start) · [How it works](#how-it-works) · [Use cases](#one-workflow-different-domains) · [Installation](#installation-reference)

</div>

Describe the outcome. Agents Workspace guides your AI assistant through research, design, writing, data analysis, software, and engineering work: it does most of the work itself, hands large or parallel parts to a few role-based subagents, and has a fresh reviewer check the result.

It distributes reusable skills and instructions, not a separate runtime. Your AI tool supplies the models, tools, and subagent execution; the policy [routes each subagent's model and effort](#model-routing) by task type.

## Quick Start

You need a [target tool](#installer-targets), Bash, `curl`, and `unzip`.

> **Global install:** skills, three agent profiles, and the shared instruction policy (boot policy) go into the selected tools' global configuration, affecting other projects too. The installer downloads current GitHub `main` archives, **even from a local checkout**; it does not install local edits. Review [the script](tools/install.sh) first; remote content can change.

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash
```

This command targets all detected tools. [Installer options](#installer-options) let you select tools. Agent files you created yourself are never overwritten.

Open a new session with your tool's main assistant and ask for an outcome:

> Review our onboarding flow, fix the main usability issues, and explain what you verified.

You do not need a wiki or a spec to start.

## How it works

1. **Your main assistant does the work.** It clarifies the outcome, plans, and executes directly by default. Larger or riskier work starts with a spec you approve.
2. **It delegates only what earns a fresh context:** broad research, a self-contained part too large to carry, or parts that can run in parallel. Each subagent owns its whole part and returns a short summary.
3. **Work is checked.** Checks run on every change. A fresh reviewer, who never saw how the work was done, checks it once at delivery, and earlier only when fixing a mistake later would cost more than reviewing now, such as before an irreversible action or before other work builds on a schema or public interface.
4. **You decide what matters.** After you approve a plan, the assistant continues without check-ins, records the choices it made for you, and stops only for irreversible, security-sensitive, or outward-facing actions.

### Agent profiles

| Profile | Role |
|---|---|
| `builder` | Owns one self-contained scope end to end: implementation, tests, docs |
| `reviewer` | Checks someone else's work with a fresh context; read-only except running checks |
| `researcher` | Answers factual questions read-only, with citations and no recommendations |

Profiles are defined by tools, permissions, and return shape, not by profession. Domain know-how lives in skills that the main assistant and subagents share. See [ADR 0008](wiki/decisions/0008-direct-execution-and-role-profiles.md).

## Checks, not just claims

- **Scale checks to risk.** When safe and proportionate, the assistant or a reviewer runs or observes the deliverable in use. Writing tests is not evidence that they ran.
- **Keep the work complete.** Less work never means dropping a requirement or safety control. Missing required verification blocks the affected conclusion or action; gaps stay visible.
- **Get approval when needed.** The assistant asks before work with unclear scope or unusual cost, and stops for destructive, security-sensitive, or outward-facing actions such as publishing or merging.

## Context and token use

Each subagent starts with a fresh context and has to re-read what it needs, so the workflow delegates only when that pays off: large disposable context, parallel parts, or independent review. Long command output goes to files, handoffs pass paths instead of pasted content, and still-valid evidence is reused.

Review and delegation still cost time and tokens. Total cost varies with the task, models, and host tool; savings are not guaranteed.

## One workflow, different domains

Illustrative requests, not completed case studies:

- “Draft a launch campaign from this brief, checking product claims and channel requirements.”
- “Turn these sales figures into a report, reconcile totals, and flag unsupported conclusions.”

## Optional project knowledge

- **Wiki:** preserve durable project decisions and conventions. Ask to initialize one; installation never creates it. See [wiki skill](templates/skills/wiki/SKILL.md) for lookup and maintenance.
- **Specs:** agree on outcomes and acceptance before a new API, migration, or other work needing durable alignment. [Spec builder](templates/skills/spec-builder/SKILL.md) manages those plans under `specs/`, with your confirmation before creation.

## Model routing

The [orchestration skill](templates/skills/orchestrate/SKILL.md#routing) sets model and effort on every subagent dispatch, and the boot policy requires it even when that skill is not loaded; agent profiles carry none. Work maps to light, standard, or deep tiers in the main assistant's model family, with medium effort by default:

| Family | Light | Standard | Deep |
|---|---|---|---|
| Claude | Haiku | Sonnet | Opus |
| OpenAI | Luna | Terra | Sol |
| Gemini | Hydrogen | Neon | Carbon |

Other families keep the current model. The main assistant's own model never changes. Tiers above deep and fast/pro variants are used only when you ask; a `## Model routing` section in your instruction file counts as asking.

To override, tell the assistant in chat, or add a `## Model routing` section to the project's instruction file (e.g., `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`) or to your global instruction file outside the managed block; the project section wins:

```markdown
## Model routing

- standard: Opus, effort high
- light: Sonnet
```

Chat instructions win over this section; anything it omits uses the defaults. The assistant offers once to record a lasting chat override there. For Copilot, keep overrides out of its dedicated instructions file, which reinstalling replaces in full.

## Installation reference

Reinstalling updates the shared policy, overwrites matching skill files and the agent profiles it installed, and removes retired skill paths listed in the installer. Instructions outside that policy are preserved, except in Copilot’s dedicated instructions file, which is replaced in full.

### Installer options

| Flag | Description |
|---|---|
| `--claude`, `--codex`, `--copilot`, `--grok`, `--opencode` | Select target tools. |
| `--all` | Select all detected tools; the noninteractive default. |
| `--list` | Download and list skills without installing. |
| `--help`, `-h` | Show help without downloading archives. |

For example, select OpenCode only:

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash -s -- --opencode
```

An interactive terminal run without flags offers a selection menu; explicit tool flags or `--all` bypass it. Antigravity uses `--all` detection; there is no dedicated flag. The obsolete `--no-agency` and `--division` flags are accepted and ignored.

### Installer targets

These are installer destinations, not an end-to-end compatibility guarantee.

| Tool | Skills | Agent profiles | Boot policy |
|---|---|---|---|
| Antigravity | `~/.gemini/antigravity/skills/` | `~/.gemini/config/agents/<name>.md` | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/skills/` | `~/.claude/agents/<name>.md` | `~/.claude/CLAUDE.md` |
| Codex | `~/.agents/skills/` | `~/.codex/agents/<name>.toml` | `~/.codex/AGENTS.md` |
| Copilot | `~/.copilot/skills/` | `~/.copilot/agents/<name>.agent.md` | `~/.copilot/instructions/agents-workspace.instructions.md` |
| Grok Build | `~/.grok/skills/` | `~/.grok/agents/<name>.md` | `~/.grok/AGENTS.md` |
| OpenCode | `~/.config/opencode/skills/` | `~/.config/opencode/agents/<name>.md` | `~/.config/opencode/AGENTS.md` |

`$GROK_HOME` overrides Grok's base directory; `$CODEX_HOME` overrides Codex's boot-policy and agent directories, not its skills path.

Host limits: Claude Code blocks nested subagents and edits for read-only profiles, and preloads each profile's skill; OpenCode 2 denies edits to `reviewer` and `researcher` through a `permissions` list (older versions may ignore it); Copilot limits `researcher` to read and search tools. Codex cannot make a custom agent read-only, and Grok documents no agent fields, so there the rule rests on the profile and boot policy text.

### Removing everything

This example removes what agents-workspace installs in every tool: its skills, its agent profiles, agents left by earlier Agency installs, and the managed boot-policy block. Your own skills, agents, and instructions outside the managed block stay; an instruction file left empty is deleted. It deletes files permanently, so review it before running.

```bash
#!/usr/bin/env bash
# Remove everything agents-workspace installed. Your own skills, agents,
# and instructions outside the managed block are kept.
set -u
GROK="${GROK_HOME:-$HOME/.grok}"
CODEX="${CODEX_HOME:-$HOME/.codex}"

# 1. Skills shipped by this project (other skills are kept).
for d in ~/.claude/skills ~/.agents/skills ~/.copilot/skills ~/.gemini/antigravity/skills "$GROK/skills" ~/.config/opencode/skills; do
  for s in build review orchestrate spec-builder wiki skill-builder wiki-query; do
    rm -rf "${d:?}/$s"
  done
done

# 2. Agent profiles from this installer and agents from earlier Agency
#    installs, found by their markers. Antigravity Agency agents are skill
#    folders, so their folder goes too.
grep -rlE "agents-workspace:agent|agents-workspace-specialist:start" \
  ~/.claude/agents ~/.copilot/agents ~/.github/agents ~/.config/opencode/agents \
  "$GROK/agents" "$CODEX/agents" ~/.gemini/config/agents ~/.gemini/config/skills 2>/dev/null |
while IFS= read -r f; do
  if [ "$(basename "$f")" = "SKILL.md" ]; then rm -rf -- "$(dirname "$f")"; else rm -f -- "$f"; fi
done

# 3. Boot policy: remove only the managed block; the rest of each file stays.
#    A file left with nothing but blank lines is deleted.
for f in ~/.claude/CLAUDE.md "$CODEX/AGENTS.md" "$GROK/AGENTS.md" ~/.config/opencode/AGENTS.md ~/.gemini/GEMINI.md; do
  [ -f "$f" ] || continue
  awk '/<!-- agents-workspace:start -->/{skip=1} !skip{print} /<!-- agents-workspace:end -->/{skip=0}' "$f" > "$f.tmp" && mv "$f.tmp" "$f"
  grep -q '[^[:space:]]' "$f" || rm -f "$f"
done
rm -f ~/.copilot/instructions/agents-workspace.instructions.md
```

Codex copies of earlier Agency agents (`~/.codex/agents/*.toml`) carry no marker; remove them by name.

To upgrade cleanly from an earlier version, including one with The Agency's catalog, run this script and then the [Quick Start](#quick-start) command. Reinstalling alone never deletes old Agency agents and leaves files removed from skills in place unless the installer lists them as retired.

### Using local edits

To use checkout edits instead of remote `main`, copy the [skill sources](templates/skills/) to your tool's skills directory above. Merge the managed block from [the boot-policy template](templates/AGENTS.md) into its instruction file, preserving unrelated content; append it if no block exists. Adapt to the host's file format. Agent profiles in [templates/agents](templates/agents/) need your tool's agent format; see the installer's `render_agent`.

## Further reading

- [Boot policy](templates/AGENTS.md): session roles, working defaults, the main session's routes and review points, dispatch guards, and autonomy.
- [Build](templates/skills/build/SKILL.md) and [review](templates/skills/review/SKILL.md): the procedures the main assistant and subagents share; [finding resolution](templates/skills/review/references/resolution.md).
- [Orchestration](templates/skills/orchestrate/SKILL.md): when and how to delegate, handoffs, model routing, multi-task plans, the work ledger, and evidence.
- [Skill builder](templates/skills/skill-builder/SKILL.md): authoring reusable skills. [Contributor guidance](AGENTS.md): maintaining this distribution rather than installed copies.
