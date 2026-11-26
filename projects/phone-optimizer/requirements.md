# Phone Optimizer: Requirements

Issue #20. Companion to `prd.md`. IDs are stable; each requirement is testable. "Denied" = the user declined or has not granted the access. Test types: U = unit, I = instrumented/on-device, M = manual on A063.
Sources and unverified items: `research/feasibility.md` and `research/monetization-and-policy.md`. Mechanisms tagged **[spike]** are unproven on A063.

## Access levels
| Level | Meaning |
|---|---|
| L0 | No permission |
| L1 | Normal/runtime or special permission granted in Settings (WRITE_SETTINGS, usage access, READ_MEDIA_IMAGES, All-files) |
| L2 | Elevated mode: Shizuku (or adb) running and permission granted to the app |

## F1 Battery health (Wave A, L0)
Story: as the owner, I see what my phone reports about its battery.
- F1.1 Shows level, charging status, temperature, voltage, health class, technology, charge counter. AC: values match `dumpsys battery` within normal drift on A063 (M).
- F1.2 Shows cycle count if `EXTRA_CYCLE_COUNT` is populated; otherwise "Not reported by this phone". AC: no number is shown when the API returns no value (U, M). [spike]
- F1.3 Any capacity estimate is labelled "estimate", explains how it is derived, and is hidden unless a design capacity is known. AC: no "health %" without a labelled method (U).
- F1.4 Refreshes while the screen is open. AC: updates within 5 s of a plug/unplug event (I).
- Permissions: none. Denied: n/a.

## F2 Optimizer shortcuts (Wave A, L0)
Story: one tap to the system screens that save power.
- F2.1 Buttons open: Display settings, Battery saver, All apps list, App battery usage/optimization list. AC: each opens the matching system screen on A063 or shows "not available on this phone" (M).
- F2.2 Missing target activity never crashes. AC: unit test with resolver returning null shows the fallback message (U).
- F2.3 Shows current state where readable without permission (battery saver on/off). AC: matches system state (M).
- F2.4 Does not claim to change refresh rate or battery saver itself. AC: copy review.
- Permissions: none. Denied: n/a.

## F3 Home-screen widget (Wave A, L0)
- F3.1 Widget shows battery level/status and shortcut buttons (battery saver screen, display settings, open app). AC: added on A063 home screen, buttons work (M).
- F3.2 Widget never shows "boost" or "clean" labels; Wave B actions may be added only when the underlying feature is available and L2 is active. AC: copy review.
- F3.3 Widget survives reboot and app update. AC: M.
- Permissions: none. Denied: n/a.

## F4 Guided cache helper (Wave A, L0 plus optional usage access)
Story: reduce the tapping when clearing caches app by app.
- F4.1 Lists apps (launchable apps via launcher-intent query; no `QUERY_ALL_PACKAGES` in Wave A). AC: list matches the launcher on A063 (M).
- F4.2 Shows cache size per app only if available (usage access + storage stats); otherwise lists apps without sizes. AC: no size shown when unavailable (U). [spike]
- F4.3 Select apps, then a guided queue opens each app's App Info screen one by one with a "Next" action. AC: queue order respects selection; back/skip works (I, M).
- F4.4 Copy states honestly: "Opens each app's storage screen. You tap Clear cache." AC: copy review.
- Permissions: usage access (special, optional). Denied: list without sizes; queue still works.

## F5 Brightness presets (Wave A, L1)
- F5.1 Preset buttons: auto-brightness off, brightness 20 %, restore previous values. AC: values set and restored on A063 (M, U for mapping 20 % to the 1..255 range).
- F5.2 Stores the previous brightness and mode before changing; "Restore" returns them. AC: U.
- F5.3 Requests WRITE_SETTINGS in onboarding or on first use with an explanation; if denied, the button opens the grant screen. AC: M.
- Permissions: WRITE_SETTINGS (special). Denied: button deep-links to Display settings instead.

## F6 Memory info (Wave A, L0)
- F6.1 Shows total/available RAM from `ActivityManager.getMemoryInfo` and low-memory flag. AC: plausible vs `/proc/meminfo` via adb (M).
- F6.2 No kill/boost button on this screen; text explains Android manages memory itself. AC: copy review.
- Permissions: none.

## F7 Batch cache clear (Wave B, L2) [spike]
Story: clear caches of many apps in one go.
- F7.0 Spike: determine on A063 which shell route clears other apps' caches (candidate: package-manager cache trim; unverified) and that it never deletes user data. Output: result recorded in the issue.
- F7.1 User selects apps (or "all by size"); a preview shows apps and estimated sizes; confirmation required. AC: no action without confirm (I).
- F7.2 Reports the measured freed space (before/after), not an estimate. AC: M.
- F7.3 Never uses any command that clears app data (not just cache). AC: code review plus test that blocks such commands (U).
- Permissions: Shizuku permission (L2). Denied/not running: show setup guide and fall back to the F4 guided queue.

