# Phone Optimizer: PRD

Author: Product & Research. Date: 2026-11-27. Issue #20. Inputs: `brief.md`, `vision.md` (scope decision), `research/`. Detailed testable requirements: `requirements.md`. Status: draft for owner sign-off.

## Product
A personal, offline Android device-care app for the owner's Nothing Phone (1) (Android 15, API 35), sideloaded, not on Google Play for now. Working title: Phone Optimizer. It shows what the phone really reports, shortcuts to the system settings that save power, and does cleanup actions that are technically possible, using elevated access (Shizuku or adb) where the OS requires it.

## User
One user (the owner). Technical, wants control, wants every possible feature, accepts setup steps (such as starting Shizuku). Success is the app being useful on this phone every week, not store metrics.

## Principles
1. **Honest.** Numbers come from the device. No fake scan results, fake warnings, or "boost" claims. Where a feature cannot work, the app says so and offers the system screen instead.
2. **Tiered access.** Core features need no special access. Advanced features need a visible, user-enabled elevated mode and show their state clearly.
3. **Safe by default.** Anything that deletes or stops something previews first, asks for confirmation, protects critical apps/files, and is reversible where Android allows.
4. **Play-compatible structure.** Permission hygiene, onboarding explanations, no data leaving the device, restricted features isolated so a Play flavor could drop them later.
5. **Modules first.** Reusable modules (design system, onboarding/permissions, settings/help/about, haptics/sound, ads and billing abstractions) assembled into the app (architecture decided in #21).

## Scope (build order; all in scope)
| Wave | Feature | Access |
|---|---|---|
| A (no special access) | F1 Battery health, F2 Optimizer shortcuts, F3 Home-screen widget, F4 Guided cache helper, F5 Brightness presets, F6 Memory info | none, or WRITE_SETTINGS for F5 |
| B (advanced layer) | F7 Batch cache clear, F8 Stop background apps, F9 Junk scan, F10 Photo finder (duplicates, large), F11 Large files | Shizuku/adb, All-files access, READ_MEDIA_IMAGES |
| Cross-cutting | Onboarding, permission manager, Settings, Help, About, haptics/sound, responsive layout, monetization hooks | n/a |

Wave B mechanisms are not proven on this phone yet. Each Wave B feature starts with a short spike (feasible / not feasible on A063) before full build; a failed spike is recorded and the feature is dropped or reduced, not faked.

## Non-goals
- Publishing on Google Play (store listing, Data safety form, closed test, developer account).
- Shipping ads or billing SDKs; accounts, cloud sync, analytics, crash-reporting SDKs.
- Root-only features; features needing a custom ROM.
- Any "RAM boost", "speed up", "clean X GB" claim without a measured figure.
- Cloning or copying code/UI of reference apps (SD Maid SE is GPL-3.0).
- Support for other devices as a goal (it should not crash on them, but only A063 is verified).

## Success metrics (single-user, measurable)
- Every F-feature has a recorded result on A063: works / works with limits / spike failed.
- Wave A runs with zero special access (except F5's WRITE_SETTINGS).
- Cold start under 1.5 s on A063 (template app was about 1 s).
- No network permission requested in the app manifest (offline and private by construction).
- 0 crashes in a 1-week personal-use period after Wave A is installed.
- Every deletion/stop action shows a preview and requires confirmation (verified by test per requirement).

## Privacy and policy requirements
- No `INTERNET` permission; no data leaves the device; no analytics.
- Each permission is requested in context with an explanation (doubles as Play prominent disclosure if a Play flavor is built).
- Restricted permissions (`MANAGE_EXTERNAL_STORAGE`, `QUERY_ALL_PACKAGES`, `READ_MEDIA_IMAGES`, Shizuku) live in the advanced layer only.
- App copy reviewed against `research/` (no claims beyond what the device reports).
- Privacy policy and Data safety form: deferred with Play publishing.

## Monetization hooks (design for, do not build)
- `Ads` and `Billing` interfaces and a feature-entitlement flag in the module plan, with a no-op implementation. No SDK, no dependency now.
- A feature can be tagged "premium-capable" in the feature registry so a later paywall needs no restructuring.
- Decision on Play Billing direct vs RevenueCat is deferred to when publishing is reconsidered (see `research/monetization-and-policy.md`).

## Risks
| Risk | Mitigation |
|---|---|
| Shizuku or shell cache/stop commands behave differently on Nothing OS | Spike first; fall back to system-screen deep links |
| Force-stop or delete harms the phone | Protected lists, preview, confirm, no `pm clear`-style data deletion ever |
| Cycle count not exposed by the phone | Show "not reported by this phone"; no invented figure |
| Foldable layouts unverifiable | Use window size classes; verification route proposed by Architect/QA |
| Shizuku adds third-party code | Vet license/maintenance/security in #21 before adding (Apache-2.0 verified, rest to check) |

## Open items carried from research (resolve in spikes, not blockers for PRD sign-off)
Cycle-count availability on A063; design battery capacity; package visibility and cache-size access; `getRunningAppProcesses` behavior; widget update limits.

## Owner approvals needed
1. Sign off this PRD and `requirements.md` (merge the PR).
2. Approve creating the app repo and module repos (in #21, later).
