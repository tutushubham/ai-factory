# AI Mobile Development Factory: Architecture (v0)

The factory is the product. Phone Optimizer is the first pilot. Not started.

## Layers (loosely coupled)
| Layer | Contents | Replaceable? |
|---|---|---|
| Intelligence | Runtime (Claude Code now), Director, agents, skills, memory, learning | Yes: this is the swap point |
| Engineering | Git/GitHub, Kotlin, Compose, Gradle, Android SDK, adb, emulator, tests, CI | Stable |
| Organization | Tasks, project brains, ADRs, module registry, agent registry, approvals, reports | Stable; plain files in git |

Rule: knowledge lives in files in the Organization layer, never only in a runtime's memory.

## Repo layout (grows only when a phase needs it)
```
ai-factory/
  ARCHITECTURE.md   this file
  TODO.md           factory backlog and phase checklist
  docs/adr/         architecture decisions
  (Phase 2+)  CLAUDE.md, agents/, skills/, projects/<name>/ (project brain), registry/
```

## Principle: simple, and reuse established tools
Prefer open-source and widely used apps/services over custom builds (see CLAUDE.md). Candidate defaults, to be confirmed in the phase that needs them: GitHub Issues/Projects + Actions (tracking, CI), Gradle + ktlint/detekt, Maestro (UI flows), Fastlane (release), Telegram bot (messaging), Hermes (Director runtime, deferred).

## Operating rules (cost and safety)
- One primary agent by default. Subagents only when clearly worth it. Sequential by default.
- Concise structured task input and output. State in local files (PROJECT_STATE.md), not chat history.
- Iteration limits and per-task budgets. When stuck, stop and ask.
- Never: touch `main`, merge, deploy, publish, delete user data, commit secrets, or enable pay-as-you-go without explicit approval.
- Evaluate dependencies and external repos before using them.
- `ANTHROPIC_API_KEY` stays unset.

## Phases
1 Environment (done when docs committed) · 2 Director + project structure · 3 Agents and skills · 4 Project memory/state · 5 Kanban and routing · 6 Feedback and learning · 7 Android build integration · 8 GitHub/PR workflow · 9 QA and emulator · 10 Module registry · 11 Messaging · 12 Pilot.
Each phase must demonstrably work before the next starts.
