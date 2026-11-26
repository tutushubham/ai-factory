# android-template: Tech stack

Full table with rationale: repo `docs/tech-stack.md` (source of truth; versions in `gradle/libs.versions.toml`).

- Kotlin 2.4.21 + Jetpack Compose (BOM 2026.11.01), Material 3, single `app` module.
- AGP 9.5.3, Gradle 9.9.2 (wrapper, SHA-256 pinned), JDK 21.
- Tests: JUnit 4.13.2 (JVM unit tests).
- Quality: ktlint 1.8.0 via `org.jlleitschuh.gradle.ktlint` 14.2.0; Android Lint.
- CI: GitHub Actions (checkout, setup-java, setup-gradle), runs `./gradlew build test lint`.
