# Architecture

The factory is a reusable organization that builds Android apps, like a studio that makes many films with the same crew, equipment and process. Only the story changes per project.

## Layers
| Layer | What | Where |
|---|---|---|
| Intelligence | Runtime, Director, role agents, skills, learning loop | `CLAUDE.md`, `agents/`, `skills/` |
| Engineering | Git, GitHub, Kotlin, Compose, Gradle, Android SDK and CLI, adb, automated tests, CI | The project and library repos; skills describe how |
| Organization | Board, project docs, module registry, project index, templates, approvals | GitHub Project, `registry/`, `templates/`, each project's `docs/` |

The layers are loosely coupled. All knowledge is plain files and GitHub data, so the runtime can change without losing anything.

## Repos
- **This repo (`ai-factory`)**: the factory only. No project's requirements, code or tasks.
- **Project repos**: one per app. Code, `README.md`, `docs/`, issues.
- **Library repos**: reusable modules built as standalone, independently versioned and tested libraries. Apps consume them. New modules are extracted or added as projects need them, and recorded in `registry/modules.yml`.

## Board
One GitHub Project spans every repo. Columns: Backlog, Ready, Planning, In Progress, Review, Testing, Blocked, Approval Required, Done. Fields: Project, Agent, Priority, Task type, Risk, Approval, Estimate, Calls. Moving a card to Ready is the signal for the Director to route it. The board is the live status of all projects and the future dashboard's data source.

## Roles
| Role | Owns |
|---|---|
| Director | Routing, splitting, dependencies, validation, approvals, reports |
| Product & Research | Research, requirements, PRD, repo evaluation |
| Android Architect | Structure, modules, tech stack, reuse decisions |
| UX/UI Designer | Flows, design system, screens, accessibility, design QA |
| Android Engineer | Implementation, unit tests, branches and PRs |
| QA Director | Test selection, device runs, failure triage |
| Code Reviewer | One focused review per change |
| Documentation | README, docs and registry accuracy |
| DevOps | GitHub Actions, the local Jenkins, build and release scripts, the inventory of environment variables (`registry/environment.yml`) |

A card passes the stages it needs (frame, design, plan, build, review, verify, design check), each worked as its role (table in `CLAUDE.md`).

Each agent has a contract in `agents/`: role, responsibilities, boundaries, inputs, outputs, tools, skills, context, permissions, evaluation, feedback loop, escalation.

## Flow of one project
Idea and brief -> research (feasibility, policy) -> requirements and PRD -> architecture and design -> build in usable slices (the libraries a slice needs, then the app) -> test on device -> review -> PR -> CI -> release readiness -> extraction review. The owner approves scope, architecture, repo creation and every release; card PRs merge on green CI under a standing approval, and rule changes wait for the owner (`CLAUDE.md`, Safety rules).

## Standards for every app
These apply to apps the factory starts. An app it takes over keeps its structure and adopts a standard only when the owner asks.

- Libraries first: generic code an app needs now is built as a standalone library before the app uses it. The app keeps its identity and feature logic, code Google Play could reject, and code not yet shown to be reusable (skill `library-or-app`).
- Play-removable: every feature and permission is classed Play-safe or Play-problematic; problematic code lives in modules a `play` flavor never includes.
- Ads-ready: the `play` flavor gets ads through a provider contract, so the SDK is added to that flavor only.
- Adaptive from the start: window size and fold posture aware layouts, verified by previews, screenshot tests, an emulator and later a real foldable.
- Honest claims: numbers come from the device; no "boost" copy.

## Learning
A failure becomes a lesson on its issue, addressed to the role that should have caught it, and that role reads it before its next stage. `retro` turns proven lessons into automated checks, skills or role files, as PRs backed by evidence. What agents load stays bounded: folded lessons are not read again, and CI limits the size of the rules, role files and skills. Review findings, bugs, unrun checks and estimate accuracy show whether this is working. After each project the Director runs `extraction-review`: reusable parts move into libraries and the registry, so the next project starts faster.

## Runtime
Claude Code on the owner's Pro subscription. Agents design in Figma through the owner's claude.ai Figma connector (skill `figma`). Hermes or any other runtime can replace it because nothing lives in the runtime. Anthropic's terms do not allow routing subscription credentials through third-party tools, so another runtime would use an API key with a budget cap and the owner's approval.

The Director can also run unattended: a scheduled task in the Claude desktop app starts it in this repo, in a git worktree, at times the owner chooses, as long as the app is open and the computer awake. It polls the board, runs the cards in Ready and stops at once when there are none. It never merges, publishes or spends, so work stops at Review or Approval Required. It has no Remote Control and notifies the owner through the `notify-owner` workflow (rule in skill `board`).

## Dashboard
The board plus `registry/projects.yml` and `registry/modules.yml` already give every project's progress and the shared assets. The board's Insights charts are the dashboard: progress per project (cards by Status, grouped by Project), cost per project (sum of Calls by Project) and estimate accuracy (sum of Estimate against Calls). They are made in the GitHub UI and read the same fields. To see what waits for them and act on it from a phone, the owner uses a dashboard page on their own site, a separate project that reads and writes this board directly: it keeps no copy of the board and needs no Claude session. Approve comments `**Owner** Approved.` and moves the card to Ready; Reject comments the reason and moves it to Blocked. The charts stay for cost and estimates. At the end of each run the Director also copies a short status of each repo it worked on to the owner's Notion Projects database (skill `notion-sync`).

## Device
Testing uses the installed emulator, and the owner's physical phone for hardware, vendor and final checks. A real foldable comes when foldable verification starts; installing more emulators or images needs approval.
