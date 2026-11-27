# Phone Optimizer: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: planning revised (libraries-first); no code, no repos yet

## Summary
Pilot for the factory: offline Android device-care app (battery, shortcuts, cache helper, memory info, brightness presets, widget; advanced layer for batch cache clear, stop apps, junk scan, photo finder, large files). Honest claims only. Personal sideload first; Play decided later but structure must allow a Play flavor with ads. Brief: `brief.md`.

## Current focus
Requirements (#58), design updates (#60) and the libraries-first architecture and re-plan (#59) are merged and approved. New build issues #65 to #98 exist (replacing #34 to #55, closed). No code, no repos yet.

## Next
1. Route and run #65 (DOC-1) and #66 (DOC-2), the only `status:ready` issues.
2. Owner approves creating the library repo (#67, LIB-0) and picks repo and Maven group names; then foundation libraries to Gate G1 (about 3.5 days), then the app (#75 APP-0 needs repo approval).

## Blockers / needs approval
- Repo creation: library repo (#67), app repo (#75); group names.
- Package access and token setup at #74 (LIB-7), done by the owner.
- Emulator install (about 1-2 GB) at #97 (VER-1) when foldable verification starts.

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
