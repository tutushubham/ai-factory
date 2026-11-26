# Factory TODO

## Phase 1: Environment
- [x] Assess environment (Git, Python 3.13, Node 22, gh, JDK 21, adb, Android SDK present)
- [x] Decide runtime: Claude Code first, Hermes deferred (ADR 0001)
- [x] Create repo `C:\dev\ai-factory`, architecture doc, ADR 0001
- [ ] Initial commit (needs user go-ahead)
- [ ] Create GitHub repo for the factory (private), needs user approval
- [ ] Confirm Claude Code subscription login works from `C:\dev\ai-factory` and `ANTHROPIC_API_KEY` is unset
- [ ] Check Android SDK: emulator package, system image, AVD (needed by Phase 9)

## Phase 2: Director + project structure (next)
- [ ] `CLAUDE.md` with Director rules, safety rules, budget rules
- [ ] Project brain template (`projects/_template/`) with `PROJECT_STATE.md`
- [ ] Decide task tracker: GitHub Issues + Projects vs. markdown (evaluate simplest first)

## Parked / revisit
- [ ] Hermes as Director: revisit if Anthropic documents a supported subscription route or a paid API budget is approved
- [ ] Usage tracking approach (approximate per-task cost log)
