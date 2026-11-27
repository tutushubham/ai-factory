# Phone Optimizer: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: planning revised (libraries-first); no code, no repos yet

## Summary
Pilot for the factory: offline Android device-care app (battery, shortcuts, cache helper, memory info, brightness presets, widget; advanced layer for batch cache clear, stop apps, junk scan, photo finder, large files). Honest claims only. Personal sideload first; Play decided later but structure must allow a Play flavor with ads. Brief: `brief.md`.

## Current focus
Requirements revised and signed off (#58, merged). Libraries-first architecture and re-plan (#59) and design updates (#60) are drafted on PRs awaiting the owner. No code, no repos yet.

## Next
1. Owner approves #60 design direction (PR) and #59 layout/re-plan (PR; layout stays "proposed" in ADR 0005 until decided).
2. Director creates the new issue set from `architecture.md` section 11 (41 rows, about 678 tool calls, about 13.6 days) and closes superseded #34 to #55.
3. Owner approves repo creation; then build: foundation libraries (Gate G1), then the app, library fixes through the pilot.

## Blockers / needs approval
- Repo layout and creating the library repo(s) and the app repo (#59).
- Emulator install (about 1-2 GB) when foldable verification starts.
- Backlog issues #34 to #55 are superseded pending the re-plan: do not start them.

## Key decisions (2026-11-27, owner)
- Libraries first, standalone-tested, then the app on top (ADR 0005, supersedes 0004).
- Everything Play-problematic must be omittable from a `play` flavor; the `play` flavor will have ads (seam now, SDK later).
- Foldable support built in from the start; test later on emulator and a real foldable.
- Shizuku: spike-only dependency approved. minSdk 31 approved.
- Play publishing: later decision. No fake "boost" claims, ever.
- Device now: owner's phone (A063, API 35).

## Risks
- Wave B mechanisms unproven on A063 (spikes first).
- Library-first upfront cost before visible features; keep modules small.
- Foldable behavior unverified until emulator and a real foldable.
- Ads and billing SDKs add third-party code and policy duties (later).

## Pointers
`vision.md`, `prd.md`, `requirements.md`, `architecture.md`, `modules.md`, `research/`. Some docs predate the decisions above until #58 and #59 land.
