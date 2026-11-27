# ADR 0005: Libraries first, Play-removable flavors, ads-ready (supersedes ADR 0004)

- Status: Accepted (owner, 2026-11-27). Decision 3 (Layout): the owner approved the Architect's recommended choices (layout A, gated libs-first, GitHub Packages, one catalog app, re-plan in `architecture.md` section 11). Still open: repo and Maven group names (decide at LIB-0), and no repo is created until the owner approves LIB-0 and APP-0 explicitly.
- Date: 2026-11-27
- Supersedes: ADR 0004 (monorepo, extract on the second app)
- Issues: #58 (requirements), #59 (architecture and re-plan), #60 (design). Detail: `projects/phone-optimizer/architecture.md`, `modules.md`, `tech-stack.md`

## Context
ADR 0004 recommended one monorepo and extracting modules when a second app starts. The owner rejected deferring reuse: the app's complexity is unknown, so reusable modules should be built now as standalone libraries and tested on their own. The pilot is then built on top of them, so bugs surface through the pilot and are fixed in the modules. The owner also decided that Play publishing stays a later decision, but the structure must make a Play flavor trivial and the Play version will carry ads.

## Decision
1. **Libraries first.** Reusable modules (design system with the adaptive/foldable layer, access/onboarding, settings/help/about, haptics, safety, widget kit, device, prefs, feature API, ads and consent contracts, later scan) are created as standalone, independently consumable and independently tested libraries before the app uses them. The pilot app consumes them and contains feature code and app identity only.
2. **Standalone testing.** Each module has its own unit, Compose and screenshot tests, a contract suite where it defines a contract, and a screen in a small `catalog` app, and passes in its own CI job without depending on the pilot.
3. **Layout (proposed; owner decides).** See "Layout" below.
4. **Play-removable.** Every feature and permission is classified Play-safe (PS), Play-conditional (PC) or Play-problematic (PP) (`requirements.md` section D). PC/PP code, manifest entries and resources live in app-repo `advanced/*` modules that only `fullImplementation` references; a `play` flavor never includes them. CI guards the merged manifest and classpath of each flavor from one policy file.
5. **Ads-ready.** The `play` flavor will have ads. Now: `ads-api` (`AdsProvider`, `ConsentProvider`, placement rules, no-op providers), `ads-ui` (`AdSlot`, adapting to window size and fold through the design-system scaffold), `ads-fake` (labelled test ads proving the swap), placement rules in tests. Later (after vetting and an account): an `ads-admob` library module consumed only by `play`, adding `INTERNET` and `AD_ID` there and nowhere else. No ad SDK in any build now.
6. **Foldable support is built in from the start**: a posture-aware adaptive layer (`AdaptiveInfo` = window size class + posture + hinge, from Compose Material 3 Adaptive and Jetpack WindowManager) lives in the design-system library, verified now by unit, preview, screenshot and Robolectric tests with injected fold states, and later on an emulator and a real foldable. Installing the emulator (about 1-2 GB) needs the owner's approval when foldable verification starts.
7. Approved with this ADR: Shizuku as a spike-only dependency; minSdk 31.

## Layout (proposed)
Options (full comparison in `architecture.md` 2):
| Option | Verdict |
|---|---|
| **A. One library repo, many modules, per-module versions and tags** (artifacts consumed by the app) | **Recommended** |
| B. One repo per module (about 14) | Rejected: 14 CIs and release flows for one owner |
| C. A few repos by domain | Later split point if a domain needs its own rhythm |
| D. Monorepo with the app (ADR 0004) | Rejected by the owner |

Consumption and publishing (recommended):
| Topic | Recommendation |
|---|---|
| Development | Composite build `includeBuild` from the app to the library repo, switched by a user-level Gradle property |
| CI and releases | Published artifacts pinned in the app's version catalog |
| Channel | GitHub Packages (Maven): same host as code and CI, $0 within quota [to verify]; Nexus rejected (a service to run); mavenLocal only to check a publication; Maven Central/JitPack only if the libraries ever go public |
| Tokens | Write with the workflow `GITHUB_TOKEN`; read in app CI with `GITHUB_TOKEN` (package Actions-access) or an owner-stored fine-grained PAT secret; local reads (rare) via user-level `~/.gradle/gradle.properties`; never in a repo; agents never read or print a token |
| Versioning | SemVer per artifact, `0.x` until the pilot consumes it, ABI check and deprecate-then-remove from 1.0, tag `<module>/vX.Y.Z`, per-module changelog, a `bom` once five or more modules are stable |
| Order | Gated libs-first: foundation libraries are published (Gate G1), then the app starts and the rest of the libraries are built just before their first consumer. Strict alternative: all libraries first, same cost |
| Catalog | One `catalog` app with one isolated screen per library (split into per-library samples if it grows past about 15 screens) |

Owner decides: layout (A, B or C), repo and Maven group names, gated or strict order, GitHub Packages as the channel, one catalog app. Then the Director creates the repos and issues (re-plan in `architecture.md` 11: 678 tool calls, about 13.6 working days; Wave A through the first sideload run about 9.4 days).

## Consequences
- More upfront structure (library repo, publishing, standalone harnesses, adaptive layer, ads seam) before the first feature ships. The existing build backlog (#34 to #55) was written for the monorepo and is replaced by the re-plan; none of it starts before the owner approves the re-plan.
- Module API churn is paid across two repos. Mitigation: composite build during development, `explicitApi`, versioning policy, `0.x` freedom until the pilot has consumed a module, gate G1 before app work.
- Reuse is physical, not by rule alone, which fits the factory goal and future apps.
- Libraries are DI-agnostic, so the Hilt-on-AGP-9 risk stays in the app repo.
- Cost: library work happens before visible features. Keep each module small and driven by what the first Wave A features need; Billing and `scan` are not built until needed.

## Revisit when
The owner decides the layout; the first library consumed by the app shows the two-repo split is too costly; a domain needs its own release rhythm (option C); a second app starts consuming the libraries.
