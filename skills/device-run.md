---
name: device-run
version: 0.1.3
previous_version: 0.1.2
status: draft
owner_agent: qa-director
---

# Run an Android app on a device (adb)

**Use when:** verifying that a debug build installs, launches and survives on the emulator or a connected phone, or running instrumented tests on it.

## Procedure
1. Precondition: `adb devices -l` lists a device in `device` state (not `unauthorized`/`offline`). Use the installed emulator, after checking free disk and memory; hardware, vendor and final checks need the phone. With several devices attached, set `ANDROID_SERIAL` so adb and Gradle use only yours. If the check needs the phone and it is missing: move the card to Blocked, comment the user steps (enable Developer options > USB debugging, connect, File transfer mode, accept the prompt), stop; do not poll. The adb path is in `CLAUDE.local.md`.
2. Record model, Android version and API (`getprop ro.product.model`, `ro.build.version.release`, `ro.build.version.sdk`) in `CLAUDE.local.md`. Never record the serial.
3. Install: `./gradlew installDebug` (see `skills/android-build.md`).
4. Launch: `adb logcat -c`, then `adb shell am start -W -n <applicationId>/.MainActivity` (check `Status: ok`); wait ~4 s; `adb shell pidof <applicationId>` must return a pid.
5. Evidence, local only, in a git-ignored `artifacts/`: `adb exec-out screencap -p > artifacts/launch.png`; `adb logcat -d --pid=<pid> > artifacts/app.log`. View the screenshot locally to confirm the app is in front. Never commit or post raw screenshots/logs (status bar and logs can hold personal data).
6. Crash check: `grep -c "FATAL EXCEPTION\|ANR in" artifacts/app.log`; 0 = pass. Report in words in the issue.
7. Instrumented tests: `./gradlew connectedDebugAndroidTest`; result in `app/build/outputs/androidTest-results/connected/`.
8. Touch only the app under test; no `adb root`, no other packages, no changes to phone settings. One exception, for adaptive layout checks: `adb shell wm size` or `wm density` overrides, only after the owner approves that run. Record the current values first, and always end with `wm size reset` and `wm density reset`, also when a step fails.

## Inputs / outputs
In: the issue, a connected authorized device, debug-buildable project. Out: pass/fail verdict in words, local artifacts, device facts in `CLAUDE.local.md`.

## Pitfalls
- `connectedDebugAndroidTest` uninstalls the app and the test APK when it finishes. Re-run `installDebug` if the app must stay installed.
- Test bug seen: `mutableIntStateOf` inside `setContent` without `remember` resets on recomposition and the click assertion fails; wrap it in `remember`.
- The JUnit XML under `build/` contains the device serial; keep it local.
- AndroidX test libs: use the latest non-alpha version from Google Maven (ext-junit 1.3.0, runner 1.7.0 on 2026-11-27); the metadata `release` tag points at alpha.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft | first real-device run | android-template PR 5 | android-template | draft (one run) |
| 0.1.1 | `wm size`/`wm density` allowed with owner approval and a mandatory reset | the adaptive checks need other widths, which step 8 forbade | phone-optimizer#57 step 24, audit finding QA-14 (ai-factory#139) | none yet | draft |
| 0.1.2 | the installed emulator counts as a device; one device chosen by `ANDROID_SERIAL` | step 1 blocked the card without a phone, though the owner allowed the emulator; several devices are often attached | emulator run in android-libs#72; owner, 2026-12-22 | phone-optimizer | draft |
| 0.1.3 | free disk and memory checked before booting an emulator | an emulator was created on a full, shared machine and the card ran far over | phone-optimizer#33 | none yet | draft |
