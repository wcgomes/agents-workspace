# Delegation Research: When to Keep Work in the Main Agent

Sources read on 2026-12-04 to decide when the main session keeps work and when it delegates to subagents. Informs [ADR 0010](../../decisions/0010-tier-aware-delegation.md) and the `orchestrate` skill's delegation and routing rules.

## Sources

- [Claude Code: Subagents](https://code.claude.com/docs/en/sub-agents)
- [Building agents: when to fold subagents into your main agent loop](https://claude.com/resources/articles/building-agents-when-to-fold-subagents-into-your-main-agent-loop) (Anthropic, 2026-10-22)
- [How we built our multi-agent research system](https://www.anthropic.com/research/multi-agent-research-system) (Anthropic, 2025-06-13)
- [Building effective agents](https://www.anthropic.com/research/building-effective-agents) (Anthropic)
- [Don't Build Multi-Agents](https://cognition.com/blog/dont-build-multi-agents) (Cognition, 2025-06-12)

## Summary

| Source | Key point |
|---|---|
| Claude Code (subagents) | Delegate when a side task would flood the main conversation with searches, logs, or files you won't revisit. Keep in main for back-and-forth, phases that share much context (plan, implement, test), quick changes, or when latency matters. |
| Fold subagents (Anthropic, Oct 2026) | A single agent with skills often wins on quality, cost, and latency. Keep a subagent only for measured context-bloat loss, parallel work with disposable context, or tool-selection confusion. Split by context, not specialty. Every handoff loses information. |
| Multi-agent research system | Beat a single agent by 90% on broad, parallel research, at about 15x the tokens of chat. Fits poorly when context is shared or dependencies are many, which includes most coding. Delegations need an objective, an output format, and clear limits; results go to files and the agent returns a reference. |
| Building effective agents | Start simple; add complexity only when it demonstrably improves outcomes. Orchestrator-workers fits when subtasks can't be predicted. Errors compound across steps. |
| Cognition | Every action carries implicit decisions, and conflicting decisions produce bad results. Parallel subagents writing code produce incompatible parts. The acceptable use is Claude Code's: subagents answer a well-defined question and don't write code in parallel. |
