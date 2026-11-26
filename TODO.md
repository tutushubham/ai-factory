# Factory TODO

## Phase 1: Environment (done except GitHub repo)
- [x] Assess environment (Git, Python 3.13, Node 22, gh, JDK 21, adb, Android SDK present)
- [x] Decide runtime: Claude Code first, Hermes deferred (ADR 0001)
- [x] Create repo `C:\dev\ai-factory`, architecture doc, ADR 0001; initial commit
- [x] Verify `ANTHROPIC_API_KEY` unset at User and Machine level (2026-11-27)
- [x] Android SDK check: platforms 31/34/35/36/37, build-tools up to 37, platform-tools, cmdline-tools. **Missing: `emulator` package and any system image/AVD** (install in Phase 9, needs approval; ~1-2 GB)
- [ ] Create private GitHub repo for the factory (needs user approval)

## Phase 2: Director + project structure (in progress)
- [x] `CLAUDE.md` Director, safety and budget rules
- [x] `tasks/` template and `BOARD.md`; `projects/_template/PROJECT_STATE.md`
- [x] ADR 0002 (markdown task tracker) accepted
- [ ] Smoke test: create a dummy task, have the Director route it, check it follows CLAUDE.md and updates BOARD.md; then delete the dummy

- [x] Task-flow smoke test (file format + board update) done inline; the real test (a fresh Claude Code session opened in this folder auto-loading CLAUDE.md) still to do
- [x] Tracker switched to GitHub Issues (ADR 0003 supersedes 0002); issue template and label list in `.github/`
- [x] Private GitHub repo `tutushubham/ai-factory` exists (already contained commit e1d6af3 when checked); status labels applied
- [x] Issue #1 "Define project brain conventions (Phase 4)" routed by the Director in a session in this folder (CLAUDE.md loaded, routing worked); implemented on branch `docs/project-brain-conventions`, awaiting merge approval
- [ ] Optional later: Projects board (`gh auth refresh -s project`)

## Phase 3: Agents and skills (drafted)
- [x] Agent contract template and skill template (with version/evidence change log)
- [x] 7 initial agents: director, product-research, android-architect, android-engineer, qa-director, code-reviewer, documentation
- [ ] Skills are named in agents as "to be written"; write each only when first needed
- [ ] Real run: have the Director route one real task through agents (do this with the first factory task, not a dummy)

## Parked / revisit
- [ ] Hermes as Director: API key now available; reconsider with an explicit budget cap and approval (ADR 0001 item 5)
- [ ] Usage tracking approach (approximate per-task cost log)
