---
name: board
version: 0.3.1
previous_version: 0.3.0
status: validated
owner_agent: director
---

# Read and move cards on the board

**Use when:** finding Ready work, moving or closing a card, adding an issue to the board, setting its fields, or notifying the owner from an unattended run. The board owner and number are in `registry/projects.yml`.

## Procedure
1. List cards: `gh project item-list <n> --owner <owner> --format json -L 1000` (a lower limit cuts the list off without saying so). Filter in the shell (`status`, `agent`, `project` are lowercase properties on each item; `content.number` and `content.repository` locate the issue). Never load every issue. A list goes stale: right before taking a card, read its status again and look for an open PR for it.
2. IDs for edits: `gh project view <n> --owner <owner> --format json` (project id) and `gh project field-list <n> --owner <owner> --format json` (field and option ids).
3. Move a card or set a field: `gh project item-edit --id <item> --project-id <pid> --field-id <fid> --single-select-option-id <oid>`; for the numeric `Estimate` and `Calls` fields use `--number <n>`.
4. New issue: `gh issue create -R <repo> ...`, then `gh project item-add <n> --owner <owner> --url <issue-url> --format json`, then set Status, Project, Agent, Priority, Risk, Approval, Estimate and Task type.
5. Many edits: one GraphQL request with aliased `updateProjectV2ItemFieldValue` calls, sent with `gh api graphql --input <file.json>`. Windows PowerShell strips inner double quotes from command-line arguments, so never pass the query inline. Send at most about 8 updates per request and read the values back: a larger batch applied only partly.
6. Status meanings: Ready = route it; Planning, In Progress = being worked; Review = in code review or waiting for the owner's merge; Testing = checks still to run, listed in a comment; Blocked = needs something, say what in a comment; Approval Required = waiting for the owner; Done = closed, with every check run.
7. Check: `powershell -ExecutionPolicy Bypass -File scripts/board-check.ps1` lists cards with empty fields, a risk below what the title names, a dependency that is not a card, Done with an unrun check, or a missing stage note. It looks at open cards and those closed in the last 2 days (`-Days` to widen). Run it before reporting instead of checking by hand.

## Rules
- Columns: Backlog, Ready, Planning, In Progress, Review, Testing, Blocked, Approval Required, Done. Fields: Project, Agent, Priority, Task type, Risk, Approval, Estimate and Calls (both in tool calls).
- An issue lives in the repo that owns the work and is always on the board. Closed means Done. Sub-tasks are separate issues linked to their parent.
- A check that cannot run yet (no phone, no hardware) is listed in a comment when the card goes to Testing.
- An unattended run notifies with `gh workflow run notify-owner.yml -R tutushubham/ai-factory -f message="..."`: once per run, with links, and only when work is completed, blocked or needs approval, a PR is opened, tests fail or a milestone is reached. The `Owner notifications` issue it writes to is a mailbox, not a task, and stays off the board.

## Inputs / outputs
In: board owner and number. Out: cards in the right column with their fields filled.

## Pitfalls
- The field is named `Task type`: GitHub reserves `Type`.
- A new project name is a new option of the `Project` field. Add it in the GitHub UI (field settings, add option), which keeps existing values; do not recreate the options through the API.
- Board views (Board layout, a "Needs me" filter) and Insights charts are created in the GitHub UI; `gh` cannot create views or charts.
- `gh issue transfer` renumbers issues and drops labels; GitHub rewrites cross-references to `owner/repo#n`.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | board created and 35 cards added and filled through these commands | board setup, 2026-11-27 | phone-optimizer | validated (one run) |
| 0.1.1 | Review, Testing and Done defined apart | cards reached Done with phone checks not run | ai-factory pilot review, phone-optimizer#8 | none yet | draft |
| 0.2.0 | `board-check.ps1` replaces checking by hand | wrong fields and risk, unrun checks and skipped stages were found only by the audit | phone-optimizer#62, #64; android-libs#21, #22 | none yet | draft |
| 0.2.1 | a card's status and open PRs are read again before it is taken | two runs took one card and opened two PRs | android-libs#25 | phone-optimizer (one run) | draft |
| 0.2.2 | Insights charts named as UI-only | the dashboard decision uses them instead of a custom viewer | ai-factory#107 | none yet | draft |
| 0.3.0 | takes the column, field, issue and notification rules from `CLAUDE.md` | every session loaded rules only board work needs | owner request | none yet | draft |
| 0.3.1 | the list limit is 1000 | the board grew from 129 to 168 items in two days, close to the old limit of 200 | board count, 2026-12-25 | none yet | draft |
