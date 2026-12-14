---
name: adopt-project
version: 0.2.0
previous_version: 0.1.0
status: draft
owner_agent: director
---

# Take over an existing app

**Use when:** the owner wants the factory to continue or finish an app that already exists, as a local folder or a repository. For a new idea use `new-project`. The goal is to finish the app as it is, not to rewrite it.

## Procedure
1. **Locate it** and check `registry/projects.yml`. Note the path or repo, the git state and the remote. Uncommitted or unpushed work: ask the owner what to do before touching anything. Code that is not the owner's goes through `repo-intake` first.
2. **Check for secrets** before pushing anywhere. These list file names only; never open or print the values:
   - history: `git log --all --name-only --pretty=format: | sort -u | grep -iE '[.](jks|keystore|p12|pem)$|google-services[.]json|local[.]properties|keystore[.]properties|(^|/)[.]env'`
   - content: `git grep -lIiE '(api[_-]?key|client[_-]?secret|_key"|[?&]key=|password|token|AIza[0-9A-Za-z_-]{35})'`
   - removed content: `git log --all --format= --name-only -G'AIza[0-9A-Za-z_-]{35}|(password|secret)[[:space:]]*=' | sort -u`

   In a folder without git, check file names with `find` and file contents with `grep -rlIiE` instead, and write `.gitignore` before the first commit. Report any hit. Rotating keys or rewriting history is the owner's decision. A hit in a public repo is already exposed: tell the owner in the session or the project's private notes, and put no file or key type on a public issue.
3. **Audit** as the first card (Android Architect; research, no code changes). Work on a copy or a clean branch and record:
   - what builds and which tests pass, using the project's own Gradle wrapper and versions; the first failure if not. Compare what that needs (wrapper, JDK, SDK platform, build tools) with what is installed first: if the downloads need approval, audit by reading the code and list the build as not run
   - each feature: works, half-done or missing, with the evidence
   - stack and age: `minSdk`, `targetSdk`, Kotlin, AGP, Compose, dependencies that are dead or vulnerable
   - Play policy risks (permissions, data safety), if it will be published
   - licences of copied code and assets
4. **Agree what complete means.** Give the owner the audit in one page and ask: which features are in, which are dropped, and where it ships (Play, sideload, personal use). Do not guess scope from half-written code.
5. **Set up the project.** Without a remote, ask approval to create a private repo; its first push happens only after step 2 is clear. On a feature branch, add what is missing from `templates/project/` (README, `docs/`, issue form) and fill it from the audit and the agreed scope. Keep existing documents and edit them in place.
6. **Register it:** link the board and add the `Project` option as in `new-project` step 4; add the app to `registry/projects.yml` in a factory PR.
7. **Create cards** for the gaps: first whatever makes the build and tests pass, then the agreed features, then release readiness. They start in Backlog; the owner moves them to Ready.
8. **Report:** audit summary, agreed scope, first card, what needs the owner.

## Inputs / outputs
In: the app's folder or repo and what the owner wants from it. Out: an audit comment, agreed scope in `docs/product.md`, board cards, a registry entry.

## Pitfalls
- Keep the existing structure, stack and package name. Upgrades, extractions into libraries, flavors and layout rework are separate cards the owner asks for, unless one is needed to build or ship.
- Never uninstall the app or clear its data on the phone, and check `adb shell pm list packages <applicationId>` before installing: a build signed differently cannot replace an installed one without deleting its data.
- Signing keys for an already published app cannot be recreated by us. Find out where they are before planning a release.
- In a multiplatform app, the roles cover the Android and Kotlin parts. Report other platforms as out of scope.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | the owner has unfinished apps and `new-project` only creates new ones | ai-factory#114 | none yet | draft |
| 0.2.0 | wider secret checks, public-repo reporting, toolchain check before the build | on the first app the content check missed key files, and the old build needed downloads past the approval limit | ai-factory#114 | first app, audit step only | draft |
