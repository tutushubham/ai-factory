---
name: retro
version: 0.1.0
previous_version: none
status: draft
owner_agent: director
---

# Retro: turn observations into skill changes

**Use when:** after a multi-issue run or phase ends, or when the user asks "what did we learn". Never automatic; every change is a PR the user merges.

## Procedure
1. Gather in one call: `gh search issues --repo <owner>/<repo> --label learning --state all --json number,title` then read only the `Learning:` comments (`gh issue view <n> --json comments`). Do not reread whole histories.
2. Group entries by cause. Merge duplicates; note how many times each recurred and on which issues.
3. Sort each group by scope: `general` (skill or CLAUDE.md), `this-machine` (`knowledge/dev-machine.md`), `this-project` (that project's brain). Drop tooling noise that cost one call and will not recur.
4. Promote only if the cause recurred at least twice, or was severe (lost work, security, spend), and the fix was validated in a passing run. Otherwise leave it as an observation.
5. For each promotion: edit the skill, bump `version` and set `previous_version`, add a change-log row (what, why, evidence issue/PR, project validated in, status). Keep skills short; delete lines made obsolete.
6. Open one PR on a feature branch with a summary of promoted and rejected observations. Comment on the source issues with the PR link.

## Inputs / outputs
In: `learning`-labelled issues and their `Learning:` comments. Out: one PR (skill edits, knowledge notes, at most a few CLAUDE.md lines) and a short report.

## Pitfalls
- One-off failures are not lessons. Do not promote on a single occurrence unless severe.
- No new reasoning steps or process for its own sake; only failure-then-fix pairs.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft | Phase 6 minimal, from the Phase 7 run | ai-factory #12 | none yet | draft (first use: next retro) |
