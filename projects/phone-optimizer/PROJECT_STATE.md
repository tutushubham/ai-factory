# Phone Optimizer: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: pilot kickoff (research)

## Summary
Pilot app for the factory: minimal offline Android utility (cache, memory, battery, settings shortcuts, photo and junk cleanup), modules-first, Material 3 Expressive, Play Store target, monetization later. Brief: `brief.md`.

## Current focus
Research done (`research/feasibility.md`, `research/monetization-and-policy.md`); MVP recommendation in `vision.md`, waiting for the owner's scope decision (#27). No code yet. No app repo yet.

## Next
1. Owner answers the decision list in #27 and approves MVP scope.
2. PRD (#20), then Architect (#21, modules and repo strategy ADR) and UX/UI (#22) in parallel only if independent.

## Blockers / needs approval
- MVP scope decision (#27).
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
`vision.md`, `research/`. Still missing: `tech-stack.md` (Architect). Others on demand.
