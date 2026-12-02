# ADR 0010: Tier-aware delegation and researcher checks

## Status

Accepted (2026-12-02). Amends [ADR 0008](0008-direct-execution-and-role-profiles.md) (delegation weighing; `researcher` permissions) and the spec `tasks.md` executor marks.

## Context

After ADR 0008, the main session did most work itself, as intended. Model routing applied only after a decision to delegate, so a main session on the strongest model also did light-tier work (search, test triage, specified mechanical edits) at its own rate. A first version of this decision made a cheaper tier a delegation criterion of its own. Three independent reviews showed that under a deep-tier main model it covered nearly all standard work, so "delegate most work" was a valid reading, and its guards ("multi-step", "short handoff", "context already loaded") had no testable threshold.

External evidence pointed to where the tier decision belongs. Anthropic's [multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) (Opus lead, Sonnet subagents) beat a single Opus agent on parallel research but used about 15x the tokens of chat, and Anthropic notes that work sharing context or with many dependencies fits poorly. Claude Code's [`opusplan`](https://code.claude.com/docs/en/model-config) (strong model plans, cheaper model executes) and Anthropic's [advisor strategy](https://claude.com/blog/the-advisor-strategy) (cheap executor, strong advisor at decision points) both run the cheaper model on work whose hard decisions are already made. A spec's `tasks.md` already requires that a reader without the planning conversation could build from it, which is that condition.

The `researcher` was barred from commands that change state, so no read-only profile could run a suite and triage failures; a `builder` could, but carries `build` and edit rights that invite unrequested fixes.

## Decision

- **Without a spec, cost is a weight, not a criterion:** the delegation criteria stay context, volume, parallelism, and independent review. When one applies, a routing tier that maps, after overrides, to a cheaper model than the main session's adds weight to delegating, and only when the host can set the subagent's model. `orchestrate` holds the line and a situation-to-executor table; the boot policy keeps one sentence and a pointer.
- **With a spec, the plan decides the tier:** `tasks.md` marks each task's executor, and each `builder` task's tier (`light`, `standard`, `deep`), at planning time while the context is fresh. `main` marks work the main session keeps (depends on the planning conversation, integrates results, decides, needs the user, or is a small, localized change) and carries no tier, because the main session runs on the user's model. `orchestrate` follows the plan's executor and tier marks.
- **Escalation can return work:** if the retry ladder would map to the main session's own model, the main session takes the work back unless context or parallelism still justifies the subagent.
- **Not a specialty split:** a cheaper tier takes a whole self-contained part, never writing the tests or docs for work another agent does (stated in `orchestrate`'s Splitting).
- **Parallel writers may share a working copy:** when their files are disjoint and each runs only its scope's checks, commits nothing, and runs no copy-wide writes (installs, formatters, code generation, builds); the handoff states these limits, the main session runs the full suite after all return, and a subagent running a suite or build in that copy waits for the writers. Otherwise each gets a separate working copy (its own checkout folder, such as a git worktree) or they run one after another. The main session removes each separate copy once its changes are merged, asks the user before removing one whose changes were not merged, and reports any it keeps. "Working copy" avoids "workspace", which the templates use for the project itself, and "worktree", which is git-specific.
- **User owns the main model:** cost weight is relative to whatever model the user chose; no rule asks the main session to change or escalate its own model.
- **`researcher` may run checks** (tests, lint, type checks, builds) when safe, including the artifacts and caches they write, like `reviewer`. It still never edits files and gives no recommendations.

## Rationale

- Deciding the tier once, in the plan, is deliberate and reviewable; deciding it every turn by judgment is not.
- Light-tier cases (broad search, long suite triage, many-file mechanical edits) already meet a context or volume criterion, so cost as a weight keeps them cheap without widening delegation.
- Triage reported as failing tests with cited output is a factual question; the `researcher` return shape fits it and its tool limits keep it from fixing code.

## Consequences

- Copilot limits `researcher` to read and search tools, so there it cannot run checks; check runs go to a `builder` told not to edit, as `orchestrate`'s profile table says. The installer was not changed.
- Revisit with session-log data (main versus subagent cost, startup tokens per subagent) if cost or delegation volume moves the wrong way.