## F8 Stop background apps (Wave B, L2) [spike]
- F8.0 Spike: confirm force-stop via elevated shell works on A063 and what restarts.
- F8.1 Lists candidate apps, excludes a protected list (system UI, launcher, keyboard, phone/dialer, this app, and user-defined). AC: protected apps never offered (U).
- F8.2 Preview, confirm, then stop; shows which apps were stopped and a note that they may restart. AC: M.
- F8.3 Copy never promises faster performance or more free RAM; may show before/after available RAM as a measurement. AC: copy review.
- Permissions: L2. Denied: deep-link to the app's App Info (Force stop is one tap there).

## F9 Junk scan (Wave B, L1 or L2) [spike]
- F9.1 Scans: own cache/temp, empty folders, known temp/log patterns (.tmp, .log, thumbnails caches, leftover installer files) in shared storage. AC: findings are real files, each listed with path and size (M).
- F9.2 Uninstalled-app leftovers only where L2 or All-files access can see them; otherwise the category is hidden. AC: no empty "0 files found" claims presented as a clean bill of health (U).
- F9.3 Preview grouped by category, per-item or per-category deselect, confirmation before delete. AC: no deletion without confirm (I).
- F9.4 Never deletes inside other apps' private data; never deletes user media. AC: path allow-list test (U).
- Permissions: All-files access (special) and/or L2. Denied: reduced scan on a user-picked folder (SAF).

## F10 Photo finder (Wave B, L1)
- F10.1 Finds exact duplicates (hash) and large photos/videos via MediaStore. AC: finds seeded duplicates on A063 (M, U for hashing).
- F10.2 Optionally detects near-duplicates (similar shots) and labels them "similar", never "identical". AC: copy review.
- F10.3 Compare view; user picks which to keep; delete uses the system delete-request dialog (trash where available). AC: no deletion without the system dialog (I).
- F10.4 Runs entirely on device; scan can be cancelled; handles large libraries without ANR. AC: scan of at least 5,000 images does not freeze the UI (M).
- Permissions: READ_MEDIA_IMAGES (and VIDEO for large videos). Denied: photo-picker mode (user selects a set to compare).

## F11 Large files (Wave B, L1)
- F11.1 Lists largest files (media via MediaStore; Downloads; with All-files access, other folders). AC: sorted by size, paths shown (M).
- F11.2 Delete or open-in-system-viewer with confirmation. AC: confirm required (I).
- Permissions: READ_MEDIA_*, All-files (optional). Denied: media and Downloads only.

## X Cross-cutting
- X1 Onboarding: explains each access (what, why, what stops working if skipped), requests it there, can be skipped; a feature that needs a skipped access asks again at first use. AC: skip then use feature shows the prompt (I, M).
- X2 Permission manager screen in Settings: per-access state (granted/denied/not running for Shizuku), jump to system settings, and a guide to start Shizuku. AC: states match system (M).
- X3 Settings: dark mode (system/light/dark), haptics on/off, sound on/off, permission shortcuts. AC: persists across restart (I).
- X4 Help: what each feature does and its limits in plain language. AC: every feature has a Help entry (U).
- X5 About: app name, version, "Made by Shubham Bhattacharyya", contact details supplied by the owner (value pending). AC: shown; contact field filled before first install of a release build.
- X6 Design: Material 3 Expressive, minimal; adaptive layout using window size classes (compact, medium, expanded). AC: no clipped content at 360 dp and at 840 dp emulated widths; foldable verification route per #21/#22 (M).
- X7 Haptics and sound: tasteful haptic on key confirmations and completion, optional sound; both respect Settings and system haptic setting. AC: M.
- X8 Offline and private: manifest has no `INTERNET` permission; no analytics or network SDKs. AC: manifest check in CI (U).
- X9 Honest copy: all user-facing text avoids "boost", "speed up", "optimize performance", "clean N GB" unless tied to a measured value from this run. AC: a lint/grep check on string resources plus review (U).
- X10 Safety: every destructive or stopping action has preview, confirmation and a protected list; actions log a local history entry (what, when, result). AC: history screen lists the last actions (I).
- X11 Modularity: features built on reusable modules per #21; advanced-layer code (L2, All-files, READ_MEDIA, QUERY_ALL_PACKAGES) is isolated so it can be excluded from a build. AC: a build without the advanced layer compiles and runs Wave A (I).
- X12 Monetization hooks: `Ads` and `Billing` interfaces and a feature-entitlement flag exist with no-op implementations; no ad/billing dependency in the build. AC: dependency check (U).
- X13 Performance: cold start under 1.5 s on A063; scans run off the main thread. AC: M plus a startup measurement.

## Access summary
| Access | Features | Denied behavior |
|---|---|---|
| None | F1, F2, F3, F6 | n/a |
| WRITE_SETTINGS | F5 | Deep link to Display settings |
| Usage access (optional) | F4 sizes | List without sizes |
| Shizuku / adb (L2) | F7, F8, F9 (part) | Guide plus guided queue or App Info link |
| All-files access | F9, F11 (part) | SAF folder pick, media-only |
| READ_MEDIA_IMAGES/VIDEO | F10, F11 | Photo-picker mode, media-limited |

## Honest-claims reference
Allowed: "Shows what your phone reports", "Opens the system screen", "Freed 312 MB (measured)". Not allowed: "Boosts speed", "Frees RAM" as a promise, "Deep clean", "Your phone is at risk".
