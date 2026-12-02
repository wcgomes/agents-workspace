# Wiki Maintenance Rules

## Design Principle

> **Language:** English unless explicitly requested otherwise or the existing wiki uses another language.
> **Prose:** Single-line paragraphs, no hard-wrapping, preambles, or filler.

Every line costs context: short bullets, clear headings, one topic per file. Keep only precise future-useful guidance; dense patterns, conventions, and examples are welcome. `index.md` is the required routing map: it links pages and child indexes as `.md` files, never folders, under the contract below.

Apply the [workspace-is-memory principle](../SKILL.md#principle): link to sources rather than restate what the workspace shows quickly; preserve maps, rationale, and non-obvious relationships that materially reduce exploration.

### Index Entry Contract

An `index.md` may contain only its title, optional short group headings, and entries in this exact one-line shape:

`- [Page title](relative/path.md) — keyword-1, keyword-2 — Description of 12 words or fewer.`

Each entry: one physical bullet, exactly one `.md` link, 2–5 short retrieval keywords in an unlabeled segment, description ≤12 words; separate all three segments with em dashes. Route, never summarize: no architecture, exhaustive behavior, changelog/spec inventories, test/run instructions, rationale, examples, or linked-page duplication. Put qualifying detail on the page; otherwise omit.

**No raw data:** logs, stack traces, command output, API responses, dumps are ephemeral. Distill learning/patterns/decisions: "X error happens when Y", not its log.

**Date-bound artifacts:** retain worthwhile incidents/research/audits/meetings/reviews in `wiki/records/` with `YYYYMMDD-` filenames (e.g., `wiki/records/incidents/20260110-pg-outage.md`).

## Setup

Create `wiki/` only on an explicit setup or creation request, never during automatic reading or ingest evaluation. Create `wiki/index.md` first. Broad setup splits by context, not specialty: research the workspace first (delegated when broad), write the pages in one serialized stream, then have an independent review check consistency.

## Wiki Structure

Read [structure.md](structure.md) when creating folders or choosing a layout.

Adapt folders for projects/features/WIP/useful groupings. One topic per file, one concept per folder; stay shallow.

Every new content folder (including intermediate/`records/` folders) needs parent-linked `index.md`, never a folder link. Each index lists only local pages (not itself) and immediate child indexes, never repeated descendant inventories. Every page must be reachable from `wiki/index.md`; root pages link directly there.

Apply the Index Entry Contract to new indexes and new or changed entries. Editing an entry does not authorize migrating the rest of a legacy index or reorganizing unrelated layouts.

Consider splitting when an index exceeds ~50 lines OR a topic group ~10 entries: move a coherent group to a subfolder; replace parent entries with its `index.md` link. Heuristics, not automatic reorganization; use judgment, stay shallow. New folders always need indexes regardless of size.

## Wiki Maintenance

Before editing, read the index and every page on the same topic. These criteria govern self-initiated edits; on an explicit request the request decides, and you warn rather than refuse when the content fails them.

- **Add:** only new, unambiguous, reusable, uncovered knowledge worth context/maintenance cost.
- **Update:** materially clarify durable knowledge, complete useful rules, reduce misleading/stale guidance.
- **Reorganize:** merge/rename/move/split oversized or mixed topics for material compactness/retrieval/context benefit; update all navigation/references.
- **Remove:** delete/consolidate pages/sections to materially reduce ambiguity/noise/context/contradiction/duplication/obsolescence; update/remove index and related-page references.

### Lint

When the wiki changes, check affected content and navigation for:
- stale references
- index links point to `.md` files, not folders
- every new content folder, including intermediate groups and `records/` folders, has `index.md` linked from its parent index
- new-folder indexes and updated parent entries list local pages and immediate child indexes, never descendant page lists
- new indexes and new or changed entries satisfy the Index Entry Contract
- pages affected by the change are reachable from `wiki/index.md` directly or through folder indexes
- indexes past the split heuristic (flag only)
- contradictory guidance across pages

Fix introduced inconsistencies. Report inherited violations; repair or migrate unrelated content only when authorized.
