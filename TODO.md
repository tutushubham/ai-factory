# Factory TODO

## Phase 1: Environment (done)
- [x] Assess environment (Git, Python 3.13, Node 22, gh, JDK 21, adb, Android SDK present)
- [x] Decide runtime: Claude Code first, Hermes deferred (ADR 0001)
- [x] Create repo `C:\dev\ai-factory`, architecture doc, ADR 0001; initial commit
- [x] Verify `ANTHROPIC_API_KEY` unset at User and Machine level (2026-11-27)
- [x] Android SDK check: platforms 31/34/35/36/37, build-tools up to 37, platform-tools, cmdline-tools. `emulator` package and system images are intentionally not installed (phone is the device target, see Phase 9 decision)
- [x] Private GitHub repo `tutushubham/ai-factory` exists; status labels applied

## Phase 2: Director + project structure (done)
- [x] `CLAUDE.md` Director, safety and budget rules
- [x] Tracker: GitHub Issues (ADR 0003 supersedes 0002); issue template and label list in `.github/`
- [x] Real test: a fresh Claude Code session in this folder loaded CLAUDE.md and routed issue #1 correctly (3 tool calls)
- [ ] Optional later: Projects board (`gh auth refresh -s project`)

## Phase 3: Agents and skills (done for now)
- [x] Agent contract template and skill template (with version/evidence change log)
- [x] 7 initial agents: director, product-research, android-architect, android-engineer, qa-director, code-reviewer, documentation
- [x] First real task routed and executed through the Director (issue #1 -> PR #2)
- [x] 8th agent: `ux-ui-designer` (issue #17): senior-product-designer scope, honest about no real user research
- [ ] Skills are named in agents as "to be written"; write each only when first needed (incl. screen-spec, a11y-review, design-qa, design-system-tokens)

## Phase 4: Project memory (done via PR #2)
- [x] Brain conventions in `projects/_template/README.md`; PROJECT_STATE.md max 40 lines; retrieval rule in CLAUDE.md
- [ ] Verify the Retrieval section in a fresh session on the next real task

## Follow-ups from the first Director run (small)
- [x] CLAUDE.md: low/medium-risk `approval: no` tasks go to a feature branch without asking (Director asked unnecessarily on #1)
- [x] Issue/PR comment format: `**Agent: <role>**` first line (all comments appear as the one GitHub user)
- [ ] Verify both on the next real Director run

## Next phases
- [~] Phase 6 minimal (issue #12): knowledge/dev-machine.md, observation format in CLAUDE.md, skills/retro.md v0.1.0 (draft), android-build v0.2.0; first real retro still to run
- [ ] Phase 5: deepen routing and subtasks as needed
- [x] Phase 7: Android build integration: `android-template` repo (build, unit tests, ktlint, CI green), registry entry; issues #4 to #9 (2026-11-27)
- [x] Phase 7 follow-ups: repo flagged as GitHub template, tag v0.1.0, `skills/android-build.md` v0.1.0 written from observations on #6 and #8 (2026-11-27)
- [ ] Verify the Retrieval rule and the "proceed without asking" rule held during the Phase 7 run (they did: low-risk issues went straight to branches; check again next run)

- [x] Phase 9 phone-first (issue #14, done 2026-11-27): template app installed, launched, no crash, 1 instrumented test green on a real phone; `skills/device-run.md` v0.1.0 (draft); android-template PR #5 merged.
- [x] Decision 2026-11-27: no emulator for now; the physical phone (A063, API 35) is the device target.
- [ ] REVISED 2026-11-27 (ADR 0005): the owner will test foldable support on an emulator and a real foldable later. Install the emulator package and a foldable/resizable image when foldable verification starts (about 1-2 GB, needs owner approval). Until then foldable support is built in and verified by previews, Robolectric and screenshot tests.

## Phase 12: Pilot (Phone Optimizer), started 2026-11-27
- [x] Brief captured in `projects/phone-optimizer/brief.md`; project state seeded; epic and first issues created
- [ ] Research and scope decision -> PRD -> modules-first architecture and design language -> build -> Play readiness (privacy policy, listing, closed testing) -> monetization
- [x] First real run of Product & Research, Architect and UX/UI done (research, PRD, architecture, design, merged); Reviewer still untested
- [x] Owner decisions 2026-11-27 recorded in ADR 0005 (libraries first as standalone libraries, Play-removable flavors, ads-ready, foldable built in; Shizuku spike-only and minSdk 31 approved). ADR 0004 superseded.
- [ ] Revision issues: #58 PRD/requirements, #59 architecture and re-plan (supersedes backlog #34 to #55, do not start those), #60 design updates
- [ ] Owner picks library repo layout (one multi-module library repo recommended vs repo per module) and approves repo creation (#59)
- [ ] Cleanup: remove the 4 leftover subagent worktrees under `.claude/worktrees/` (needs approval); `.claude/worktrees/` now git-ignored

## Android CLI and official skills (issue #56, 2026-11-27)
- [x] Catalog `registry/android-skills.md`, `skills/android-cli.md` v0.1.0 (draft), agents list their official skills, reuse rule in CLAUDE.md
- [ ] Decide: set telemetry off globally via `%USERPROFILE%\.androidrc` (user-level config, needs owner approval)
- [ ] First real use: install `adaptive`, `edge-to-edge`, `navigation-3` etc. in the pilot app repo when it exists; try `android preview` for foldable checks on the template first

## Parked / revisit
- [ ] Hermes as Director: API key now available; reconsider with an explicit budget cap and approval (ADR 0001 item 5)
- [ ] Usage tracking approach (approximate per-task cost log)
