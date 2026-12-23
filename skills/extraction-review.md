---
name: extraction-review
version: 0.2.1
previous_version: 0.2.0
status: draft
owner_agent: android-architect
---

# Extraction review

**Use when:** a project reaches a milestone (first release candidate) or ends. This is how the factory gets faster: reusable parts move into libraries and the registry.

## Procedure
1. List the project's modules and cross-cutting code. For each, apply skill `library-or-app`; code kept in the app that now has a second use is a candidate.
2. Check `registry/modules.yml` for an existing module that should absorb it instead of a new one.
3. Propose extractions as cards: what moves, to which library, the API change, the tests needed. Keep modules small; do not extract speculative code.
4. After the owner approves, extract with tests, publish a new version, and switch the project to the artifact.
5. Update `registry/modules.yml`: version, maturity and `reuse_history` (which projects use the module).
6. Run the `retro` skill.

## Inputs / outputs
In: a project repo and `registry/`. Out: extraction cards, updated registry, and retro changes as PRs.

## Pitfalls
- Reuse by copy-paste is not reuse: the project must consume the published module.
- A module with one consumer stays `experimental`; it becomes `validated` with a second consumer or a week of real use.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | the studio model needs a defined step that compounds reuse | owner's vision | none yet | draft |
| 0.2.0 | uses the one library-or-app rule in `CLAUDE.md` | the criteria applied only at milestones and allowed speculative extraction | owner request | none yet | draft |
| 0.2.1 | points to the `library-or-app` skill | the rule moved out of `CLAUDE.md` | owner request | none yet | draft |
