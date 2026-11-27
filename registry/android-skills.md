# Official Android skills and Android CLI (catalog)

Source: github.com/android/skills (Apache-2.0), release v1.0.24 (2026-11-23), 41 skills. Tool: Android CLI 1.1.16919734 (installed, `cmdline-tools\latest\bin\android.exe`, on PATH). Checked 2026-11-27. Skills follow the open agent-skills standard (SKILL.md).

## Rule (saves tokens)
If an official skill covers the task, use it instead of working from scratch. Install it **per project, only the ones needed**; each skill is a few KB loaded on demand, but every installed skill adds its description to the session context. Do not install the whole set or the global Claude plugin (`/plugin marketplace add android/skills` adds all 41).

```
android skills list --no-metrics
android skills add <name> --agent=claude-code --project=<repo> --no-metrics   # writes <repo>/.claude/skills/<name>/ only
android skills update <name> --project=<repo> --no-metrics                    # update in a PR, not silently
```
Other valid agent targets include `hermes-agent` and `android-studio`, so the same skills carry over if the runtime changes. Commit installed skills in the project repo (small text files) so runs are reproducible; record them in the project's `tech-stack.md`.

## Catalog: skills relevant to our work
| Skill | Use when | Main users | Pilot relevance | Size |
|---|---|---|---|---|
| `android-cli` | Using the CLI (create, run, docs, preview, device, sdk) | all | install in every project | small |
| `adaptive` | Phones, tablets, foldables, window sizes, multi-pane, state across fold/rotate | UX/UI, Architect, Engineer | **high** (foldable requirement) | medium |
| `edge-to-edge` | Insets, system bars, IME, obscured UI | Engineer, UX/UI | high (every screen) | 14 KB |
| `navigation-3` | Navigation 3, scenes, dialogs, bottom sheets, deep links, backstacks | Architect, Engineer, UX/UI | high | 6.6 KB |
| `glance-canonical-layouts` | Home-screen widget layout patterns | UX/UI, Engineer | high (widget) | medium |
| `glance-appwidget-updates-and-memory` | Widget state updates, WorkManager syncs, bitmap memory limits | Engineer | high (widget) | medium |
| `testing-setup` | Testing strategy, unit/UI/screenshot/e2e harnesses | Architect, QA, Engineer | high | 10 KB |
| `android-permissions-security` | Manifest and permission audit, runtime permission flows, IPC security | Reviewer, Architect, Engineer | **high** (permission-heavy app) | 29 KB |
| `android-intent-security` | Intent redirection, exported components, incoming intents | Reviewer, Engineer | medium | 23 KB |
| `play-policy-insights` | Audit code against Play policy and declarations (permissions, data safety, identity) | Reviewer, Product & Research | **high** (Play target); needs code to audit | 8 KB |
| `jetpack-compose-performance` | Recomposition, jank, lag | Engineer, Reviewer | medium | 21 KB |
| `r8-analyzer` | R8 keep rules, app size | Engineer, Reviewer | medium (release) | 6 KB |
| `anr-audit-and-fix` | ANR risks and stack dumps | QA, Engineer | medium | 1.7 KB |
| `android-profiler` | Perfetto traces, jank, startup, battery diagnosis | QA | medium | 2 KB |
| `agp-9-upgrade` | Upgrade to AGP 9 | Engineer | none (template already on AGP 9) | small |
| `play-billing-library-version-upgrade` | Upgrade Play Billing versions (not a first integration guide) | Engineer | later (paywall); verify scope | 5.6 KB |

## Not used now (install only if a project needs them)
`camerax`, `media3-cast-integration`, `engage-sdk-integration`, `restore-credentials`, `verified-email`, the digital-credentials set (holder, issuer, verifier, phone-number-verification), `appfunctions`, `litert-lm`, `litert-runtime`, `ml-kit-genai-prompt-api`, `mlkit-agent-api`, `migrate-xml-views-to-jetpack-compose`, `ios-to-android`, `ink-*`, `navigation-event`, `leanback-to-compose-tv-migration`, `android-for-cars-parked-apps`, `wear-compose-m3`, `wear-widgets`, `display-glasses-with-jetpack-compose-glimmer`, `projected-hardware`, `android-jni-security`.

## CLI commands worth using instead of hand-written steps
`android docs search|fetch` (official docs, cheaper than web search for API facts), `android create` (templates), `android describe` (project metadata as JSON), `android preview` (render Compose @Preview to PNG without a device; candidate for large-screen/foldable checks, verify before relying on it), `android layout`, `android screen capture`, `android input` (device UI inspection and control; evaluate against our adb routine before replacing it), `android analyze` (APK/AAB), `android sdk` (installs need approval), `android studio ...` (needs a running Android Studio). Not used without approval: `android init`, `android auth login` (Google sign-in), `android emulator` (no emulator by decision), `android device remote`.

## Telemetry, auth, licence
- Telemetry is on by default (command and flag names, agent names, anonymized stack traces; no command output or paths). Pass `--no-metrics` on every call. A `%USERPROFILE%\.androidrc` file could set it globally; that is a user-level config change, so ask first.
- Core commands need no sign-in. `auth login` is only for Crashlytics signals and remote device reservations.
- Skills repo and the Claude plugin repo: Apache-2.0. The CLI itself is under the Android SDK terms (the first run printed the SDK Terms of Service header); no CLI-specific licence page was found.

## MCP
No official Android MCP server exists: Android CLI is the interface, and Android Studio acts as an MCP *client*, not a server. A CLI call costs far less context than an MCP tool schema, so we use the CLI. Third-party candidates, none installed and none vetted: `mobile-next/mobile-mcp` (Apache-2.0, drives real devices; would control the owner's phone, so gate it), `rnett/gradle-mcp` (Apache-2.0) and `IlyaGulya/gradle-mcp-server` (MIT; its README carries a deprecation notice). Revisit only with a concrete need, and vet like a dependency.

## Change log
| date | change | evidence |
|---|---|---|
| 2026-11-27 | catalog created | `android skills list` (41 skills), repo tree and SKILL.md frontmatter read, scratch install verified (issue #56) |
