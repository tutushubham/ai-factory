# ADR 0003: GitHub Issues as the task tracker

- Status: Accepted (user approval 2026-11-27)
- Supersedes: ADR 0002
- Date: 2026-11-27

## Context
User asked to reuse well-known tools and keep things simple. `gh` is already authenticated (repo, workflow scopes), so Issues work today with no new setup.

## Decision
- One GitHub issue per task, in the repo that owns the work (factory tasks in the factory repo; app tasks in the app's repo).
- Issue form template captures the task fields (type, priority, project, owner, dependencies, acceptance criteria, risk, skills, tests, approval, budget).
- Kanban status = a single `status:*` label (backlog, ready, planning, in-progress, review, testing, blocked, approval-required) and closing the issue = Done. Execution history = issue comments.
- Sub-tasks = separate issues linked with task-list checkboxes (`- [ ] #12`).
- Labels are the status mechanism for now because they need no extra auth. A GitHub Projects board can be added later (`gh auth refresh -s project`) as a view over the same issues, with no change to the data.
- Director uses `gh issue` commands. Moving an issue to `status:ready` triggers routing.

## Consequences
- No local board file to keep in sync. Works from any machine and from Phase 8 PR links (`Closes #n`).
- Requires network and GitHub availability; acceptable.
- Task data lives in GitHub, so `gh issue list --json` exports are the backup path if the runtime or tracker changes.

## Revisit when
Label-based status becomes awkward, then add the Projects board.
