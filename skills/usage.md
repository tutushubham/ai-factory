---
name: usage
version: 0.1.5
previous_version: 0.1.4
status: draft
owner_agent: director
---

# Estimate, record and report usage

**Use when:** routing a card, finishing a card, or reviewing how much of the subscription the work is taking.

## Procedure
1. **Check the plan.** Read the 5-hour and weekly percentages (in the desktop app, the session usage tool; without one, ask the owner). Above 80% of either, start only cards estimated at 15 or less and tell the owner.
2. **Estimate in tool calls**, for every stage of the card: review fixes, waiting on builds, the separate Verify and Design check agents, and docs and cards count too. Estimate again each time the card is taken: a number on the board may cover Build only, or the writing without its first run.
   - 6 for the card itself (read issue, route, branch, PR, move the card)
   - plus 1 per file to read and 2 per file to create or change
   - plus 3 per build, test or device cycle (two for an untried device profile)
   - for bulk rewrites of existing text, use 1 per 40 lines in place of the per-file counts
   - for a code card, plus half the Build calls again for one review round with blocking fixes and its local CI reruns
   - times 1.5 when something is untried (new tool, first build, new repo)
   - for the whole card before any split, never below 60 for a screen feature, 100 for a takeover that changes the toolchain, 120 for a new high-risk library, or 150 for an audit that also fixes what it finds; a screen that deletes data adds its emulator run and both subagents
   Count subagent calls in the estimate; each subagent re-reads its own context, so add one only when it pays for that.
3. **Decide.** State the number before starting. 15 or less: small. Above 40: split into cards first.
4. **Record** `Estimate` when routing and `Calls`, including subagents' calls, when the card leaves In Progress (skill `board`). Keep a running count and compare it with the estimate at each stage.
5. **Report** weekly or on request: `powershell -ExecutionPolicy Bypass -File scripts/usage-report.ps1` (`-Days 30` for a longer window). Pass its output on; do not recompute it by hand.
6. **Recalibrate.** When five or more finished cards of one task type run above 1.3 or below 0.7 times their estimates, change the numbers above through `retro`.

## Inputs / outputs
In: the card, plan limits. Out: `Estimate` and `Calls` on the card; the report.

## Pitfalls
- Tool calls are a proxy: a call that returns a large file costs far more than a short one. Read only the parts needed.
- Estimating from the title alone runs low. Count the files first.

## Change log
| version | what changed | why | evidence | validated in | status |
|---|---|---|---|---|---|
| 0.1.0 | initial formula | a card ran 60 calls against 25 and said so only afterwards | observed estimate/actual: 25/60 (bulk doc rewrite), 6/12, 10/14, 25/22, 12/8 | none yet | draft |
| 0.1.1 | the estimate covers every stage and is redone at routing | board estimates covered Build only, so two cards passed their stop | phone-optimizer#26, #13 | android-libs#23, #29 | draft |
| 0.1.2 | every kind of stage work is counted, a card taken again is re-estimated, and three kinds of card have a floor | six cards ran well over estimates that left work out | ai-factory#114; FocusFlow#1; phone-optimizer#21, #71; android-libs#63 | none yet | draft |
| 0.1.3 | takes the plan-limit, estimate and `Calls` rules from `CLAUDE.md` | every session loaded rules only routing and closing a card need | owner request | none yet | draft |
| 0.1.4 | floors for audits and destructive screens, untried device profiles counted twice, calls counted at each stage | four cards ran about 2 to 2.5 times their estimates and were not stopped | FocusFlow#15, #16; phone-optimizer#31, #33 | none yet | draft |
| 0.1.5 | a code card's estimate adds a review round with fixes as a number | review fixes were already listed and were still left out | android-libs#75 (about 130 calls against 60) | none yet | draft |
