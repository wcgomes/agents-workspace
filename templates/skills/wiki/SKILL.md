---
name: wiki
description: Use to read, set up, update, reorganize, or lint a project wiki/ ("what does the wiki say about X", "check the wiki before planning", "set up a wiki", "add this to the wiki"). Also use after reviewed non-trivial work surfaced a user correction, new decision/convention/constraint/pattern, stale or contradicted wiki content, a durable discovery, or tacit knowledge after a spec archive. Read-only unless edits are explicitly requested or scoped. Automatic use requires an identified task project with root wiki/, never inferred from cwd alone in standalone chat.
---

# Wiki

Consultation → post-review ingest evaluation → conditional ingestion → setup, maintenance, and lint. Paths refer to the identified project, not an unrelated cwd. The wiki exists to eliminate exploration or narrow it to relevant context.

## Write Permission

Read-only by default: never create, edit, reorganize, or ingest. Edits are allowed only on an explicit wiki request, the main session's post-review Learn step, or a delegated handoff whose scope includes the wiki; otherwise subagents at most return one `Durable discovery:` line. Consultation does not replace post-task ingest evaluation.

Before any ingest evaluation, read and apply [references/ingest.md](references/ingest.md) in full; its HARD-GATE makes evaluation mandatory once entered. Before any wiki edit, apply [references/maintenance.md](references/maintenance.md).

## Boundaries

- Explicit requests need no gate. Use the identified project or explicit target; clarify if needed.
- The main session consults the wiki first, before other lookups: the index plus only planning-relevant pages. Pass task-critical context in handoffs.
- Subagents consult for execution detail. The handoff stays primary; consultation never expands scope or authorizes edits.
- The wiki is descriptive. It never overrides the handoff, applicable specs, or current source artifacts. Surface conflicts; never silently prefer the wiki.

## Navigation

1. Read `wiki/index.md` first. If absent, proceed without wiki context; never create it.
2. Pick the most relevant page or folder `index.md` by keywords and descriptions.
3. Follow folder indexes. Load only task-relevant pages, never broad or unrelated areas.
4. Stop at sufficient context. On a missing link or no matching entry, report material gaps. Never invent knowledge or repair the wiki. Further exploration follows existing scope rules.

## Routing

| Task | Read |
|---|---|
| Setup, add/update/reorganize/remove, lint, language and prose rules | [references/maintenance.md](references/maintenance.md) |
| Post-review ingest evaluation and conditional ingestion | [references/ingest.md](references/ingest.md) |
| Folder layout | [references/structure.md](references/structure.md) |
