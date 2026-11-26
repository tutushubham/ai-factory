# Phone Optimizer: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: pilot kickoff (research)

## Summary
Pilot app for the factory: minimal offline Android utility (cache, memory, battery, settings shortcuts, photo and junk cleanup), modules-first, Material 3 Expressive, Play Store target, monetization later. Brief: `brief.md`.

## Current focus
Feasibility and Play-policy research, then scope decision by the owner. No code yet. No app repo yet.

## Next
1. Research issue: per-feature feasibility, Play policy, monetization options, scope recommendation.
2. Owner approves MVP scope.
3. PRD, then Architect (modules and repo strategy ADR) and UX/UI (design language, onboarding) in parallel only if independent.

## Blockers / needs approval
- MVP scope (after research).
- Creating the app repo and any module repos.

## Key decisions
- Device target: owner's physical phone (A063, API 35); no emulator (TODO.md).
- Tasks live as GitHub issues in `ai-factory` with label `project:phone-optimizer`.

## Risks
- Several wanted features may not be possible on stock Android or on Play (see feasibility flags in `brief.md`).
- Foldable verification without a foldable or emulator.
- Ads and billing SDKs add third-party code and policy obligations.

## Pointers
Required at start still missing: `vision.md`, `tech-stack.md` (created by Product & Research / Architect). Others on demand.
