# Phone Optimizer: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: pilot kickoff (research)

## Summary
Pilot app for the factory: minimal offline Android utility (cache, memory, battery, settings shortcuts, photo and junk cleanup), modules-first, Material 3 Expressive, personal sideload (Play deferred), monetization deferred. Brief: `brief.md`.

## Current focus
Research done; scope decided 2026-11-27 (see `vision.md`): personal sideload app, all features incl. advanced ones, Play-restricted parts isolated, Play publishing deferred. PRD signed off (#20). Architecture (#21) and design (#22) drafted, awaiting approval. No code yet. No app repo yet.

## Next
1. Owner approves architecture and ADR 0004 (PR for #21) and the design direction (PR for #22).
2. Owner approves creating the app repo; then build sub-issues from `architecture.md` section 9.

## Blockers / needs approval
- Architecture and repo strategy approval (#21); design direction approval (#22).
- Creating the app repo and any module repos.

## Key decisions
- Device target: owner's physical phone (A063, API 35); no emulator (TODO.md).
- Tasks live as GitHub issues in `ai-factory` with label `project:phone-optimizer`.
- Research finding (2026-11-27): on Android 14+ a third-party app cannot clear other apps' caches or stop other apps; no "boost" claims. Batch actions are advanced-build only (not on Play).

## Risks
- Several wanted features may not be possible on stock Android or on Play (see feasibility flags in `brief.md`).
- Foldable verification without a foldable or emulator.
- Ads and billing SDKs add third-party code and policy obligations.

## Pointers
`vision.md`, `prd.md`, `requirements.md`, `research/`. Still missing: `tech-stack.md` (Architect). Others on demand.
