<div align="center">

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/mascot-dark.svg">
  <img src=".github/assets/mascot-light.svg" alt="Pixel robot mascot saying: I'll do it myself. Mostly.">
</picture>

# Agents Workspace

**A lightweight agentic workflow for Claude Code, Codex, OpenCode, and more.**

You ask. Your assistant does the work, delegates only what earns it, and checks the result.

[Quick Start](#quick-start) · [How it works](#how-it-works) · [Why this design](#why-this-design) · [Installation](#installation-reference)

<picture>
  <source media="(prefers-color-scheme: dark)" srcset=".github/assets/strip-dark.svg">
  <img src=".github/assets/strip-light.svg" alt="Pixel art: the main robot walks the whole way itself, summoning a researcher (who reads a book) and a builder (who swings a hammer) with a magic spark when it needs them; at the end a reviewer somersaults in and inspects the work, the main robot looks back, the builder runs over and makes a final adjustment with a wrench, the reviewer approves, and everyone celebrates" width="860">
</picture>

</div>

Shaped by published research and guidance from Anthropic, Cognition, and recent multi-agent studies ([evidence](#why-this-design)).

- **Lean instructions.** A short policy that states intent, rather than a long rulebook.
- **Subagents where they pay off.** One agent per role sounds powerful, but it costs more, extra agents can lower quality, and every handoff loses context. The main assistant plans and builds; subagents take broad research, large self-contained parts, and parallel work whose decisions are already made, so the plan stays in one clean context.
- **Independent review.** Non-trivial work gets a fresh reviewer that never saw how it was done, on a model at least as strong as the author.
- **Checks that actually run.** Checks run before work is called done, the deliverable is observed in use when safe, and a failing check is fixed in the work, not by loosening the test.
- **[Model routing](#model-routing).** Each subagent gets the model and effort its task needs, judged by cost per finished task, not per call.
- **Your skills, not specialist agents.** Expertise comes from skills, including your own, that the assistant and its subagents load as needed; in tests, specialist personas did not reliably improve accuracy.
- **Specs when they earn it.** Durable specs for work that must outlive the session, such as APIs and migrations; a short plan in chat otherwise.
- **Wiki for the why.** Code shows *what*; an optional wiki keeps decisions and conventions.
- **Autonomy with guardrails.** After you approve a plan it continues on its own, and stops only for irreversible, security-sensitive, or outward-facing actions, or a plan that no longer holds.

It works for anything with a result you can check, from a code change to a market report or a launch plan. It distributes skills and instructions, not a runtime: your AI tool supplies the models, tools, and subagents.

## Quick Start

You need a [target tool](#installer-targets), Bash, `curl`, and `unzip`.

> **Global install:** skills, three agent profiles, and shared instructions go into the selected tools' global configuration, affecting other projects too. The installer downloads current GitHub `main` archives, **even from a local checkout**; it does not install local edits. Review [the script](tools/install.sh) first; remote content can change.

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash
```

This command targets all detected tools. [Installer options](#installer-options) let you select tools. Agent files you created yourself are never overwritten.

Open a new session with your tool's main assistant and ask for an outcome. You do not need a wiki or a spec to start.

## How it works

1. **You ask for an outcome.** Small work just gets done.
2. **You agree on larger work.** For larger or riskier work, you approve the outcome, the checks that will prove it, and the plan; a written spec only if that agreement must outlive the session.
3. **It works on its own.** No check-ins: it delegates research or large parts when they earn it, decides what the plan leaves open, and asks only before irreversible, security-sensitive, or outward-facing actions such as publishing or merging, or when the plan no longer holds.
4. **You get a verified result.** The checks it ran and their results, the independent review, the choices it made for you, and anything it could not verify. It never drops a requirement to save work.

### Agent profiles

Subagents run under one of three profiles. The main assistant runs under none: it builds and researches itself, loading the same `build` skill as the `builder`.

| Profile | Role |
|---|---|
| `builder` | Owns one self-contained scope end to end: implementation, tests, docs |
| `reviewer` | Checks someone else's work with a fresh context; read-only except running checks |
| `researcher` | Answers factual questions read-only except running checks, with citations and no recommendations |

Profiles are defined by tools, permissions, and return shape, not by profession ([why](#why-skills-instead-of-specialist-agents)).

### Optional project knowledge

- **Wiki:** ask to initialize one; installation never creates it. Agents read it without a skill; the [wiki skill](templates/skills/wiki/SKILL.md) handles writing and maintenance.
- **Specs:** [spec](templates/skills/spec/SKILL.md) manages plans under `specs/`, with your confirmation before creation.

## Model routing

The [orchestration skill](templates/skills/orchestrate/SKILL.md#routing) sets model and effort on every subagent dispatch, and the shared instructions require it even when that skill is not loaded; agent profiles carry none. Work maps to three tiers in the main assistant's model family:

- **light:** reading and running only, with mechanically checkable results (search, summaries, extraction, test triage).
- **scoped:** implementation whose decisions are already made (a plan or spec task, a fix whose cause is known).
- **standard:** the default for everything else, including reviews; costly design decisions and hard investigations get one effort level more.

| Family | Light | Scoped | Standard | Above standard |
|---|---|---|---|---|
| Claude | Haiku, `medium` | Sonnet, `medium` | Opus, `medium` | Fable, `high` |
| OpenAI | Luna, `high` | Terra, `medium` | Sol, `medium` | Astra, `medium` |
| Gemini | Helium, `low` | Helium, `high` | Neon, `high` | Carbon, `medium` |

The start efforts follow each provider's guidance for agentic work; [official references](wiki/records/research/20261220-model-provider-guidance.md) lists the sources. Other families keep the current model and vary only effort (`low`, `medium`, `high`). If your tool does not offer a tier's model, the next tier up that it offers is used. Models above standard and fast/pro variants are used only when you ask; a `## Model routing` section in your instruction file counts as asking.

**Main assistant model.** The main assistant's own model never changes: you choose it. Run it on your family's standard model (Opus, Sol, Neon) or above. It plans, integrates, and does most work itself, and routing, retries, and the reviewer floor assume it is at least as strong as the standard tier. Choose the model above standard (Fable, Astra, Carbon) for sessions that need it: hours-long autonomous work, multistep research, or tasks where the standard model at its highest effort falls short. Per token it costs more (Fable 2x Opus, Astra 4x Sol, Carbon about 1.3x Neon), reviews of its work run on it too, and access can depend on your plan or data-retention terms.

To override, tell the assistant in chat, or add a `## Model routing` section to the project's instruction file (e.g., `AGENTS.md`, `CLAUDE.md`, `GEMINI.md`) or to your global instruction file outside the managed block; the project section wins:

```markdown
## Model routing

- standard: Fable
- light: Sonnet, effort high
```

Chat instructions win over this section; anything it omits uses the defaults. The assistant offers once to record a lasting chat override there. For Copilot, keep overrides out of its dedicated instructions file, which reinstalling replaces in full.

## Why this design

### Why the main assistant executes, and when it delegates

An earlier version delegated every task to specialist subagents. In our own session logs, subagents then made up 86% of the cost, each starting with a median of about 55k tokens of context. Published studies point the same way:

- **Parallel subagents rarely pay off when building code.** Building whole repositories, they gained 1–5 points at 2.6–3.8x the cost; at equal cost on randomly drawn tasks, a single agent matched or beat them, with gains mainly on hard tasks ([Lyu et al.](https://arxiv.org/abs/2611.33893)).
- **Parallel work can hurt.** Claude Code with dynamic parallel subagents lost 24 points on a SWE-bench Verified subset ([Li et al.](https://arxiv.org/abs/2610.10263)).
- **Extra agents help less once one agent does well.** Past about 45% single-agent accuracy, adding agents tended to make results worse; on a sequential planning benchmark, multi-agent setups lost 39–70% ([Kim et al.](https://arxiv.org/abs/2512.08296)).
- **Every handoff loses information.** Anthropic's guidance for its platform agents is to fold subagents into the main loop and split by context, not specialty ([Anthropic](https://claude.com/resources/articles/building-agents-when-to-fold-subagents-into-your-main-agent-loop), [Cognition](https://cognition.com/blog/dont-build-multi-agents)).

Delegation does pay off in two cases:

- **Broad work with disposable context.** Anthropic's multi-agent research system beat a single agent by 90% on breadth-first research, using about 15x the tokens of a chat ([Anthropic](https://www.anthropic.com/engineering/multi-agent-research-system)); long tasks made of complementary parts also gained ([Li et al.](https://arxiv.org/abs/2610.10263)).
- **Review.** A review in a fresh context beat a second review in the same context, though not significantly better than a single same-context review ([Song](https://arxiv.org/abs/2603.12123)), and a reviewer weaker than the author made the code worse ([Xiang et al.](https://arxiv.org/abs/2607.21656)). So every non-trivial delivery gets one fresh, independent review, which only you can waive, on a model no weaker than the strongest one that did the work; a same-context pass stands in only when subagents are unavailable, and is reported as such.

### Why skills instead of specialist agents

We favor one general agent that loads the right expertise over a roster of specialists. The evidence is indirect:

- Specialist personas did not reliably improve factual accuracy ([Wharton](https://arxiv.org/abs/2512.05858)).
- Curated skills raised task success from 24% to 41% across 11 domains, least in software engineering ([SkillsBench](https://arxiv.org/abs/2602.12670), v1).
- Anthropic engineers argue for packaging domain expertise as skills instead of rebuilding an agent per domain ([Don't Build Agents, Build Skills Instead](https://ai.engineer/talks/agent-skills)).

Review and delegation still cost time and tokens; savings vary with the task, models, and host tool. Most of these studies are small, and some were read only in part; the [research notes](wiki/records/research/20261204-delegation-sources.md) list each source with its caveats, and the [design decision record](wiki/decisions/0008-direct-execution-and-role-profiles.md) explains the choice.

## Installation reference

Reinstalling updates the shared policy, overwrites matching skill files and the agent profiles it installed, and removes retired skill paths listed in the installer. Instructions outside that policy are preserved, except in Copilot’s dedicated instructions file, which is replaced in full.

### Installer options

| Flag | Description |
|---|---|
| `--antigravity`, `--claude`, `--codex`, `--copilot`, `--grok`, `--opencode` | Select target tools. |
| `--all` | Select all detected tools; the noninteractive default. |
| `--list` | Download and list skills without installing. |
| `--help`, `-h` | Show help without downloading archives. |

For example, select OpenCode only:

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/install.sh | bash -s -- --opencode
```

An interactive terminal run without flags offers a selection menu; explicit tool flags or `--all` bypass it.

### Installer targets

These are installer destinations, not an end-to-end compatibility guarantee.

| Tool | Skills | Agent profiles | Boot policy |
|---|---|---|---|
| Antigravity | `~/.gemini/config/skills/` | `~/.gemini/config/agents/<name>.md` | `~/.gemini/GEMINI.md` |
| Claude Code | `~/.claude/skills/` | `~/.claude/agents/<name>.md` | `~/.claude/CLAUDE.md` |
| Codex | `~/.agents/skills/` | `~/.codex/agents/<name>.toml` | `~/.codex/AGENTS.md` |
| Copilot | `~/.copilot/skills/` | `~/.copilot/agents/<name>.agent.md` | `~/.copilot/instructions/agents-workspace.instructions.md` |
| Grok Build | `~/.grok/skills/` | `~/.grok/agents/<name>.md` | `~/.grok/AGENTS.md` |
| OpenCode | `~/.config/opencode/skills/` | `~/.config/opencode/agents/<name>.md` | `~/.config/opencode/AGENTS.md` |

`$GROK_HOME` overrides Grok's base directory; `$CODEX_HOME` overrides Codex's boot-policy and agent directories, not its skills path.

<details>
<summary>Host limits</summary>

Claude Code blocks nested subagents and edits for read-only profiles, and preloads each profile's skill; OpenCode 2 denies edits to `reviewer` and `researcher` through a `permissions` list; Copilot limits `researcher` to read and search tools, so there it cannot run checks; send check runs to a `builder` told not to edit. Codex cannot make a custom agent read-only, and Grok documents no agent fields, so there the rule rests on the profile and boot policy text.

</details>

### Removing everything

[`tools/uninstall.sh`](tools/uninstall.sh) removes what agents-workspace installs in every tool: its skills, its agent profiles, and the managed boot-policy block. Your own skills, agents, and instructions outside the managed block stay; an instruction file left empty is deleted. Removal is permanent, so list what it would remove first:

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/uninstall.sh | bash -s -- --dry-run
```

Then remove:

```bash
curl -sL https://raw.githubusercontent.com/wcgomes/agents-workspace/main/tools/uninstall.sh | bash
```

### Using local edits

To use checkout edits instead of remote `main`, copy the [skill sources](templates/skills/) to your tool's skills directory above. Merge the managed block from [the boot-policy template](templates/AGENTS.md) into its instruction file, preserving unrelated content; append it if no block exists. Adapt to the host's file format. Agent profiles in [templates/agents](templates/agents/) need your tool's agent format; see the installer's `render_agent`.

## Further reading

- [Boot policy](templates/AGENTS.md): session roles, working defaults, the main session's routes and review points, the dispatch guard, and autonomy.
- [Build](templates/skills/build/SKILL.md) and [review](templates/skills/review/SKILL.md): the procedures the main assistant and subagents share; [finding resolution](templates/skills/review/references/resolution.md).
- [Orchestration](templates/skills/orchestrate/SKILL.md): when and how to delegate, handoffs, model routing, multi-task plans, the work ledger, and evidence.
- [Contributor guidance](AGENTS.md): maintaining this distribution rather than installed copies.
