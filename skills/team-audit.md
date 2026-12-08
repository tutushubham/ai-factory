---
name: team-audit
version: 0.1.0
previous_version: none
status: draft
owner_agent: director
---

# Team audit: every role examines the project, the Director decides

**Use when:** the owner asks for an audit, a project is about to reach a milestone, or built work has skipped stages. Finish what exists before adding to it.

## Procedure
1. Read the plan limits (skill `usage`). Make one audit card per role in the project repo, and one Director card that depends on them, all P1. No lower priority card of the project starts until the P1 work is done.
2. Run each role as its own read-only subagent, two or three at a time. Give it its file in `agents/`, its open lessons, its card and the repos; not the other reports, so each view is its own.

| Role | Asks |
|---|---|
| product-research | Does what exists serve the brief? What is missing, unneeded or in the wrong order? |
| ux-ui-designer | Do built screens and components match the specs, and do the specs hold together? |
| android-architect | Are modules, boundaries, dependencies and reuse sound? |
| android-engineer | Does it build from a clean clone? What is unfinished, stubbed or fragile? |
| code-reviewer | Is all the merged code correct and safe, not only recent changes? |
| qa-director | What has been shown to work, on the phone and in CI, and what never ran? |
| documentation | Do README, docs, board and registry match the code? |

3. Each report is one comment on its card: at most 10 findings, each with `must`, `should` or `could`, the evidence (file and line, issue or command output) and the action; then what was not examined, and anything that would make the factory stronger.
4. The card holds the state: if the plan passes 80% of a limit, stop and resume later with the roles that have not reported.
5. As Director, read all reports and decide. Check each `must` against its evidence, merge findings with one cause, settle conflicts between roles and say how, and drop what is not needed.
6. Post one list on the Director card: what is complete, and the actions in order with owner role, estimate and dependencies. Ask the owner to approve it, then make `must` actions P1 cards and `should` actions P2 cards; `could` stays in the report. Fix nothing during the audit.
7. Record a lesson for each defect that a role or check should have caught earlier, and for each factory gap the reports raise; then run `retro`.

## Inputs / outputs
In: a project, its repos, board cards and docs. Out: one report per role, one approved action list, its cards, lessons.

## Pitfalls
- A report without evidence is an opinion; verify it or drop it.
- Seven subagents are a large spend. Audit only what exists, and give each role only what it needs.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | pilot work was merged without review, design check or QA | ai-factory#104, #137 | none yet | draft |
