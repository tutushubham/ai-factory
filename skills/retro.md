---
name: retro
version: 0.2.1
previous_version: 0.2.0
status: draft
owner_agent: director
---

# Retro: turn lessons into lasting changes

**Use when:** the trigger under "Learning" in `CLAUDE.md` is met, or the owner asks "what did we learn". Every change is a PR the owner merges.

## Procedure
1. Gather the open lessons: `powershell -ExecutionPolicy Bypass -File scripts/lessons.ps1`.
2. For each, look for earlier occurrences with `lessons.ps1 -Find <word>`. If a check, skill or role file already covers the cause, that cover failed: make it a check or rewrite the line.
3. A cause is proven when it occurred twice, was severe (lost work, security, spend) or came from the owner's correction, and its fix has passed a real run.
4. Give every lesson exactly one destination. For a proven one take the first that fits, cheapest to load first: an automated check (test, CI guard, lint rule; open a card in the repo that needs it), a skill, the role's file in `agents/`, `CLAUDE.md`. A fact about one project goes in that project's docs, about this machine in `CLAUDE.local.md`. Anything unproven or not worth keeping stays on its issue, where `-Find` reaches it.
5. Integrate, do not append: fold the fix into the line that already covers that area, state two cases as one rule, and delete what it replaces. Rules carry no issue numbers or stories; the evidence goes in the PR. For a skill, bump `version`, set `previous_version`, add a change-log row, and test the change with Superpowers' `writing-skills` when it is installed.
6. `powershell -ExecutionPolicy Bypass -File scripts/check-size.ps1` must pass. Over a limit, shorten the file or move detail into a skill. Only the owner raises a limit.
7. Open one PR on a feature branch with a table of every lesson and its destination, and the report figures (`lessons.ps1`, `usage-report.ps1`) beside those in the previous retro PR.
8. For each lesson, comment on its issue `**Agent: Director** Retro: <outcome> covers issuecomment-<id>`, with the ids `lessons.ps1` printed. The outcome is the PR that delivers the cover (closes the lesson when merged, reopens it if dropped); `waiting on <card URL>` for a check or docs change still to be built (closes when that card is completed); `local` for `CLAUDE.local.md`; or `no change,` and the reason. With nothing to change in this repo there is no retro PR.

## Inputs / outputs
In: the open lessons and board reports. Out: one PR, cards for automated checks, and a short report.

## Pitfalls
- One-off failures are not rules. Do not promote on a single occurrence unless severe or the owner asked.
- No new reasoning steps or process for its own sake; only failure-then-fix pairs.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft | turn observations into controlled skill changes | template build observations | none yet | draft (first use: next retro) |
| 0.2.0 | has a trigger; each lesson gets one destination, is folded into size-limited files and closes when that PR merges | eleven lessons had been recorded and no retro had run; the owner wants learning that does not grow what agents load | ai-factory#102 | none yet | draft |
| 0.2.1 | skill changes are tested with Superpowers' `writing-skills` when installed | owner added the Superpowers plugin to improve the factory | ai-factory#144 | none yet | draft |
