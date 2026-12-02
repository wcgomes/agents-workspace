# <HARD-GATE> Post-Review Ingest Evaluation

This file owns the full ingest criteria. Enter it after review, before the final response, when the boot policy's Learn (pre-check) step is positive, or on an explicit request to capture what work surfaced. Once loaded, evaluation is mandatory; writing is optional. An explicit request to add, change, or remove specific content is not an ingest evaluation: the request decides what to write under [maintenance.md](maintenance.md).

A **durable discovery** is a workspace-specific fact, decision, constraint, correction, or reusable pattern stable enough to improve future work. Durability alone does not qualify. It must add material net value after organization, upkeep cost, ambiguity, and duplication. Never add requested task artifacts or generic, low-value, ambiguous, redundant, transient, or already-captured information.

Evaluate reviewed artifacts and outcomes, verification evidence, user corrections, and any subagent `Durable discovery:` line, verified against the workspace before it is written:

1. Would adding an uncaptured workspace-specific decision, convention, constraint, correction, or stable reusable pattern, one a reader cannot verify quickly in the workspace ([principle](../SKILL.md#principle)), materially improve future decisions or actions?
2. Would revising or removing existing content materially reduce staleness, ambiguity, noise, duplication, contradiction, or future context cost?
3. After a spec is archived, would tacit or workspace-specific knowledge not in the spec, or a pointer to it, materially help future work? Restating or syncing the archived contract does not qualify.

Any clear YES → conditional ingestion. All NO, uncertain, or marginal → no write and no further dispatch.

**Examples:**
- Qualifies: "Run the schema migration before seeding; the seed script fails silently otherwise." The ordering constraint is not visible in either script.
- Does not qualify: "Tests run with `npm test`." It is already visible in the package manifest.

Positive ingestion: consolidate all discoveries into **one serialized stream** owned by a single writer (the main session or one delegated builder); never use parallel writers. The writer deduplicates, decides add/update/remove edits, keeps navigation compliant under [maintenance.md](maintenance.md), and lints; it never alters original deliverables. A no-write return is valid if closer inspection finds no material net value. The main session checks it before responding: against the [Lint](maintenance.md#lint) list when it wrote it, the diff when a builder did. On a failed check or non-complete status, retry or correct within the same stream, at most three rounds; report unresolved work, never drop it.

Skip redundant ingestion if reviewed deliverables already capture the knowledge, navigation, and consistency correctly. Ingestion never replaces broad [Setup](maintenance.md#setup).

**Wiki vs specs:** specs are workspace memory under the [principle](../SKILL.md#principle): link the contract, never copy or paraphrase it. On conflict the contract wins: delete or shrink wiki restatements, never sync a mirror. The wiki owns durable descriptive knowledge; skills own procedures.

**Wiki vs skill:** the wiki is declarative: what is true or decided in the workspace. Skills are recurring multi-step procedures improved by instruction. Only for clearly procedural AND recurring content, ask: "This reads like a procedure. Turn it into a reusable skill, or keep it in the wiki?" Never create the skill; the user decides. Check existing skills first; adapt, don't duplicate. Skills may consult wiki context at runtime but keep their procedures self-contained.
