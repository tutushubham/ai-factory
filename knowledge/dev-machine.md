# Dev machine facts (this Windows PC)

Machine-specific facts only. Reusable procedures belong in `skills/`. Each line is dated; re-verify before relying on it after a long gap.

- 2026-11-27 Java (JDK 21) cannot download the Gradle distribution (IPv6 connect timeout, while curl works). Workaround: `JAVA_TOOL_OPTIONS=-Djava.net.preferIPv4Stack=true`. CI is not affected.
- 2026-11-27 `ANDROID_HOME` is not set in the shell; use `C:\Users\tutus\AppData\Local\Android\Sdk` (Git Bash: `/c/Users/tutus/AppData/Local/Android/Sdk`).
- 2026-11-27 SDK platform 37.2 was auto-installed by AGP (needed by current AndroidX). Installed: 31, 34-37.x. Emulator package and system images are intentionally not installed: the physical phone is the device target (decision 2026-11-27).
- 2026-11-27 JDK: Temurin 21.0.9 at `C:\Program Files\Eclipse Adoptium\jdk-21.0.9.10-hotspot`. Global `gradle` 9.8.0 (chocolatey) is only for generating wrappers; projects use `./gradlew`.
- 2026-11-27 Git on Windows commits scripts without the exec bit and warns about CRLF; the fixes are per-project (`git update-index --chmod=+x`, `.gitattributes`).
- 2026-11-27 Git Bash `sed -i` with backslash escapes in Kotlin scripts silently changed nothing; use the Edit tool for those.
- 2026-11-27 First Gradle builds take 2 to 3 minutes; use a long timeout.
- 2026-11-27 Android CLI 1.1.16919734 (launcher 1.0.15498356) is installed with cmdline-tools at `C:\Users\tutus\AppData\Local\Android\Sdk\cmdline-tools\latest\bin\android.exe` (on PATH). `android skills list/add` downloads from GitHub and needs the IPv4 workaround above. Telemetry is on by default: pass `--no-metrics`. No `.androidrc` exists; `android init` was not run.
- 2026-11-27 Test phone: model A063 (Nothing), Android 15, API 35, connected by USB, USB debugging authorized. adb at `C:\Users\tutus\AppData\Local\Android\Sdk\platform-tools\adb.exe` (v1.0.41, 37.0.1); not on PATH in Git Bash. Cold launch of the template app ~1 s.
