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
1. Connection: the tools come from the owner's claude.ai Figma connector (remote server `https://mcp.figma.com/mcp`); no repo config. A runtime without it adds the server once: `claude mcp add --scope user --transport http figma https://mcp.figma.com/mcp`, then `/mcp`, Authenticate, Allow access. Never configure both: the tools would load twice. If the tools are missing or need sign-in, move the card to Blocked with that step for the owner and stop; an unattended run cannot sign in.
2. Mode, from the Figma line in `CLAUDE.local.md` (plan, seat, calls used this month). Re-check with `whoami` (free) when the line is missing or a month old.
   - **Read mode** (Starter plan, any seat): about 20 read calls a month for all projects together, and no canvas writes. Wireframes stay single-file HTML or SVG in the repo. Figma is read only for frames the owner drew and linked on the card: `get_screenshot` once per frame. Before each call check the month's count; at 15, stop using Figma and say so.
   - **Write mode** (Professional or higher, Full seat): 200 read calls a day; steps 3 to 6 apply.
3. One Figma design file per project, named after the app, pages `Foundations`, `Components`, `Screens`. Its link goes at the top of `docs/design.md`. Create it only if none exists; never edit a file the project does not own.
4. Figma's own skills say how to call its tools; load the one a tool needs before calling it (from the Figma plugin, or `get_figma_skill` with `skill://figma/<name>/SKILL.md`, which may count as a call): `figma-use` before every `use_figma`, `figma-create-new-file` before `create_new_file`, `figma-generate-library` for variables and components, `figma-generate-design` for screens, `figma-design-to-code` before `get_design_context`, `figma-generate-diagram` before `generate_diagram`. This skill adds only the factory's rules.
5. Foundations: reuse a Material 3 library first (`search_design_system`, one batched call). Tokens are variables with Light and Dark modes, named as in the project's Compose theme so `get_variable_defs` maps one to one.
6. Screens: one frame per state the spec lists (content, empty, loading, error, offline, permission denied), at compact width (360 dp) plus medium or expanded where the layout changes, built from components and variables, never loose values. Check each with `get_screenshot`.
7. The spec in `docs/design.md` stays the source of truth for behaviour, wording and acceptance criteria and links each frame (`?node-id=`). Figma is the source of truth for visuals; when they disagree, fix the wrong one in the same stage. Flows stay in Mermaid in the repo.
8. Hand-off: the engineer reads the linked frames with `get_screenshot` and `get_variable_defs`; `get_design_context` only when layout detail is needed, translated to Jetpack Compose with Material 3 (Figma has no Compose skill; its default output is React and Tailwind).
9. Design check: the frame's screenshot beside QA's device screenshot; file mismatches as the role file says.

## Inputs / outputs
In: the card, the screen spec, the project's Figma link. Out: frames and variables in the project's Figma file, node links in the spec, the month's call count updated in `CLAUDE.local.md`.

## Pitfalls
- Count every Figma call in the card's `Calls` and in the month's count. Pass a frame or layer link, never a whole page; output is capped at 20 KB per call.
- `generate_image`, `generate_vector_illustration` and Weave tools use paid AI credits: spend, so owner approval first. Canvas writes are free in Figma's beta and will become usage-based.
- No third-party fonts, icons or images without a licence check, and no copying of another product's frames.
- The desktop server (`127.0.0.1:3845`) lacks the write tools.

## Change log (evidence-based; no entry without evidence)
| version | what changed | why | evidence | projects validated in | validation status |
|---|---|---|---|---|---|
| 0.1.0 | initial draft from Figma's MCP documentation | owner asked for Figma-based design | `whoami` on 2026-12-11: Starter plan, Full seat | none yet | draft (unrun) |
