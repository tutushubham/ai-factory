# ADR 0004: Phone Optimizer repo strategy (one multi-module monorepo, extract later)

- Status: Superseded by ADR 0005 (2026-11-27). The owner chose libraries-first instead of monorepo-and-extract. Kept for history; do not follow its Decision section.
- Date: 2026-11-27
- Issue: #21 (parent #19). Related: `projects/phone-optimizer/architecture.md`, `modules.md`

## Context
Phone Optimizer is the factory's pilot. The factory goal is reusable Android modules (design system, onboarding/permissions, settings/help/about, haptics/sound, widget kit, safety/scan utilities, ads/billing abstractions) for future apps. Constraints: one solo owner, personal sideload app, subscription cost limits, no second app exists yet, module APIs will change a lot while the first app and the design system (#22) take shape. The app repo does not exist yet and the template (`android-template`) is a starter, not a library.

## Options
| Option | Reuse | Solo simplicity | CI/cost | Verdict |
|---|---|---|---|---|
| A. One monorepo `phone-optimizer`: `:app` + `core/` + `feature/` + `advanced/` modules + `build-logic` | Good once extracted; boundaries enforced by rules from day one | Best: one clone, one PR per change, atomic refactors | One pipeline | **Recommended** |
| B. Two repos: `phone-optimizer` (app) + `android-modules` (library) joined by `includeBuild`, later published | Best on paper | Two PRs per cross-cutting change, version skew, API churn hits both repos | Two pipelines; publishing a private Maven needs tokens (secrets handling) or paid hosting [K] | Rejected for now: premature, no second consumer to justify the cost |
| C. One repo per module | Maximum | Worst: 15+ repos, 15+ CIs, release choreography | Highest | Rejected: overhead out of proportion for one owner |
| D. Put modules in `android-template` | Looks convenient | Template is copied/forked by "Use this template"; modules would be duplicated, not shared | n/a | Rejected: wrong tool, copies drift |

## Decision
1. Create ONE private repo `phone-optimizer` from `android-template` (owner approval needed to create it). Gradle multi-module as in `architecture.md`; shared infrastructure in `core/`, features in `feature/`, restricted-permission code in `advanced/`; convention plugins in `build-logic/`.
2. Keep the code extractable: `core/*` never depends on `:app`, `feature/*` or `advanced/*`; no app identity (name, About text, help copy, package of the app) inside `core/*` (supplied by `:app` through contracts); `core/*` uses its own root package, distinct from the app's. A CI check enforces the dependency direction.
3. Extract to a separate `android-modules` repo (history-preserving split of `core/` and `build-logic/`, then `includeBuild`, then publishing only if needed) when the **second app starts** (rule of two) or a module API has been stable for two releases. Not before.
4. Play flavor vs advanced build is a Gradle product flavor inside the same repo (`full` includes `advanced/*`, `play` excludes it), not a second repo.
5. Registry entries (`registry/`) are added per module as each matures, pointing at paths and tags in the monorepo; the factory records the extraction as a later ADR.

## Consequences
- Fastest start, atomic refactors while the design system and APIs settle; one CI pipeline (cheapest).
- Risk: reuse discipline is by rule, not by physical separation. Mitigation: dependency-direction check, no app strings in `core/`, extraction trigger above.
- Extraction later costs a day or two of build plumbing (publishing/version catalog), accepted.
- Cross-repo versioning, tokens and package hosting are avoided until a second consumer exists.

## Revisit when
A second app is started, a module needs an independent release, or CI time/repo size becomes a problem.
