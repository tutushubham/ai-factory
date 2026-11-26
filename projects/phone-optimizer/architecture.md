# Phone Optimizer: architecture

Issue #21 (parent #19). Author: Android Architect. Status: proposal for owner approval. Inputs: `requirements.md` (F1-F11, X1-X13), `vision.md`, `research/feasibility.md`. Companions: `modules.md` (module catalogue), `tech-stack.md`, ADR 0004 (repo). Design language and `design-system` API are owned by #22 and reconciled later; here the design system is only a module boundary.

## 1. Shape
One monorepo (ADR 0004), thin `:app` shell, feature modules, reusable `core/*` modules, and an isolated `advanced/*` layer.

```
:app  (shell, flavors: full | play)
 |-- feature/*   Wave A features (battery, shortcuts, memory, brightness, cache-helper, widget)
 |-- advanced/*  Wave B + restricted access (elevated, restricted-access, batch-cache, stop-apps, junk-scan, photo-finder, large-files)   [full flavor only]
 `-- core/*      model, feature-api, designsystem, prefs, device, haptics, access, onboarding, safety, scan, settings, widgetkit, monetization, testing
```

Inside a module: `api` (contracts, pure Kotlin) / `internal` (implementation) / `ui` (Compose). Separate Gradle modules for contracts only where an implementation is swapped or excluded (access, elevated, monetization). State is hoisted to ViewModels (`StateFlow`); screens are stateless composables that take a `WindowSizeClass` parameter (testable at any width).

## 2. Dependency rules (enforced in CI, section 6)
| # | Rule |
|---|---|
| R1 | Direction: `:app` -> `feature/*`, `advanced/*` -> `core/*` -> `:core:model`. Never upward. |
| R2 | `core/*` is app-agnostic: no `:app`, `feature/*`, `advanced/*` dependency; no app name, About/help text or app package. |
| R3 | `feature/*` depend on `core/*` only. No feature -> feature dependency. Shared data goes to `core/*` (for example battery reading is in `:core:device`, used by F1 and F3). |
| R4 | `advanced/*` may depend on `core/*` and other `advanced/*`. Nothing except `:app` (as `fullImplementation`) may depend on `advanced/*`. |
| R5 | Inside `core/*`: lower layer never depends on higher. L0 model; L1 designsystem, prefs, device, scan, monetization, feature-api; L2 haptics, access, safety, widgetkit; L3 onboarding, settings. |
| R6 | Cross-module wiring only through contracts + Hilt multibinding (`FeatureEntry`, `AccessProvider`, `WidgetAction`). The shell never names a concrete feature. |
| R7 | Implementations are `internal`; only `api` packages are public. |

## 3. Feature registry and access flow
1. Each feature module contributes a `FeatureEntry` (route/nav graph, home card, help text, `requiredAccess`, `tier`, `premiumCapable`) with `@IntoSet`. `:app` renders home and navigation from the set. A module missing from a flavor simply contributes nothing.
2. Access modules contribute `AccessProvider`s (`AccessId`, `Flow<AccessState>`, how to request/guide). `core:access` has the L1 providers that do not need restricted permissions; `advanced/*` contribute Shizuku, All-files, READ_MEDIA, installed-apps.
3. `core:onboarding` and the Permission Manager (X2) list whatever providers exist, so the `play` flavor shows fewer rows with no code change. A feature with a missing/skipped access shows the prompt at first use (X1) and the fallback from `requirements.md` (deep link, picker mode, guided queue).
4. Entitlements (X12): `Entitlements.isEnabled(featureId)` via `NoOp` returns true; a future paywall plugs in without restructuring.

## 4. Advanced layer isolation (X11)
- Mechanism: Gradle product flavor `distribution` = `full` | `play`. `:app` declares `fullImplementation(project(":advanced:..."))` only. Restricted manifest entries (`MANAGE_EXTERNAL_STORAGE`, `READ_MEDIA_*`, `QUERY_ALL_PACKAGES`, Shizuku provider) live in the advanced modules' own manifests, so they merge only into `full`.
- Verified in CI: `playDebug` and `playRelease` build and run Wave A; merged `play` manifest contains none of the restricted entries; the `play` runtime classpath contains no `:advanced:` project.
- Shizuku never speaks free-form shell: `ElevatedShell` takes typed commands from an allow-list; nothing that clears app data exists (F7.3). Every stopping/deleting action runs through `core:safety` (preview, confirm, protected list, history), and F10 deletion uses the system delete-request dialog.
- Play-safe fallbacks that need no restricted permission (photo picker, SAF folder pick, deep links) are implemented in the feature or core modules so they survive in `play`.

## 5. Threading, errors, offline
Scans and shell calls on injected dispatchers (never main), cancellable; progress as `Flow`. No `INTERNET` permission, no network libraries (X8). Results carry the measurement source; UI never shows a number without one (supports X9, F1.2, F1.3).

## 6. CI guards (small scripts and Gradle tasks, no new tooling)
| Check | Covers |
|---|---|
| Merged manifest of `full` and `play`: no `INTERNET`; `play` lacks restricted entries | X8, X11 |
| Dependency report: no `:advanced:` in `play` classpath; `core/*` has no upward deps (R1-R5) | X11, ADR 0004 |
| Dependency report: no ads/billing SDK artifacts | X12 |
| Grep of string resources for banned words ("boost", "speed up", "optimize performance", "clean N GB") with an allow-list for measured templates | X9 |
| `./gradlew build test lint ktlintCheck` on both flavors | all |

## 7. Adaptive and foldable verification without an emulator or foldable
| Technique | What it verifies |
|---|---|
| `@Preview` at compact (360 dp), medium, expanded (840 dp+), plus device-spec foldable previews | Layout visible in Android Studio during design |
| Robolectric + Compose tests with `@Config(qualifiers = "w360dp-h800dp" / "w840dp-h900dp" ...)` and a `layoutFor(windowSizeClass)` unit test | Correct pane/layout choice per size class, no crash, key nodes present |
| Roborazzi (or Paparazzi) screenshot tests per screen at 3 widths + dark + font scale 1.3 | No clipped/overlapping content regressions |
| Real device size emulation: `adb shell wm size` / `wm density` on A063 (for example lowering density widens dp width toward medium/expanded) [K, to confirm in S4] | Real rendering at larger dp widths, restore afterwards |
| State restoration test across configuration change | Rotation/resize state survival |

Cannot cover: real hinge/fold posture (`FoldingFeature`, tabletop/book), live unfold/fold transitions, multi-window and freeform resize behavior, manufacturer quirks, real foldable cutouts and performance. Mitigation: code uses only `WindowSizeClass`/adaptive scaffolds (no posture-specific code in Wave A); residual risk recorded as accepted; verify on a real foldable if the owner can borrow one.

## 8. Spike plan (Wave B and Wave A unknowns)
Spike code lives on throwaway branches `spike/<issue>-<name>` in the app repo (a debug-only screen in `:app` `fullDebug`), never merged; the durable output is a result comment on the issue (works / works with limits / failed, with evidence) and reusable parts are rebuilt properly in the real module task. Order (cheapest and most blocking first):

| # | Spike | Why this position |
|---|---|---|
| 1 | F1.2 cycle count via `EXTRA_CYCLE_COUNT` (read-only, debug build) | Part of the F1 task; no new access |
| 2 | F4.2 cache sizes via usage access + storage stats on A063 | Defines F4 design |
| 3 | S-ELEV: Shizuku on A063 (install manager, wireless-debug start, bind, permission, run one harmless command); also client size and `UserService` need | Prerequisite for 4 and 5; includes the dependency approval |
| 4 | F8.0 force-stop via typed command | Simplest elevated action |
| 5 | F7.0 cache trim route (candidate `pm trim-caches`, unverified) | Needs 3; may fail or be global, not per-app |
| 6 | F9.0 All-files scan feasibility and speed on A063 | Needs `restricted-access` stub |
| 7 | F10.0 hashing speed for 5,000+ images, decides on Room | Largest performance risk |
| (F11) | No spike; reuses 6 and 7 | |

Spikes 1-2 and 3-5 can run in order within one agent; no parallel agents needed.

## 9. Build order and proposed sub-issues (not created; to be created after owner approves this PR)
Estimates in tool calls (about 40-60 calls is roughly one day). Every issue needs a `status:ready` routing by the Director.

| ID | Title | Depends | Est. | Approval |
|---|---|---|---|---|
| S1 | Create `phone-optimizer` repo from template; build-logic, flavors `full/play`, CI, empty `:app`, `:core:model`, `:core:testing` | ADR 0004 approved | 25 | **owner (repo)** |
| S2 | DI + feature registry: Hilt on AGP 9 (fallback Koin), `:core:feature-api`, nav shell, home from registry | S1 | 20 | no |
| S3 | CI guards (manifest, dependency direction, banned words, no ads/billing deps) | S1 | 12 | no |
| S4 | Test stack: Robolectric + Compose + screenshot tool, adaptive helpers, first screenshot; `wm size` check on A063 | S2 | 20 | no |
| S5 | `:core:designsystem` API per #22 + theme, adaptive scaffold | #22, S2 | 25 | no |
| S6 | `:core:prefs`, `:core:device`, `:core:haptics` | S2 | 20 | no |
| S7 | `:core:access` + `:core:onboarding` + Permission Manager | S5, S6 | 30 | no |
| S8 | `:core:settings` (settings, help, about) + `:core:safety` | S5, S6 | 30 | no |
| S9 | `:core:monetization` no-op + dependency check | S3 | 8 | no |
| A1 | F1 battery + cycle-count spike | S5, S6 | 20 | no |
| A2 | F2 shortcuts, F6 memory | S5, S6 | 15 | no |
| A3 | F5 brightness presets | S7, S8 | 15 | no |
| A4 | F4 cache helper + F4.2 spike | S7 | 25 | no |
| A5 | `:core:widgetkit` + F3 widget (update-limit check) | S5, A1 | 25 | no |
| A6 | Wave A integration: X1 flow, signing for sideload, run on A063, play-flavor build check | A1-A5 | 15 | owner for install |
| B0 | S-ELEV spike (Shizuku) incl. dependency approval | A6 | 15 | **owner (dependency)** |
| B1 | F8.0 spike, then `:advanced:elevated` + F8 stop-apps | B0, S8 | 40 | no |
| B2 | F7.0 spike, then F7 batch cache clear | B1 | 30 | no |
| B3 | `:advanced:restricted-access` + F9.0 spike + F9 junk scan | S8 | 45 | owner (All-files on device) |
| B4 | F10.0 spike + F10 photo finder (Room only if needed) | B3 | 40 | no |
| B5 | F11 large files | B3 | 15 | no |
| B6 | Registry entries, retro, extraction review (ADR 0004 triggers) | A6 and later | 10 | no |

Order: S1 -> S2 -> (S3, S4, S5, S6) -> (S7, S8, S9) -> A1..A5 -> A6 (first sideload release) -> B0 -> B1 -> B2 -> B3 -> B4 -> B5 -> B6. About 18-22 working days of agent time in total; Wave A (through A6) is about 9-11 days.

## 10. Registry entries to add (as each matures: tests green, used by the app on A063, version tag)
`phone-optimizer-core-designsystem`, `-core-access` (with onboarding), `-core-safety` (with scan), `-core-settings`, `-core-haptics`, `-core-widgetkit`, `-core-monetization`, `-core-device`, `-advanced-elevated`, and the app itself. Format as `registry/android-template.md` (purpose, path/tag, maturity, stack, gaps). Maturity starts "experimental"; "validated" needs a second consumer or a one-week use period.

## 11. Open points for the owner
1. Approve ADR 0004 (monorepo, extract on second app) and repo creation (S1).
2. minSdk 31 (versus template's 26).
3. Approve Shizuku as a dependency (spike B0 only; verdict in `tech-stack.md`).
4. Accept foldable verification limits in section 7.
