# Phone Optimizer: tech stack

Issue #21. Status: proposal for owner approval. Versions checked 2026-11-27 against Google Maven, Maven Central and GitHub API (latest stable; unless marked). Base = `android-template` (`registry/android-template.md`): Gradle 9.9.2, AGP 9.5.3, Kotlin 2.4.21, Compose BOM 2026.11.01, JDK 21, compileSdk 37.2. `[K]` = from background knowledge, not verified this session. Single source of truth for versions in the app repo: `gradle/libs.versions.toml`.

## Core choices
| Area | Choice | Version | Why / alternative rejected |
|---|---|---|---|
| Language/UI | Kotlin, Jetpack Compose, Material 3 | M3 1.5.0 stable (BOM-managed) | Template baseline. Expressive APIs: whether they are in stable 1.5.0 or only alpha (1.6.0-alpha01 exists) is **unverified**; wrapped inside `:core:designsystem`, so UX (#22) decides without touching other modules |
| Adaptive | `material3-window-size-class` 1.5.0, `material3-adaptive` 1.3.0 | stable | Official; list-detail and pane scaffolds for medium/expanded and foldables |
| Navigation | Navigation Compose with type-safe routes (kotlinx.serialization) | BOM/AndroidX | Official. Navigation 3 stability unverified; engineer confirms in task S2 |
| DI | **Hilt** (KSP) | 2.60.1 | Compile-time graph checks; `@IntoSet` multibinding gives the feature/access registry, so excluding a module from a flavor needs no code change. Rejected: Koin 4.2.2 (lighter, but runtime failures and flavor wiring by hand), manual DI (boilerplate across ~25 modules). **Risk:** Hilt plugin with AGP 9.5.3 built-in Kotlin is unverified; task S2 proves it, fallback Koin (max 3 attempts) |
| Async/state | Kotlin coroutines + Flow, ViewModel + `StateFlow`, unidirectional data flow | AndroidX/JetBrains | Standard; scans cancellable, off main thread (X13) |
| Settings storage | DataStore Preferences | 1.3.0 | Official, small. No SharedPreferences |
| History (X10) | DataStore with JSON via kotlinx.serialization, capped (about 200 entries) | | Simplest thing that works |
| Database | **None now.** Room 2.8.5 only if F10 spike shows a persistent hash index is needed | | Reuse-before-build, avoids KSP schema work until justified |
| Background | WorkManager only if widget refresh needs it (F3) [K] | | Decide in F3 task; no new dep until then |
| Widget | Jetpack Glance (`glance-appwidget`) | 1.2.0 stable (1.3.0-alpha02 exists) | Official; Compose-style widgets. Widget update limits unverified (open item) |
| Elevated access | Shizuku API client (`dev.rikka.shizuku:api` + `provider`) | 13.1.5 (Maven Central) | See vetting below. Owner approval required before first use |
| Ads/Billing | **No SDK.** Interfaces + no-op impls | | PRD non-goal; X12 dependency check |
| SDKs | compileSdk 37.2 (template), **targetSdk 36**, **minSdk 31** | | targetSdk 36 per research. minSdk 31: owner's A063 is API 35 and the app is sideload-only; 31 gives Material You dynamic color and removes legacy branches. `EXTRA_CYCLE_COUNT` is API 34, so guard it. Template uses 26; owner may veto, reusable modules can be lowered when a second app needs it |
| Build | Gradle 9.9.2, AGP 9.5.3, version catalog, `build-logic` convention plugins (android-library, compose, feature, hilt, test) | | Standard "Now in Android" pattern; keeps ~25 modules DRY |
| Flavors | dimension `distribution`: `full` (owner build, includes `advanced/*`) and `play` (excludes it) | | X11 |

## Quality and test stack
| Layer | Tool | Notes |
|---|---|---|
| Lint/format | ktlint (already in template, MIT, active) + Android Lint | detekt (Apache-2.0, active) **deferred**: not needed until a rule ktlint/Lint cannot express |
| Unit (JVM) | JUnit 4.13.2 (template), kotlinx-coroutines-test, hand-written fakes; Turbine for Flow [K, Apache-2.0, vet at first use] | Logic in pure-Kotlin packages/modules |
| Compose UI + adaptive on JVM | Robolectric + `compose-ui-test-junit4` with `@Config(qualifiers=...)` [K for Robolectric, Apache-2.0, widely used] | Runs without emulator; width/height/density qualifiers |
| Screenshot tests | **Roborazzi** (Apache-2.0, last push 2026-11-24). Alternative Paparazzi 1.3.5 stable (Apache-2.0, pushed 2026-11-26) | Compatibility of both with AGP 9.5.3 unverified; task S4 tries Roborazzi, then Paparazzi, then Google's Compose Preview Screenshot Testing; max 3 attempts total |
| Instrumented | AndroidX Test + Compose UI test on the physical A063 (adb, USB) | No emulator (TODO.md decision) |
| CI | GitHub Actions: `build test lint ktlintCheck` on `full` and `play`, plus checks in `architecture.md` section 6 | Same as template |

## Shizuku vetting (rule: license, maintenance, security, size)
| Check | Result |
|---|---|
| Provenance | RikkaApps/Shizuku (server + manager app), RikkaApps/Shizuku-API (client libs). Official docs: https://shizuku.rikka.app/ and the repos' READMEs |
| License | Shizuku: Apache-2.0. Shizuku-API: MIT (GitHub API, 2026-11-27). Brand restriction (name/icon/app ID) is irrelevant: we use the API only |
| Popularity/health | About 34.8k stars, not archived, 544 open issues. Shizuku repo last push 2025-06-18; releases v13.5.3 (2023-11), v13.5.4 (2024-03), v13.6.0 (2025-05-25). API repo pushed 2026-11-19. Maven Central `api`/`provider` latest 13.1.5 (2023-09; stable, no newer client release). **Maintenance: moderate, slow release cadence**; accepted because the client surface is small and stable |
| Security | Server runs with adb (shell) or root privileges; our app only gets a binder and a per-app permission the user grants. Risk concentrates in what the app asks the shell to do. Mitigation: typed command allow-list (no free-form shell, no `pm clear`; F7.3), protected app list (F8.1), confirm + history (X10). Provider is protected with `INTERACT_ACROSS_USERS_FULL` per README. The user must install the Shizuku manager app separately (about 2.6 MB APK, GitHub release); we do not bundle or run it |
| Size | Client libs expected to be small (well under 1 MB) **unverified**; measure in spike S-ELEV |
| Transitive deps / hidden API | `api` needs `aidl`/`shared` and AndroidX annotation [K]; hidden-API access may pull `AndroidHiddenApiBypass` (Apache-2.0, LSPosed) [K]; `Shizuku.newProcess` may be non-public in v13 so a bound `UserService` may be required [K]. Resolve in S-ELEV; any extra dependency is vetted separately |
| Start-up friction | Needs wireless debugging start after each reboot on non-root phones [K per feasibility]. Acceptable for owner; guide screen in X2 |
| Verdict | **Pass with caveats** (known provenance, permissive license, active ecosystem). Only add after owner approval, in `:advanced:elevated`, first on a spike branch. Fallback if it fails: user-run adb commands plus F4 guided queue |

## Other vetting (all verified 2026-11-27 via GitHub API/Maven)
| Item | License | Last push | Notes |
|---|---|---|---|
| Hilt/Dagger | Apache-2.0 | 2026-11-25 | Google-maintained |
| Koin (fallback) | Apache-2.0 | 2026-11-06 | |
| Roborazzi | Apache-2.0 | 2026-11-24 | |
| Paparazzi | Apache-2.0 | 2026-11-26 | stable 1.3.5, 2.0.0-alpha05 exists |
| ktlint | MIT | 2026-11-26 | |
| detekt | Apache-2.0 | 2026-11-26 | deferred |
| AndroidX (Compose, Glance, DataStore, Room, Navigation, WorkManager) | Apache-2.0 | Google Maven | Official |

## Unverified items
Hilt plugin on AGP 9.5.3; Roborazzi/Paparazzi on AGP 9.5.3; Material 3 Expressive in stable 1.5.0; Navigation 3 stability; Shizuku client size and `UserService` requirement; Robolectric/Turbine licence and version (background knowledge); WorkManager need; GitHub Actions minutes for the owner's plan.
