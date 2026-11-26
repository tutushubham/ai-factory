# android-template: State
<!-- Max 40 lines, current facts only. Conventions: ../_template/README.md -->

Updated: 2026-11-27 · Phase/milestone: factory Phase 7 (Android build integration), v0.1.0

## Summary
Minimal Compose template app in its own repo (tutushubham/android-template). Build, unit tests, ktlint and CI all work; used as the factory's first registry asset.

## Current focus
Done: scaffold (PR #1), ktlint (PR #2), CI + README (PR #3), registry entry (this PR). Factory tracker issue: ai-factory #4.

## Next
- Optionally mark the repo as a GitHub template repository and tag `v0.1.0` (both need approval).
- Use it as the base for the first pilot app (Phase 12).

## Blockers / needs approval
None.

## Key decisions
- ktlint (Gradle plugin) over detekt: simpler, formatting-focused (see repo `docs/tech-stack.md`).
- compileSdk 37.2, targetSdk 36, minSdk 26: current AndroidX needs compileSdk 37.1+.
- Only official AndroidX/Kotlin/JUnit dependencies.

## Risks
- Version drift: versions were current on 2026-11-27 and will age; refresh when a project starts from it.

## Pointers
Brain files: `vision.md`, `tech-stack.md`. Code: https://github.com/tutushubham/android-template. Registry: `registry/android-template.md`.
