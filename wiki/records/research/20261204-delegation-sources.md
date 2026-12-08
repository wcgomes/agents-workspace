# Delegation Research: When to Keep Work in the Main Agent

Sources read on 2026-12-01 (studies, frameworks, own session logs) and 2026-12-04 (practitioner guidance) to decide when the main session keeps work and when it delegates to subagents. Informs [ADR 0008](../../decisions/0008-direct-execution-and-role-profiles.md), [ADR 0010](../../decisions/0010-tier-aware-delegation.md), and the `orchestrate` skill's delegation, review, and routing rules.

## Studies

| Study | Finding | Supports | Caveats |
|---|---|---|---|
| [When Are Parallel Subagents Effective for Coding?](https://arxiv.org/abs/2611.33893) (Lyu, Yin, Zhang) | Parallel subagents gained 1-5 points at 2.6-3.8x the cost (NL2Repo, ProgramBench); at equal cost on randomly drawn tasks a single agent matched or beat them. Cheaper-model subagents scored below the single agent. Gains concentrate on hard tasks and shrink with each model generation. | Main executes by default; parallelism only for hard, modular work; cheap subagents are not cheaper by principle. | Repository construction only; 1-3 runs per cell; correlational; most figures read through a fetch summary. On 16 hard tasks parallel gained +8.8 points at +275% cost. |
| [When Sub-Agents Work in Parallel](https://arxiv.org/abs/2610.10263) (Li, Li, Jiang, Lou) | 354 tasks: tokens 1.4-3.3x; up to +14.3 points on long, complementary tasks; Claude Code lost 24 points on SWE-bench Verified with dynamic concurrency. 33% of failures were shared state and merges. | Delegate by task shape, not by default; no parallel writers on shared state. | Read partly through a fetch summary. |
| [Towards a Science of Scaling Agent Systems](https://arxiv.org/abs/2512.08296) (Kim et al., Google/MIT) | 260 configurations: once a single agent exceeds ~45% accuracy, more agents give negative returns (a data-derived, not universal, threshold); on one sequential planning benchmark (PlanCraft) multi-agent systems lost 39-70%; independent agents amplify errors 17x. | Main executes by default; sequential work stays with one agent. | Wide confidence intervals per cell. |
| [Single-Agent LLMs Outperform Multi-Agent Systems on Multi-Hop Reasoning Under Equal Thinking Token Budgets](https://arxiv.org/abs/2604.02460) (Tran, Kiela) | At a fixed reasoning-token budget, a single agent matches or beats multi-agent systems on multi-hop reasoning. | Background for main as default executor. | Abstract only; not about coding. |
| [Cross-Context Review](https://arxiv.org/abs/2603.12123) (Song) | Review in a fresh session beat a second review in the same session (F1 28.6 vs 21.7); it did not significantly beat a single same-session review. | Fresh reviewer at delivery; one review round, not repeated same-context rounds. | 30 artifacts, injected errors, one model. |
| [Cross-Model LLM Code Review](https://arxiv.org/abs/2607.21656) (Xiang et al.) | A weaker reviewer lowered a stronger author's pass rate by 8.6 points; a stronger reviewer raised a weaker author's by 18.1. | Review at the work's tier or above, never light. | One model pair; static review only. |
| [A Gated Spec-Driven Workflow](https://arxiv.org/abs/2611.05094) | Re-reviews took 49.8% of reviewer tokens by one measure and 75.3% by another (the paper does not reconcile them); 51 re-reviews went beyond what the workflow asked for. | Cap re-review to fixes of blocker and major findings. | Authors are the only users; no control. |
| [Expert Personas Don't Improve Factual Accuracy](https://arxiv.org/abs/2512.05858) (Wharton) | Expert personas did not reliably improve accuracy on GPQA and MMLU-Pro. | Role profiles by tools and permissions, not profession. | Search snippet only; not about code. |
| [SkillsBench](https://arxiv.org/abs/2602.12670) | Curated skills raised success from 24.3% to 40.6% across 11 domains; software engineering gained least (+4.5 points); self-generated skills lost 1.3 points; 16 of 84 tasks got worse. | One general agent with few, curated skills instead of specialist agents (indirect: no specialist-agent arm). | v1 figures (v4: 87 tasks, 8 domains, 33.9% to 50.5%); terminal tasks only; no length-matched baseline; read partly through a fetch summary. Counter-evidence for coding: [SWE-Skills-Bench](https://arxiv.org/abs/2603.15401) found +0.34 points, with 92 of 98 skills ineffective. |

## Practitioner Guidance

- [Claude Code: Subagents](https://code.claude.com/docs/en/sub-agents) and [Best practices](https://code.claude.com/docs/en/best-practices)
- [Building agents: when to fold subagents into your main agent loop](https://claude.com/resources/articles/building-agents-when-to-fold-subagents-into-your-main-agent-loop) (Anthropic, 2026-10-22)
- [How we built our multi-agent research system](https://www.anthropic.com/engineering/multi-agent-research-system) (Anthropic, 2025-06-13)
- [Building effective agents](https://www.anthropic.com/research/building-effective-agents) (Anthropic)
- [Harness design for long-running apps](https://www.anthropic.com/engineering/harness-design-long-running-apps) (Anthropic, 2026-03-24)
- [Don't Build Multi-Agents](https://cognition.com/blog/dont-build-multi-agents) (Cognition, 2025-06-12)
- [Don't Build Agents, Build Skills Instead](https://ai.engineer/talks/agent-skills) (Barry Zhang and Mahesh Murag, Anthropic, AI Engineer Code 2025; full transcript read 2026-12-08)

| Source | Key point |
|---|---|
| Claude Code (subagents, best practices) | Delegate when a side task would flood the main conversation with searches, logs, or files you won't revisit, for independent parallel work, and for a reviewer who has not seen how the work was done. Keep in main for back-and-forth, phases that share much context (plan, implement, test), quick changes, or when latency matters. |
| Fold subagents (Anthropic, Oct 2026) | A single agent with skills often wins on quality, cost, and latency. Keep a subagent only for measured context-bloat loss, parallel work with disposable context, or tool-selection confusion; verification is a good subagent use. Split by context, not specialty. Every handoff loses information. Targets customer-facing agents, not coding; used as a decision criterion, not as proof. |
| Multi-agent research system | Beat a single agent by 90% on broad, parallel research, at about 15x the tokens of chat. Fits poorly when context is shared or dependencies are many, which includes most coding. Delegations need an objective, an output format, and clear limits; results go to files and the agent returns a reference. |
| Building effective agents | Start simple; add complexity only when it demonstrably improves outcomes. Orchestrator-workers fits when subtasks can't be predicted. Errors compound across steps. |
| Harness design | A full planner-builder-evaluator harness cost over 20x a solo run; worth it only when the task is beyond what the model does reliably solo. The evaluator moved to a single pass at the end. |
| Cognition | Every action carries implicit decisions, and conflicting decisions produce bad results. Parallel subagents writing code produce incompatible parts. The acceptable use is Claude Code's: subagents answer a well-defined question and don't write code in parallel. |
| Build skills, not agents (Anthropic talk) | Stop rebuilding an agent per domain: a general agent loop with a file system, MCP servers, and a library of skills loaded at runtime gains domain expertise ("brilliant, but they lack expertise"). No measurements, and no claim about subagents; supports the general-agent-with-skills model, not "agents are dead". |

## Own Session Logs

Local Claude Code logs, 2026-10-30 to 2026-12-01, under the earlier delegate-everything policy; figures are in [ADR 0008](../../decisions/0008-direct-execution-and-role-profiles.md). Subagents were 86% of cost at a median startup of ~55k tokens each, and 44% of first independent reviews found a blocker or major issue (regex-classified, unvalidated).

## Excluded

Read but not used as evidence for delegation: other skill benchmarks and the `AGENTS.md` studies (they inform skill and policy size, not delegation), spec-driven development benchmarks by vendors of competing tools (conflicts of interest, small samples), loop-engineering surveys (no quality or cost measures), and the [advisor strategy](https://claude.com/resources/articles/the-advisor-strategy) (ADR 0010 cites it for model tiers only).
