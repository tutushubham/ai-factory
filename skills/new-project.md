---
name: new-project
version: 0.1.0
previous_version: none
status: draft
owner_agent: director
---

# Start a new project

**Use when:** the owner gives an idea, requirements, documents or repositories for a new app. For an app that already exists use `adopt-project`.

## Procedure
1. Capture the brief in the owner's words in `docs/product.md` of the new repo. Ask at most three clarifying questions, only about things research cannot answer.
2. Search `registry/modules.yml` and `registry/projects.yml` for reusable modules and similar projects. Note the reuse candidates in the brief.
3. Ask the owner to approve creating a private repo, then: `gh repo create <owner>/<name> --private --clone`; copy `templates/project/` into it (README, `docs/`, issue form); fill the README; make the first commit on `main` (the only direct commit); push.
4. Link the board to the repo: `gh project link <n> --owner <owner> --repo <owner>/<name>`. Add the project as an option of the board's `Project` field (see skill `board`).
5. Add the project (name, purpose, repos) to `registry/projects.yml` in a factory PR.
6. Create the first cards on the board: research (Product & Research, status Ready), then requirements, architecture and design as Backlog items that depend on it.
7. Report: repo, board filter, first Ready card, what needs the owner.

## Inputs / outputs
In: the owner's idea or documents. Out: a project repo with README and docs skeleton, board cards, a registry entry.

## Pitfalls
- Do not copy factory files other than `templates/project/` into the project repo.
- Keep the first research card scoped to feasibility, policy and an MVP recommendation before any PRD.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | formalizes the steps used to start phone-optimizer | phone-optimizer setup | none yet | draft |
