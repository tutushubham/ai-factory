---
name: android-build
version: 0.2.0
previous_version: 0.1.0
status: validated
owner_agent: android-engineer
---

# Android build and verify

**Use when:** building, testing, linting or setting up CI for a Gradle Android project (start from `android-template`, see `registry/android-template.md`).

## Procedure
1. Work on a feature branch.
2. Environment: `ANDROID_HOME` set to the SDK; JDK 21. Machine-specific workarounds (e.g. Gradle download timeouts): `knowledge/dev-machine.md`.
3. Generate the wrapper once: `gradle wrapper --gradle-version <v> --gradle-distribution-sha256-sum <sha> --no-validate-url`. Get the version and checksum from `https://services.gradle.org/versions/current`.
4. Choose versions from Google Maven / Maven Central `maven-metadata.xml` (latest stable, no alpha/beta/RC); keep them in `gradle/libs.versions.toml` and the rationale in `docs/tech-stack.md`.
5. If a build fails on "requires compileSdk N", raise `compileSdk` (AGP downloads the platform); keep `targetSdk` separate.
6. Verify with `./gradlew build test lint` (`build` includes ktlintCheck). Run `./gradlew ktlintFormat` once after adding ktlint to a project. Record the command and result in the task issue.
7. Before committing, make sure `gradlew` has mode 100755 (`git update-index --chmod=+x gradlew`) and `.gitattributes` forces LF.
8. CI: official actions only, pinned to exact release tags, read-only `permissions`. Open the PR and confirm the check is green before handoff.

## Inputs / outputs
In: task issue, project `tech-stack.md`. Out: green `build test lint` locally and in CI, PR, issue comment with results.

## Pitfalls
- Windows commits `gradlew` without the exec bit: CI fails with `Permission denied` (exit 126).
- Wrapper `networkTimeout` of 10s is too short on slow redirects; the template uses 60s.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | observed failures and fixes while building the template | ai-factory #6, #7, #8; android-template PRs #1 to #3 | android-template | validated (one run) |
| 0.2.0 | moved machine-specific and process lessons out (to `knowledge/dev-machine.md` and CLAUDE.md); dropped one-off tooling noise | skill must stay reusable across machines and projects | ai-factory #12; origin entries ai-factory #6, #8 | none new (content unchanged apart from removals) | validated (0.1.0 run); re-validate on next project |
