# AI Factory

A reusable, AI-run studio for building Android apps. A Director and a small crew of role agents turn an idea into a researched, designed, tested and reviewed app, reusing shared libraries and skills, and getting faster with each project.

## What it shows
- **Agent orchestration:** a Director agent routes cards from one GitHub Project board to eight role agents (product research, Android architect, UX/UI designer, Android engineer, code reviewer, QA, documentation, DevOps). Each role has a written contract covering responsibilities, boundaries, permissions and how its work is judged.
- **Human in the loop:** the Director never publishes, spends or changes its own rules without the owner's approval. A card's PR merges only after its checks and review pass; high-risk work waits in Approval Required.
- **Reuse by design:** shared Kotlin libraries and reusable skills are recorded in a module registry, so each new app starts further ahead.
- **Learning loop:** review findings and failures become lessons, and a retro folds them into checks, skills or role files. Size limits checked in CI keep those files short.
- **Local CI:** PowerShell and Jenkins scripts run a repo's pull request checks on a local machine.
- **Built with it so far:** [Phone Optimizer](https://github.com/tutushubham/phone-optimizer), the first app, and [android-libs](https://github.com/tutushubham/android-libs), the library set its apps share. In progress: Keep or Toss, a gallery cleaner, and a Vietnam travel companion.

**Stack:** Claude Code (agents, skills, plugins), GitHub Projects, Issues and Actions, Jenkins, PowerShell, Kotlin and the Android SDK and CLI.

## Repo map
- Model and rules: [ARCHITECTURE.md](ARCHITECTURE.md), [CLAUDE.md](CLAUDE.md) (the Director's instructions)
- Crew: [agents/](agents/). Procedures: [skills/](skills/)
- Shared assets: [registry/](registry/) (projects, reusable modules, official Android skills)
- New-project starter: [templates/project/](templates/project/)
- Board (all projects): https://github.com/users/tutushubham/projects/2

## Use
Open a Claude Code session in this repo, then:
- `Start a new project: <idea>` runs the `new-project` skill.
- `Take over this app: <folder or repo>` runs the `adopt-project` skill on an unfinished app.
- `Process the Ready cards` routes and runs whatever is in Ready on the board.
- `Audit <project>` has every role examine it and returns one action list (`team-audit` skill).
- `Evaluate this repo: <url>` vets an external repository before any reuse (`repo-intake` skill).
- `Status` reports what is in progress, blocked and waiting for you.
- `What did we learn?` runs the `retro` skill. It also starts by itself when enough lessons are open.
- `powershell -ExecutionPolicy Bypass -File scripts/usage-report.ps1` shows estimated against actual tool calls, bugs and unrun checks per project.
- `powershell -ExecutionPolicy Bypass -File scripts/lessons.ps1` shows open lessons and review findings.

Work waits for you in **Approval Required** and **Review**. Card PRs merge under your standing approval once checks and review pass; rule changes, releases, spending and high-risk cards always wait for you (`CLAUDE.md`, Safety rules).

The Ready check can also be scheduled to run unattended ([ARCHITECTURE.md](ARCHITECTURE.md), Runtime).

An unattended run tells you by mentioning you on the `Owner notifications` issue. To get that on your phone, turn on push notifications for direct mentions in the GitHub app.

## Local CI
Runs a repo's pull request checks on this PC. While GitHub Actions is off, this is the CI a PR needs (`CLAUDE.md`, merging). It builds committed work from the local clones in `C:\dev` and takes its commands from the repo's own workflows. It lists the workflow steps it did not run, and runs no Actions (such as Gradle wrapper validation).

- Once: `powershell -ExecutionPolicy Bypass -File ci/run.ps1 -Repo android-libs -Ref my-branch`
- In Jenkins (`http://127.0.0.1:8090/`): `ci/jenkins.ps1 setup`, then `start`; also `stop` and `status`. The first start asks you to unlock it and create your account; no plugins are needed. It does not start with Windows.
- To mavenLocal: add `-Publish` (and `-Module <name>`), or use the `android-libs-publish` job.

## Requirements
Claude Code signed in with a subscription, `gh` logged in with `repo`, `workflow` and `project` access, JDK 21, Android SDK with platform-tools, a connected Android phone for device tests. Machine-specific notes go in `CLAUDE.local.md` (git-ignored).
