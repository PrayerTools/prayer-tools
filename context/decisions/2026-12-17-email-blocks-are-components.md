# Email builder blocks are component definitions

**Date:** 2026-12-17
**Status:** accepted

## Decision

- Each block in the drag-and-drop email builder is one definition: its fields (name, label, type, default, choices, limits) and how it looks as email, written as a Vue render function with inline styles.
- The editor node, the settings form, the editor's view of the block, the sent HTML, the plain-text version and the MCP block format all come from that definition.
- Blocks render inside any host's body renderer, so every Nuxtinator host gets the layer's blocks without per-host work. A host adds its own blocks (prayer.tools' campaign card) the same way.
- Blocks are registered with explicit calls wherever email is rendered, including the worker.

## Why

- Adding blocks is the work that repeats. A block is one small file (the campaign card prototype: 36 lines, against about 200 lines in four places for a hand-written node).
- The editor shows the block's own email HTML, so what is edited is what is sent.
- AI drafting through the MCP gets each block's description, input checks and conversion from the same definition, and translation knows which fields are words (Corsac chose B after comparing both on this point).
- Both prototypes produced the same email and scored the same in Mailpit's client compatibility check, so the choice rests on the points above.

## Ruled out

- Hand-written Tiptap nodes per block, with their own settings form and renderer cases
- Nuxt Studio or Nuxt Content as storage or editor (git-backed files, not per-org drafts)
- An embedded third-party email designer (its own document format)

## Open

- A bare side-effect import is dropped from the server build, so registration must stay an explicit call.
