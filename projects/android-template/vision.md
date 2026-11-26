# android-template: Vision

**Problem:** every new Android app would otherwise start with repeated build, lint and CI setup, and agents need a known-good loop to verify their work.

**Users:** factory agents (Android Engineer, QA Director, Code Reviewer) and the factory owner starting a new app.

**Success criteria**
- A fresh copy builds and passes `./gradlew build test lint` with no edits other than renaming.
- CI is green on a pull request out of the box.
- Contains no secrets or keystores and only vetted official dependencies.

**Not a goal:** a product. No real features, no release pipeline, no emulator tests (Phase 9).
