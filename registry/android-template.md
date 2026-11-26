# android-template

| Field | Value |
|---|---|
| Name | android-template |
| Purpose | Reusable Android starter: Kotlin + Jetpack Compose, one `app` module, ViewModel, unit tests, ktlint, CI. Gives the Engineer agent a working build/test loop. |
| Repo | https://github.com/tutushubham/android-template (private) |
| Local path | `C:\dev\android-template` |
| Version | 0.1.0 (`versionName`; no git tag yet, tagging needs approval) |
| Maturity | experimental: builds, 2 unit tests, ktlint and CI green; no UI tests, no emulator run, no release signing |
| Built | 2026-11-27 via issues #4 to #9 |
| Stack | Gradle 9.9.2, AGP 9.5.3, Kotlin 2.4.21, Compose BOM 2026.11.01, JDK 21 (details: repo `docs/tech-stack.md`) |

## How to use
Copy or "Use this template", rename the package and `applicationId`, work on a feature branch, and run `./gradlew build test lint` before handoff. Full notes in the repo README.

## Known gaps
- Root `build.gradle.kts` not covered by ktlint.
- Local Windows runs need `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true` for the Gradle download.
- Template is not yet marked as a GitHub template repository (a repo setting; ask before changing).
