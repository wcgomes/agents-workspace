# Model Provider Guidance: Official References

Official pages read on 2026-12-20 to set routing tiers, models, and start effort. Informs [ADR 0014](../../decisions/0014-three-tiers-and-per-model-effort.md). Recheck at each provider release; lineups, prices, and defaults change often.

## Claude (Anthropic)

| Page | Used for |
|---|---|
| [Pricing](https://platform.claude.com/docs/en/about-claude/pricing) | Per-token prices; Haiku 5.5 costs 5x above 100k prompt tokens |
| [Models overview](https://platform.claude.com/docs/en/about-claude/models/overview) | Lineup, API default effort (Fable `high`, Opus `medium`, Sonnet `high`, Haiku `medium`); "start with Claude Opus 5.5 for most workloads" |
| [Choosing a model](https://platform.claude.com/docs/en/about-claude/models/choosing-a-model) | Use cases per model (Sonnet "well-scoped", Haiku "subagent tasks"); move to Fable only when Opus at `xhigh` or `max` falls short |
| [Optimizing for cost and intelligence](https://platform.claude.com/docs/en/about-claude/models/optimizing-for-cost-and-intelligence) | Cost per completed task; effort before switching models; retry rule (restore effort, else next tier at its default); Opus orchestrator with Sonnet subagents; Haiku coding subagents "an alternative to lowering effort, not better" |
| [Effort](https://platform.claude.com/docs/en/build-with-claude/effort) | Recommended levels: Sonnet `medium` for well-specified agentic coding; Haiku `medium` (at `low` it skips searches and checks in long agent prompts) |

## OpenAI

| Page | Used for |
|---|---|
| [Models](https://developers.openai.com/api/docs/models) and [pricing](https://developers.openai.com/api/docs/pricing) | Lineup and prices: Luna, Terra, Sol, Astra |
| [Model selection](https://developers.openai.com/api/docs/guides/model-selection) | "start with GPT-6.2 Sol at medium reasoning effort"; Terra at `medium` for "focused fixes you can verify"; fit order for software engineering |
| [Reasoning](https://developers.openai.com/api/docs/guides/reasoning) | Effort levels; "Treat reasoning.effort as a tuning knob, not the primary way to recover quality" |
| [Terra model page](https://developers.openai.com/api/docs/models/gpt-6.1-terra) and [Terra launch post](https://openai.com/index/introducing-gpt-6-1-terra/) | Terra default `medium`; coding gains, but "For the most complex coding tasks, GPT-6.1 Sol and GPT-6 Astra remain the better choice" |
| [Codex models](https://learn.chatgpt.com/docs/models) | Sol for everyday coding, Astra for demanding work; "For Luna, start with High" |
| [Codex subagents](https://learn.chatgpt.com/docs/agent-configuration/subagents) | Model per subagent role; subagents inherit the parent's model and effort |

Not found: a cost-per-solved-task comparison of Terra and Sol.

## Gemini (Google)

| Page | Used for |
|---|---|
| [Choosing a model](https://aistudio.google.com/docs/choosing-a-model) | Use cases (Helium for high-volume work and parallel subagents, Neon for interactive software engineering, Carbon for long-horizon work); Neon or Carbon plans, Helium executes |
| [Gemini 4](https://aistudio.google.com/docs/gemini-4) | Helium as "Default general-purpose" |
| [What's new in Gemini Helium](https://aistudio.google.com/docs/whats-new-gemini-helium) | Helium "succeeds Gemini Hydrogen" at the same price |
| [Thinking](https://aistudio.google.com/docs/thinking) | `thinking_level` defaults (`high` on Neon, Helium, Hydrogen); Neon and Helium also support `xhigh`, Helium also `minimal`; `high` recommended for agentic execution, `medium` for latency-sensitive work, `low` for high-throughput work |
| [Pricing](https://aistudio.google.com/docs/pricing) | Prices; Carbon is about 1.3x Neon |
| [Gemini CLI models](https://geminicli.com/docs/cli/model/) | The CLI did not yet offer Gemini 4 models |

Antigravity's model picker offers Neon, Carbon, Helium, and Hydrogen but no Flash-Lite (user's screenshot, 2026-12-20). Carbon's default effort came from a truncated table and is unconfirmed.

## Reading notes

- Claude, OpenAI, and Gemini quotes used in ADR 0014 were checked against the raw page text; other details came from fetch summaries.
- `developers.openai.com/codex/*` redirects to `learn.chatgpt.com/docs/*`, and `ai.google.dev` redirects to `aistudio.google.com/docs`; fetch the new hosts directly.
- All benchmark figures are each provider's own measurements, which Anthropic calls "directional, not guarantees".
