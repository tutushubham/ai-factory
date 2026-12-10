---
name: team-audit
version: 0.1.1
previous_version: 0.1.0
status: draft
owner_agent: director
---

# Team audit: every role examines the project, the Director decides

**Use when:** the owner asks for an audit, a project is about to reach a milestone, or built work has skipped stages. Finish what exists before adding to it.

## Procedure
1. Read the plan limits (skill `usage`). Estimate the Android Engineer's clean-clone build audit at 40 calls and the Director's consolidation at 40. Make one audit card per role in the project repo, and one Director card that depends on them, all P1, in Backlog: the audit run takes them, not the scheduled check. No lower priority card of the project starts until the P1 work is done.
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

3. Each report is posted on its card: every relevant finding, however many, in one or two lines each with `must`, `should` or `could`, the evidence (file and line, issue or command output) and the action; then what was not examined, and anything that would make the factory stronger. No quota either way: do not cut real findings to look brief, or pad to look thorough. A long report continues in further comments.
4. The card holds the state: if the plan passes 80% of a limit, stop and resume later with the roles that have not reported.
5. As Director, judge every finding on its own merit, not on how many its role raised or how it marked them. Check the evidence, merge findings with one cause, settle conflicts between roles and say how.
6. Post on the Director card: what is complete; the actions in order with owner role, estimate and dependencies; and a table giving every finding one outcome: action now (`must`), later (`should`), or not doing, with the reason. None is left out. Ask the owner to approve it, then make `must` actions P1 cards and `should` actions P2 cards. Fix nothing during the audit.
7. Record a lesson for each defect that a role or check should have caught earlier, and for each factory gap the reports raise. Run `retro` after the `must` actions are done, when their fixes have passed.

## Inputs / outputs
In: a project, its repos, board cards and docs. Out: one report per role, one approved action list, its cards, lessons.

## Pitfalls
- A finding without evidence is an opinion: verify it before deciding, rather than ignoring it.
- Seven subagents are a large spend. Audit only what exists, and give each role only what it needs.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial procedure | pilot work was merged without review, design check or QA | ai-factory#104, #137 | none yet | draft |
| 0.1.1 | estimates for the build audit and the consolidation | both ran about twice the usage formula's figure | phone-optimizer#60 (41 against 20), #62 (45 against 20) | phone-optimizer | draft |
