---
name: device-run
version: 0.1.0
previous_version: none
status: draft
owner_agent: qa-director
---

# Run an Android app on a real device (adb)

**Use when:** verifying that a debug build installs, launches and survives on a connected phone, or running instrumented tests on it.

## Procedure
1. Precondition: `adb devices -l` lists a device in `device` state (not `unauthorized`/`offline`). If none: set the task `status:blocked`, comment the user steps (enable Developer options > USB debugging, connect, File transfer mode, accept the prompt), stop; do not poll. Adb path for this machine: `knowledge/dev-machine.md`.
2. Record model, Android version and API (`getprop ro.product.model`, `ro.build.version.release`, `ro.build.version.sdk`) in `knowledge/dev-machine.md`. Never record the serial.
3. Install: `./gradlew installDebug` (Java IPv4 workaround if needed, see `skills/android-build.md`).
4. Launch: `adb logcat -c`, then `adb shell am start -W -n <applicationId>/.MainActivity` (check `Status: ok`); wait ~4 s; `adb shell pidof <applicationId>` must return a pid.
5. Evidence, local only, in a git-ignored `artifacts/`: `adb exec-out screencap -p > artifacts/launch.png`; `adb logcat -d --pid=<pid> > artifacts/app.log`. View the screenshot locally to confirm the app is in front. Never commit or post raw screenshots/logs (status bar and logs can hold personal data).
6. Crash check: `grep -c "FATAL EXCEPTION\|ANR in" artifacts/app.log`; 0 = pass. Report in words in the issue.
7. Instrumented tests: `./gradlew connectedDebugAndroidTest`; result in `app/build/outputs/androidTest-results/connected/`.
8. Touch only the app under test; no `adb root`, no changes to phone settings, no other packages.

## Inputs / outputs
In: task issue, connected authorized device, debug-buildable project. Out: pass/fail verdict in words, local artifacts, `knowledge/` device facts.

## Pitfalls
- `connectedDebugAndroidTest` uninstalls the app and the test APK when it finishes. Re-run `installDebug` if the app must stay installed.
- Test bug seen: `mutableIntStateOf` inside `setContent` without `remember` resets on recomposition and the click assertion fails; wrap it in `remember`.
- The JUnit XML under `build/` contains the device serial; keep it local.
- AndroidX test libs: use the latest non-alpha version from Google Maven (ext-junit 1.3.0, runner 1.7.0 on 2026-11-27); the metadata `release` tag points at alpha.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft | first real-device run | ai-factory #14; android-template PR #5 | android-template | draft (one run) |
