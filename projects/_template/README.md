# Project brain conventions

The "brain" is the set of short files in `projects/<name>/` that hold current project facts, so agents load only what a task needs. Copy `_template/` to start a project.

## Required at start (create on day one)
- `PROJECT_STATE.md`: always loaded first. See size rule below.
- `vision.md`: problem, users, success criteria (about 1 page).
- `tech-stack.md`: chosen libraries and versions, one line of rationale each.

## Create on demand (only when first needed)
| File | Create when |
|---|---|
| `prd.md`, `requirements.md` | the first feature needs scoping |
| `architecture.md`, `modules.md` | the first module split or layer decision |
| `design-system.md`, `ux-flows.md`, `screens/<name>.md`, `design-decisions.md` | the first UI work (owner: UX/UI Designer) |
| `coding-guidelines.md` | a convention is repeated or disputed twice |
| `testing-strategy.md` | the first test task |
| `research/` | a research task produces findings (check here before researching again) |
| `adr/` | a decision with trade-offs is made |

Each file stays short (aim for 1 page). Split or prune rather than let one grow.

## PROJECT_STATE.md rule
- At most 40 lines. Sections: Summary, Current focus, Next, Blockers / needs approval, Key decisions, Risks, Pointers.
- Facts as of the `Updated:` date only. History belongs in issue comments and git, not here.
- Decisions are one line each plus a link to the ADR.
- Update it at the end of every task that changes state.

## Retrieval rule
See "Retrieval" in the root `CLAUDE.md`. Read `PROJECT_STATE.md` plus the files for the task type; never load the whole brain.
