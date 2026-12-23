---
name: library-or-app
version: 0.1.0
previous_version: none
status: draft
owner_agent: android-architect
---

# Decide where code goes: library or app

**Use when:** routing a card that adds or moves code, before any of it is written, and when reviewing code for extraction.

## Procedure
1. Take the first row that matches and record it in the routing comment.

   | The code | Goes in |
   |---|---|
   | Carries app name, text, branding or this app's feature logic | App repo |
   | Could be rejected by Google Play | App repo, in a module a `play` build can leave out |
   | Is generic and needed now | Library repo |
   | Might be useful later, or unsure | App repo; move it when a second use appears |

2. An app taken over with `adopt-project` keeps new code in its own repo unless the owner asks for the factory standards.
3. A card that adds or changes a library is not done until that library's entry in `registry/modules.yml` (purpose, usage doc, version, maturity) is updated in a factory PR.

## Inputs / outputs
In: the card, `registry/modules.yml`. Out: the decision in the routing comment; the registry entry when a library changes.

## Pitfalls
- Speculative extraction: "might be useful later" stays in the app.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | the table moved here unchanged from `CLAUDE.md` | only cards that add code need it, but every session loaded it | owner request | none yet | draft |
