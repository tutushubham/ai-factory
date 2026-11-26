# Phone Optimizer: modules

Issue #21. Status: proposal. Layers, rules and flow: `architecture.md`. Repo: one monorepo (ADR 0004). Gradle paths below. Modules are **created lazily**, when their first consumer is built (see build order in `architecture.md`); the tiny Wave A features may be merged into one module if each stays under about 300 lines, keeping package boundaries. Test types: U = JVM unit, UI = Robolectric/Compose on JVM, S = screenshot, I = instrumented on A063, M = manual.

Package convention inside every module: `api` (public contracts and types), `internal` (implementation, Kotlin `internal`), `ui` (Compose). Separate Gradle modules for contracts only where an implementation is swapped or excluded by flavor (access, elevated, monetization).

## Core (reusable; must not know this app)
| Module | Responsibility / public API | Depends on | Reuse | Tests |
|---|---|---|---|---|
| `:core:model` (pure Kotlin) | `AccessId` (WriteSettings, UsageAccess, Media, AllFiles, Elevated), `AccessState` (Granted, Denied, Unavailable, NotRunning), `FeatureId`, `Measurement` (value + source + timestamp), `ActionResult`, `HistoryEntry` | none | high | U |
| `:core:feature-api` | `FeatureEntry` (id, title, icon, tier, requiredAccess, `premiumCapable` flag, nav-graph contribution, home-card slot, help entries, optional widget action), `FeatureRegistry` (Hilt `@IntoSet`) | model | high | U |
| `:core:designsystem` | **Boundary only, API reconciled with `design-system.md` (#22).** `FactoryTheme`, tokens (color, type, shape, spacing, motion), adaptive helpers (`LocalWindowSizeClass`, `AdaptiveScreen`, list-detail scaffold), components (cards, status row, permission card, empty state, meters, section header, preview list row, confirm dialog shell), preview annotations | model | high | UI, S |
| `:core:prefs` | Typed `SettingsRepository` on DataStore: theme mode, haptics on/off, sound on/off, onboarding state | model | high | U |
| `:core:device` | Read-only L0 device info behind interfaces: `BatteryReader`, `MemoryReader`, `DisplayInfoReader`, `SystemScreens` (resolves settings intents, returns "not available" instead of crashing) | model | high | U (fakes), I |
| `:core:haptics` | `Haptics` (confirm, success, warning) and `Sound` interfaces; honors Settings and system haptic setting | prefs | high | U, M |
| `:core:access` | `AccessProvider` contract (`id`, `state: Flow`, `requestIntent/guide`), `AccessManager` (aggregates providers via `@IntoSet`), L1 providers that need no restricted permission: WRITE_SETTINGS, usage access | model, device | high | U, I |
| `:core:onboarding` | Onboarding flow and Permission Manager screen (X1, X2) driven by registered providers and each feature's `requiredAccess`; skip supported; re-prompt at first use | access, designsystem, prefs, feature-api | high | UI, S, M |
| `:core:safety` | Action pipeline for X10: `PlannedAction` -> `Preview` -> `Confirmation` -> execute -> `HistoryStore`; `ProtectedList`; history screen and confirm/preview UI | model, designsystem, prefs, haptics | high | U (no execute without confirm), UI |
| `:core:scan` (pure Kotlin) | Cancellable `Scanner` contract (Flow of progress), dispatcher rules, `PathPolicy` allow-list (never other apps' private data), byte formatting | model | high | U |
| `:core:settings` | Settings, Help and About screens (X3, X4, X5). Content supplied by `:app`: `AboutInfo`, help entries from `FeatureEntry` | prefs, designsystem, haptics, access, feature-api | high | UI, S |
| `:core:widgetkit` | Glance helpers: theme bridge from design tokens, standard widget layouts, update scheduling, deep-link action helper, `WidgetAction` extension point | designsystem (tokens), device | medium | UI/S where possible, M |
| `:core:monetization` | `Ads`, `Billing`, `Entitlements` interfaces + `NoOp*` implementations only. Real SDK impls would be later separate modules (`:monetization:*`) | model | high | U, dependency check (X12) |
| `:core:testing` (test-only) | Fakes, rules, `WindowSizeClass` test helpers, screenshot setup | model | high | n/a |

## Features (Wave A, no restricted permission; depend on `core/*` only)
| Module | Req | Notes | Depends on | Tests |
|---|---|---|---|---|
| `:feature:battery` | F1 | Uses `BatteryReader`; capacity estimate hidden without a known design capacity and labelled "estimate"; cycle count only when reported (API 34 guard) | device, designsystem, feature-api | U (mapping, no invented numbers), UI, S, M |
| `:feature:shortcuts` | F2 | Buttons via `SystemScreens`; fallback message when unresolved | device, designsystem, feature-api | U (null resolver), UI |
| `:feature:memory` | F6 | `MemoryReader`; no kill button | device, designsystem, feature-api | U, UI |
| `:feature:brightness` | F5 | Presets, stores previous values, WRITE_SETTINGS via `AccessManager` | access, device, safety, designsystem | U (20% mapping, restore), M |
| `:feature:cache-helper` | F4 | Launcher-intent app list (`<queries>` here, not QUERY_ALL_PACKAGES), optional usage-access sizes, guided queue | access, device, designsystem | U (queue order), I, M |
| `:feature:widget` | F3 | Battery widget + shortcut buttons using widgetkit; Wave B actions arrive through `WidgetAction` contributions | widgetkit, device, feature-api | M (on A063), U (state mapping) |

## Advanced layer (`advanced/*`: restricted permissions, excluded from the `play` flavor)
Nothing outside `advanced/*` and `:app` (`fullImplementation`) may depend on these. They plug in via `@IntoSet` (features, access providers, widget actions).

| Module | Responsibility | Manifest content (merged only in `full`) | Depends on | Tests |
|---|---|---|---|---|
| `:advanced:elevated` | `ElevatedShell` contract with **typed commands** (`TrimCaches`, `ForceStop`, ...; no free-form strings, `pm clear` impossible); Shizuku-backed impl (internal); `ElevatedAccessProvider` (not installed / not running / permission needed / granted) | Shizuku `ShizukuProvider` | core:model, access | U (allow-list, fake shell), I, M |
| `:advanced:restricted-access` | Providers and sources for All-files access, `READ_MEDIA_*`, installed-app inventory (QUERY_ALL_PACKAGES); `FileSource` impls (MediaStore, all-files, SAF tree) | `MANAGE_EXTERNAL_STORAGE`, `READ_MEDIA_IMAGES/VIDEO`, `QUERY_ALL_PACKAGES` | core:model, scan, access | U, I |
| `:advanced:batch-cache` | F7 | | elevated, restricted-access, safety, scan | U (blocks data-clearing commands), I, M |
| `:advanced:stop-apps` | F8; protected list | | elevated, safety | U (protected apps never offered), M |
| `:advanced:junk-scan` | F9; path allow-list | | restricted-access, elevated (optional), scan, safety | U (path policy), I, M |
| `:advanced:photo-finder` | F10: hashing, similar-image labelling, compare UI, system delete request | | restricted-access, scan, safety | U (hashing), I, M (5,000 images) |
| `:advanced:large-files` | F11 | | restricted-access, scan, safety | U, I |

## Shell
| Module | Responsibility |
|---|---|
| `:app` | Application, `MainActivity`, nav host, Hilt root, home screen from `FeatureRegistry`, supplies `AboutInfo`, flavors `full`/`play`, manifest base (no `INTERNET`), signing config for personal sideload (no secrets in repo) |
| `build-logic` | Convention plugins, version catalog wiring, dependency-direction and manifest check tasks |

## Requirement coverage
X1,X2 onboarding; X3-X5 settings; X6 designsystem + adaptive tests; X7 haptics; X8 manifest check in `:app`; X9 string lint in CI; X10 safety; X11 flavors + `advanced/*`; X12 monetization; X13 scan + startup measurement in `:app`.
