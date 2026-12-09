# Help requests instead of a cross-site inbox

**Date:** 2026-11-16
**Status:** accepted

## Decision

- Anyone who can reply can "Ask Prayer.Tools for help" with a required note.
- Operators are emailed without the conversation, work from a Help requests screen, open the conversation through logged support access, and mark it handled.
- One open request per conversation.

## Why

- A cross-site view of every inbox is too much to read.

## Ruled out

- A cross-site view of every inbox
- Copying the inbox thread component (a `registerInboxThreadAction` hook was added in Nuxtinator instead)
- A reserved tag
