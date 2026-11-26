# Phone Optimizer: Design Decisions, Gaps and Usability Test Plan

Owner: UX/UI Designer. Issue #22. Related: `design-system.md`, `ux-flows.md`, `screens/`. Labels: **[A]** assumption, **[U]** unverified.

## 1. Decisions (recommended, awaiting owner approval)
| # | Decision | Why |
|---|---|---|
| D1 | Material 3 (Compose Material3 1.5.0 stable, 2026-11-18) with Expressive motion/shape bias; stable APIs only by default | Expressive core is stable in 1.5.0; some visuals still experimental |
| D2 | Dynamic color default on, static teal fallback, light/dark/system | Owner's phone is Android 15; fallback keeps it deterministic |
| D3 | Three destinations (Home, Tools, Settings); Wave B under Tools > Advanced | Minimal, honest, scales to rail on large screens |
| D4 | `ProvenanceLabel` on every number (Reported/Measured/Estimate/Not reported) | Makes honest claims structural (X9) |
| D5 | Destructive pattern: preview, confirm sheet, protected rows, measured result, undo where possible, local history | X10, PRD principle 3 |
| D6 | No analytics; events are local history only | X8 |
| D7 | Haptics through platform constants; sound off by default, system effects only, no bundled audio | License-free, respects system settings |
| D8 | Original "care ring" icon concept; no booster cliches | Avoids copied artwork |
| D9 | Added a History screen spec (X10 needs it but it was not in the screen list) | Completeness |
| D10 | Onboarding starts with "Start" to Home; access setup is an optional second step | Wave A needs none; reduces nagging |

## 2. Decisions needed from the owner
1. Approve the design direction (D1-D10) before the design-system module is built.
2. Brand: keep seed teal `#2F6F73` and "care ring" icon concept, or give a color/style preference. App name final? (Working title kept.)
3. Allow experimental Expressive APIs (`LoadingIndicator`, `MaterialShapes`) with opt-in, or stable only? Recommendation: stable only in v1.
4. Sound: none, system click only (recommended), or a custom completion tone (needs an original or CC0 sound and license record).
5. History retention default: 200 entries or 90 days.
6. Battery capacity estimate: wanted at all? Confirm A063 design capacity if yes; default hidden.
7. Pin Material3 at 1.5.0 (9 days old) or 1.4.x (stable, loses the expressive stable APIs)? Recommendation 1.5.0, Architect confirms in `tech-stack.md`.

## 3. Requirement gaps and questions sent to Product & Research
- X10 asks for a history screen; not listed in the PRD scope. Added (D9).
- F8 candidate-app source is unspecified (running list is limited; usage stats needs usage access).
- F4 list scope: include system apps? Default yes.
- F5: is the 20% preset a fixed value or user-editable? Default fixed, optional slider.
- X5 contact details pending.
- X3 has no "use wallpaper colors" toggle; added as a Settings extra.
- No requirement needs a deceptive or Play-risky UI pattern. All flagged copy is within the honest-claims reference.

## 4. Usability test plan (owner runs on the Nothing Phone (1), about 30 minutes)
Participants: the design asks for 5 people; the owner is a real but biased user, so ask 4 others (family, friends) to try Wave A tasks; Wave B tasks only for the owner (needs Shizuku). Observe, do not coach. Record time and errors on paper. [A: no real users involved yet; all findings from this doc are heuristic until run.]
| # | Task (no hints) | Success looks like | Measure |
|---|---|---|---|
| T1 | Find out the battery temperature and whether the phone reports cycle count | Reads value and "Not reported" correctly | time, misread |
| T2 | Open the setting to turn on Battery saver | Reaches the system screen in 2 taps | taps |
| T3 | Dim the screen to 20% then put it back | Uses presets and Restore; copes with the permission prompt | errors, time |
| T4 | Clear the cache of 3 apps with the guided helper | Completes the queue | time, hesitation |
| T5 | Say what the app will and will not do before allowing anything (onboarding) | States skip/no-access consequences | comprehension |
| T6 (owner) | With Shizuku stopped, open Batch cache clear and explain what is wrong and what to do | Understands "not running" card | time, errors |
| T7 (owner) | Delete 5 files in Junk scan, then say what was deleted and how much was freed | Reads measured result; finds history | comprehension |
| T8 | Add the widget and use a button | Works | success |
| T9 | Change font size to largest and display size to largest, repeat T1 | No clipped content | defects |
Post-task questions (3): "What did you think the app did?", "Did any text feel pushy or unclear?", "Anything you were afraid to tap?". Rate each task: success / success with help / fail. Defects go to issues with severity. Also run the A63 checks: TalkBack on for T1-T3, animation scale off for T3, 200% font.

## 5. Open assumptions summary
- All colors, spacing and copy are drafts; contrast not yet measured (needs generated scheme).
- Foldable/tabletop behavior is a design intent, not verified on a device (see `ux-flows.md` section 6).
- Shizuku setup steps on Nothing OS and trash retention are unverified.
- Android API availability for some haptic constants is from background knowledge [U]; Engineer verifies in the API reference.
