# Architecture

> System structure: this repository is a **template distribution**. Runtime lives in consumer workspaces + global skill installs.

## Two contexts

| Context | What is "live" |
|---|---|
| **Distribution repo** (agents-workspace) | Root meta `AGENTS.md`, this `wiki/`, source under `templates/` |
| **Consumer session** | Tool global boot policy (from install), local `wiki/`, skills from global install |

`templates/` is source for install — not the operational contract until installed.

## Layers

```
┌─────────────────────────────────────────────────────┐
│  Consumer Workspace                                 │
│  ├── wiki/              (local knowledge)           │
│  ├── .agents/skills/    (workspace-local skills)    │
│  └── (optional project AGENTS.md / CLAUDE.md)       │
└──────────────────────┬──────────────────────────────┘
                       │ loads skills + boot policy from
                       ▼
┌─────────────────────────────────────────────────────┐
│  Global Installation                                │
│  ├── skills/ (per tool)                             │
│  │   ├── build/, review/, orchestrate/, wiki/, ...  │
│  ├── agents/ (per tool): builder, reviewer,         │
│  │   researcher in the tool's native format         │
│  └── boot policy (per tool, marker-upsert)          │
│      Gemini   ~/.gemini/GEMINI.md                   │
│      Claude   ~/.claude/CLAUDE.md                   │
│      Codex    ~/.codex/AGENTS.md                    │
│      Copilot  ~/.copilot/instructions/...           │
│      Grok     ~/.grok/AGENTS.md                     │
│      OpenCode ~/.config/opencode/AGENTS.md          │
└──────────────────────┬──────────────────────────────┘
                       │ install.sh copies from
                       ▼
┌─────────────────────────────────────────────────────┐
│  Distribution repo (agents-workspace)               │
│  ├── AGENTS.md              (meta — this repo only) │
│  ├── wiki/                  (product knowledge)     │
│  ├── tools/install.sh                               │
│  └── templates/                                     │
│      ├── AGENTS.md          (boot-policy template)  │
│      ├── skills/            (skill source of truth) │
│      └── agents/            (agent profile sources) │
└─────────────────────────────────────────────────────┘
```

## Data flow (consumer session)

1. **User** makes a request in a consumer workspace; the agent they talk to is the main session unless the initial task starts with `Session type: DELEGATED`.
2. **Context:** when the project has a root `wiki/`, any session that needs project context starts at `wiki/index.md` before exploring broadly and opens only relevant pages, without loading a skill; the main session reads only what it needs to size the work and defines done criteria.
3. **Route:** trivial work is done directly with self-verification; standard work is planned briefly and executed; work needing alignment agrees the outcome, the checks that will prove it, and the plan with the user first, through `spec-builder` only when the agreement must outlive the session.
4. **Execute:** the main session works directly with `build` by default and delegates a self-contained scope only for large disposable context, parallel parts, or independent review (a cheaper routing tier adds weight; a spec's `tasks.md` marks the tier of each delegated task), to the `builder`, `researcher`, or `reviewer` profile. Before the first delegation, and for multi-task plans, it loads `orchestrate` (delegation rules, handoff, model routing, work ledger).
5. **Review:** checks run on every change; fresh `reviewer`s (with `review`) check work once at delivery, on a model no weaker than the author's and sized to the work, and earlier only when a later fix would cost more than reviewing now, and the main session confirms findings before sending fixes to the scope's builder.
6. **Learn and deliver:** for gated non-trivial work, after review, five boot-policy triggers decide whether to apply the `wiki` ingest procedure once through one serialized writer; the main session then reports changes, checks, rulings, and wiki pages changed.

Without subagent support, the main session does all work itself, reviews in a separate pass with `review`, and reports independent review as `not run`. Rationale: [ADR 0004](decisions/0004-serialized-post-review-wiki-ingestion.md), [ADR 0005](decisions/0005-skill-independence-and-lean-coordination.md), [ADR 0006](decisions/0006-single-wiki-skill-and-retired-skills.md), [ADR 0008](decisions/0008-direct-execution-and-role-profiles.md), [ADR 0009](decisions/0009-skill-free-wiki-reading.md), [ADR 0010](decisions/0010-tier-aware-delegation.md), [ADR 0011](decisions/0011-review-attention-and-orchestrate-disclosure.md), [ADR 0012](decisions/0012-lean-intent-first-instructions.md), [ADR 0013](decisions/0013-honest-checks-and-agreed-verification.md), [ADR 0014](decisions/0014-three-tiers-and-per-model-effort.md).

## Component relationships

| Component | Location | Function | Editable? |
|---|---|---|---|
| Root `AGENTS.md` | Distribution repo root | Meta for developing the distribution | Yes — keep short |
| `templates/AGENTS.md` | Distribution `templates/` | Boot-policy template | Yes — source; remind re-install |
| Installed boot policy | Per-tool global instruction file | Live boot policy | **No** managed block — re-run `install.sh` |
| `templates/skills/` | Distribution | Versioned skill source | Yes — source of truth |
| `templates/agents/` | Distribution | Agent profile source (`builder`, `reviewer`, `researcher`) | Yes — source of truth |
| Installed agent profiles | Per-tool agent dirs | Runtime copies in native format | **No** — re-run `install.sh` |
| Installed skills | `~/.config/opencode/skills/` (etc.) | Runtime artifacts | **No** — re-run `install.sh` |
| `wiki/` | Each workspace (incl. this repo) | Local knowledge | Yes — gated ingestion or explicit request |
| `.agents/skills/` | Consumer workspace | Agent-created local skills | Yes |

## Skill discovery

Skills load on demand, in three stages:

1. **Discovery** (~100 tokens) — `name` + `description` at startup
2. **Activation** (< 5000 tokens) — full `SKILL.md` when task matches
3. **Resources** (on demand) — `scripts/`, `references/`, `assets/` when referenced

## Supported platforms

| Platform | Skills Path | Agents Path |
|---|---|---|
| Antigravity | `~/.gemini/config/skills/` | `~/.gemini/config/agents/` |
| Claude Code | `~/.claude/skills/` | `~/.claude/agents/` |
| Codex | `~/.agents/skills/` | `${CODEX_HOME:-~/.codex}/agents/` |
| Copilot | `~/.copilot/skills/` | `~/.copilot/agents/` |
| Grok Build | `${GROK_HOME:-~/.grok}/skills/` | `${GROK_HOME:-~/.grok}/agents/` |
| OpenCode | `~/.config/opencode/skills/` | `~/.config/opencode/agents/` |
