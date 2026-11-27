# ADR 0005: Libraries first, Play-removable flavors, ads-ready (supersedes ADR 0004)

- Status: Accepted in principle (owner decisions 2026-11-27). Layout details to be completed by the Architect in issue #59; the owner approves the layout before any repo is created.
- Date: 2026-11-27
- Supersedes: ADR 0004 (monorepo, extract on the second app)
- Issues: #58 (requirements), #59 (architecture and re-plan), #60 (design)

## Context
ADR 0004 recommended one monorepo and extracting modules when a second app starts. The owner rejected deferring reuse: the app's complexity is unknown, so reusable modules should be built now as standalone libraries and tested on their own. The pilot is then built on top of them, so bugs surface through the pilot and are fixed in the modules. The owner also decided that Play publishing stays a later decision, but the structure must make a Play flavor trivial and the Play version will carry ads.

## Decision
1. **Libraries first.** Reusable modules (design system, access/onboarding, settings/help/about, haptics/sound, safety/scan, widget kit, device, prefs, feature API, ads and consent contracts, and similar) are created as standalone, independently consumable and independently tested libraries before the app uses them. The pilot app consumes them and contains feature code and app identity only.
2. **Standalone testing.** Each module has its own unit and Compose tests and is exercised through a small sample/catalog app, without depending on the pilot.
3. **Layout (open, Architect proposes, owner decides before repo creation).** Default recommendation: one multi-module library repo with independently versioned artifacts (not 15+ repos), consumed by the app through a composite build during development and published artifacts when stable. Alternative: one repo per module.
4. **Play-removable.** Every feature and permission is classified Play-safe or Play-problematic. Problematic code, manifest entries and resources live in modules that a `play` flavor does not include. Play-safe features must work without them. CI guards the merged `play` manifest and classpath.
5. **Ads-ready.** The `play` flavor will have ads. Now: `Ads` and consent contracts, ad-slot composables that adapt to size and folds, a no-op provider and a fake provider proving the swap, ad placement rules in the design. Later (after vetting and an account): the AdMob adapter, added only to `play`, with INTERNET and AD_ID only there. No ad SDK in the build now.
6. **Foldable support is built in from the start** (posture-aware adaptive layouts), verified with previews and screenshot tests now and on an emulator and a real foldable later. This reopens the emulator decision (TODO): install when foldable verification starts, with the owner's approval.
7. Approved with this ADR: Shizuku as a spike-only dependency; minSdk 31.

## Consequences
- More upfront structure (library repo, publishing or composite build, standalone harnesses) before the first feature ships. The existing build backlog (#34 to #55) was written for the monorepo and must be re-planned; none of it starts before the owner approves the re-plan.
- Module API churn is now paid across two repos. Mitigation: composite build during development, strict API/internal split, versioning policy from the Architect.
- Reuse is physical, not by rule alone, which fits the factory goal and future apps.
- Cost: library work happens before visible features. Keep each module small and driven by what the first Wave A features need; do not build speculative modules.

## Revisit when
The Architect's layout proposal is approved, or the first module consumed by the app shows the split is too costly.
