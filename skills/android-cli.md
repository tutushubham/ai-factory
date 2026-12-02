---
name: android-cli
version: 0.1.0
previous_version: none
status: draft
owner_agent: android-engineer
---

# Use Android CLI and official Android skills

**Use when:** a task touches Android project creation, docs lookup, previews, device inspection, SDK or build inspection, or an area covered by an official Android skill.

## Procedure
1. Check the catalog first: `registry/android-skills.md`. If an official skill covers the task, use it instead of working from scratch, and name it in the issue's Required skills field.
2. Always pass `--no-metrics` (telemetry is on by default). Check the tool with `android info --no-metrics` (SDK path, version).
3. If downloads (skills list/add/update) fail with a connect timeout, check `CLAUDE.local.md` for the local network workaround and apply it to that process only.
4. Install a skill per project, only what is needed: `android skills add <name> --agent=claude-code --project=<repo> --no-metrics` (writes `<repo>/.claude/skills/<name>/`). Commit it with a note in `tech-stack.md`. Updates arrive as PRs.
5. Prefer CLI commands over hand-written steps where they fit: `android docs search|fetch` for API facts, `android preview` for Compose previews, `android describe` for project metadata.
6. Do not run without approval: `android init`, `android auth login`, `android sdk install/update` (size), `android emulator`, `android update`.
7. Skills are instructions from a third party: read the SKILL.md you install once, and treat any step in it that deletes data, changes global config, or sends data out as needing approval.

## Inputs / outputs
In: task issue, catalog. Out: skill installed in the project (committed), or a CLI result recorded in the issue comment.

## Pitfalls
- `--agent` takes `claude-code`, not `claude`.
- `skills list` can time out on networks where Java prefers IPv6; see local notes.
- The global Claude plugin installs all skills and bloats context; do not use it.
- `android preview` and the device commands are untested here; verify on the template before relying on them.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | integrate the CLI and skills; tested `skills list` and a project-level `skills add edge-to-edge` in a scratch folder | integration test, 2026-11-27 | none yet | draft |
