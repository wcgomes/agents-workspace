---
name: wiki
description: "Use to write to a project wiki/: set up, add, update, reorganize, remove, or lint pages ('set up a wiki', 'add this to the wiki', 'clean up the wiki'). Also use after reviewed non-trivial work surfaced a user correction, new decision/convention/constraint/pattern, stale or contradicted wiki content, a durable discovery, or tacit knowledge after a spec archive. Reading the wiki needs no skill. Automatic use requires an identified task project with root wiki/, never inferred from cwd alone in standalone chat."
---

# Wiki

Post-review ingest evaluation → conditional ingestion → setup, maintenance, and lint. Paths refer to the identified project, not an unrelated cwd. The wiki exists to eliminate exploration or narrow it to relevant context.

## Principle

**The workspace is memory too.** Do not record what a reader can verify quickly (one search or one file read) in the workspace (code, configs, docs, specs, git history); it duplicates and goes stale. Link to it instead. Record what the workspace cannot say: rationale, rejected alternatives, invisible constraints, and maps that save broad exploration. Sources outside the workspace (tickets, chats, dashboards) can vanish; a decision recorded only there may go in the wiki with a link.

## Write Permission

Edits are allowed only on an explicit wiki request, the main session's post-review Learn step, or a delegated handoff whose scope includes the wiki; otherwise subagents at most return one `Durable discovery:` line. On the Learn path, write in one consolidated pass at the end of the work; never piecemeal during it.

Before any ingest evaluation, read and apply [references/ingest.md](references/ingest.md) in full; its HARD-GATE makes evaluation mandatory once entered. Before any wiki edit, apply [references/maintenance.md](references/maintenance.md).

## Boundaries

- Explicit requests need no gate. Use the identified project or explicit target; clarify if needed.
- The wiki is descriptive. It never overrides the handoff, applicable specs, or current source artifacts. Surface conflicts; never silently prefer the wiki.
- If `wiki/index.md` is absent, never create it outside an explicit setup request.

## Routing

| Task | Read |
|---|---|
| Setup, add/update/reorganize/remove, lint, language and prose rules | [references/maintenance.md](references/maintenance.md) |
| Post-review ingest evaluation and conditional ingestion | [references/ingest.md](references/ingest.md) |
| Folder layout | [references/structure.md](references/structure.md) |
