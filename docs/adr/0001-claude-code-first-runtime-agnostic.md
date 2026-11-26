# ADR 0001: Claude Code first; factory is runtime-agnostic

- Status: Accepted
- Date: 2026-11-26

## Context
- Goal: a reusable AI Android app factory; Phone Optimizer is only the pilot.
- Constraint: Claude Pro subscription only. No API credits, no pay-as-you-go without explicit approval.
- Hermes Agent was the intended Director runtime. Findings (2026-11-26):
  - Anthropic's legal page restricts routing Pro/Max credentials through third-party products and points developers to API keys.
  - The Hermes "Claude Subscription DirectSDK" plugin is experimental. It drives the unmodified `claude` CLI, but bills a separate Agent SDK allowance with undocumented weighting, no overage cap, and some models bill pay-as-you-go from the first request. Its ToS standing is unclear.
  - Community reports of 400 errors / extra-usage billing with built-in Anthropic OAuth on Pro.

## Decision
1. Claude Code (official client, subscription login) is the first runtime / Director.
2. All durable knowledge lives in this git repo as plain files, independent of any runtime.
3. Hermes is deferred. It may be adopted later as a replaceable Director once a provider route is acceptable. Evaluation, if any, uses a non-Claude provider.
4. `ANTHROPIC_API_KEY` must stay unset (Claude Code would bill the API instead of the subscription).
5. The user has an API key (noted 2026-11-27). It is a fallback only: usable after explicit per-use approval, never stored in this repo or printed. This also reopens Hermes as a supported option (API-key auth), which will be reconsidered with a budget cap.

## Consequences
- Phases 2-7 and 10 are unaffected by the runtime choice.
- No dependency on experimental or policy-gray integrations.
- Autonomy is limited to what Claude Code supports (subagents, skills, hooks). Messaging/remote control (Phase 11) will be re-evaluated then.

## Revisit when
- Anthropic documents a supported subscription route for third-party harnesses, or
- the user opts in to a paid API budget.
