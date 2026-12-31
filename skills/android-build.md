---
name: android-build
version: 0.2.2
previous_version: 0.2.1
status: validated
owner_agent: android-engineer
---

# Android build and verify

**Use when:** building, testing, linting or setting up CI for a Gradle Android project (start from `android-template` in `registry/modules.yml`).

## Procedure
1. Work on a feature branch.
2. Environment: `ANDROID_HOME` set to the SDK; JDK 21. Local workarounds are in `CLAUDE.local.md`.
3. Generate the wrapper once: `gradle wrapper --gradle-version <v> --gradle-distribution-sha256-sum <sha> --no-validate-url`. Get the version and checksum from `https://services.gradle.org/versions/current`.
4. Choose versions from Google Maven / Maven Central `maven-metadata.xml` (latest stable, no alpha/beta/RC); keep them in `gradle/libs.versions.toml` and the rationale in `docs/tech-stack.md`.
5. If a build fails on "requires compileSdk N", raise `compileSdk` (AGP downloads the platform); keep `targetSdk` separate.
6. Verify with `./gradlew build test lint` (`build` includes ktlintCheck). Run `./gradlew ktlintFormat` once after adding ktlint to a project. Record the command and result in the task issue.
7. Before committing, make sure `gradlew` has mode 100755 (`git update-index --chmod=+x gradlew`) and `.gitattributes` forces LF.
8. CI: official actions only, pinned to exact release tags, read-only `permissions`. Open the PR and confirm the check is green before handoff.

## Inputs / outputs
In: the issue, the project's `docs/architecture.md` and tech stack. Out: green `build test lint` locally and in CI, a PR, an issue comment with results.

## Pitfalls
- Windows commits `gradlew` without the exec bit: CI fails with `Permission denied` (exit 126).
- Wrapper `networkTimeout` of 10s is too short on slow redirects; the template uses 60s.
- A green test may not do what a device does. `ActivityScenario.recreate()` passes saved state without parcelling it: every class reachable from a `java.io.Serializable` saved value must be `Serializable` too (or use a `Saver`), proven by a JVM test that writes it through `ObjectOutputStream`. Under Robolectric a library test with no SDK set (`@Config` or `robolectric.properties`) runs on 24, below minSdk; and without `@GraphicsMode(GraphicsMode.Mode.NATIVE)` each character measures 1px, so a large-font test passes while checking nothing.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | observed failures and fixes while building the template | android-template PRs 1 to 3 | android-template | validated (one run) |
| 0.2.0 | removed machine-specific and process lessons; dropped one-off tooling noise | the skill must stay reusable across machines and projects | template build and retro | none new | validated (0.1.0 run); re-validate on the next project |
| 0.2.1 | pitfall: Robolectric's SDK and text measurement defaults | 19 tests failed on SDK 24, and a 200% font test passed while measuring nothing | phone-optimizer#15; android-libs#63 | none yet | draft |
| 0.2.2 | the test-default pitfall covers saved state that `recreate()` never parcels | a crash on leaving the app passed the device test | Android-Zaika-e-Gwalior#44 | none yet | draft |
