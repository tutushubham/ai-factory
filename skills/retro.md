---
name: retro
version: 0.2.0
previous_version: 0.1.0
status: draft
owner_agent: director
---

# Retro: turn lessons into lasting changes

**Use when:** the trigger under "Learning" in `CLAUDE.md` is met, or the owner asks "what did we learn". Every change is a PR the owner merges.

## Procedure
1. Gather: `powershell -ExecutionPolicy Bypass -File scripts/lessons.ps1 -All` lists every lesson and the review totals. Open an issue only when its lesson is unclear.
2. Group open lessons by cause and count how often each has occurred, including already processed ones.
3. Sort each group by scope: `general` (this repo or a library), `this-machine` (`CLAUDE.local.md`), `this-project` (that project's docs). Drop tooling noise that cost one call and will not recur.
4. Promote if the cause occurred twice, was severe (lost work, security, spend) or came from the owner's correction, and the fix has passed a real run. Otherwise keep it as an observation.
5. Put each promoted lesson in the strongest place that fits: an automated check (test, CI guard, lint rule; open a card in the repo that needs it), then a skill, then the role's file in `agents/`, then `CLAUDE.md`. For a skill, bump `version`, set `previous_version` and add a change-log row. Delete lines the change makes obsolete.
6. Open one PR on a feature branch listing what was promoted, what was kept and the report figures (`lessons.ps1`, `usage-report.ps1`) beside those in the previous retro PR.
7. On every issue whose lesson you handled, promoted or not, comment `**Agent: Director** Retro: <PR link>`. That closes the lesson.

## Inputs / outputs
In: the lessons and board reports. Out: one PR, cards for automated checks, and a short report.

## Pitfalls
- One-off failures are not rules. Do not promote on a single occurrence unless severe or the owner asked.
- No new reasoning steps or process for its own sake; only failure-then-fix pairs.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft | turn observations into controlled skill changes | template build observations | none yet | draft (first use: next retro) |
| 0.2.0 | has a trigger; lessons name a role, can become checks or role-file lines, and are closed with a comment | eleven lessons had been recorded and no retro had run | ai-factory#102 | none yet | draft |
