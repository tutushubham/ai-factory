---
name: figma
version: 0.1.0
previous_version: none
status: draft
owner_agent: ux-ui-designer
---

# Design in Figma through the Figma MCP server

**Use when:** a design stage creates or changes a design system, a screen or a flow, a design check compares built screens with the design, or an engineer needs a design frame as reference.

## Procedure
1. Connection: the tools come from the owner's claude.ai Figma connector (remote server `https://mcp.figma.com/mcp`), so no repo config is needed. A runtime without that connector adds the server once: `claude mcp add --scope user --transport http figma https://mcp.figma.com/mcp`, then `/mcp`, Authenticate, Allow access. Never configure both: the tools would load twice. If the Figma tools are missing or need sign-in, move the card to Blocked with that step for the owner and stop; an unattended run cannot sign in.
2. Once per project, call `whoami` and record the plan and seat in the project's `docs/design.md` (not here). Writing to the canvas (`use_figma`, `create_new_file`, `generate_diagram`) needs a Professional, Education, Organization or Enterprise plan with a Full seat (a Dev seat writes to drafts only). On Starter, read only and keep wireframes as HTML or SVG in the repo.
3. One Figma design file per project, named after the app, with pages `Foundations` (variables and styles), `Components`, `Screens`, `Flows`. Its link goes at the top of `docs/design.md`. Create it with `create_new_file` only if none exists; never edit a file the project does not own.
4. Foundations: before drawing, `search_design_system` and `get_libraries` for a Material 3 library to reuse. Tokens are Figma variables with Light and Dark modes, named as in the project's Compose theme, so `get_variable_defs` output maps one to one.
5. Screens: build with `use_figma` from the spec, one frame per state the spec lists (content, empty, loading, error, offline, permission denied), at compact width (360 dp) plus medium or expanded where the layout changes. Use components and variables, never loose colours or sizes. Check each result with `get_screenshot` before moving on.
6. Flows stay in Mermaid in the repo; `generate_diagram` makes a FigJam copy only when the owner asks for one.
7. The spec in `docs/design.md` stays the source of truth for behaviour, wording and acceptance criteria and links each screen's frame (a node link, `?node-id=`). Figma is the source of truth for visuals. When they disagree, fix the one that is wrong in the same stage.
8. Hand-off: the engineer reads the linked frames with `get_screenshot` and `get_variable_defs`; `get_design_context` only when layout detail is needed, asking for Jetpack Compose with Material 3 (its default is React and Tailwind).
9. Design check: `get_screenshot` of the frame beside QA's device screenshot; file mismatches as the role file says.

## Inputs / outputs
In: the card, the screen spec, the project's Figma link. Out: frames and variables in the project's Figma file, node links in the spec, the plan and seat in `docs/design.md`.

## Pitfalls
- Read tools are rate limited: Starter about 20 calls a month; Professional Full or Dev seat 200 a day, 10 a minute. Count Figma calls in the card's `Calls`; prefer `get_metadata` and `get_screenshot` over repeated `get_design_context`, and always pass a frame or layer link, never a whole page.
- Tool output is capped at 20 KB per call: work frame by frame.
- `generate_image`, `generate_vector_illustration` and Weave tools use paid AI credits: spend, so owner approval first. Canvas writes are free during Figma's beta and will become usage-based: re-check before relying on them.
- No third-party fonts, icons or images without a licence check, and no copying of another product's frames.
- The desktop server (`127.0.0.1:3845`) lacks the write tools; use the remote one.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft from Figma's MCP documentation | owner asked for Figma-based design | none yet | none yet | draft (unrun) |
