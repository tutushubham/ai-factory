# ADR 0002: Markdown task files as the initial tracker

- Status: Superseded by ADR 0003 (2026-11-27)
- Date: 2026-11-27

## Context
Need a Kanban lifecycle with task metadata that agents can read and update cheaply. GitHub Issues + Projects is the preferred long-term option, but needs auth, network calls and a GitHub repo per project.

## Decision
Start with one markdown file per task in `tasks/` (YAML-style front matter) plus a generated-by-hand `tasks/BOARD.md` index grouped by status. Files are diffable, work offline, cost no tokens beyond reading the one file, and are runtime-independent.

## Consequences
- No external dependency until Phase 8, where tasks can be mirrored to GitHub Issues (front matter maps 1:1 to issue fields).
- The Director must keep `BOARD.md` in sync (small script can be added if drift occurs).
- Not suited to many concurrent humans. Acceptable for a single-user factory.

## Revisit when
Phase 8 (GitHub workflow), or if BOARD.md maintenance becomes a recurring cost.
