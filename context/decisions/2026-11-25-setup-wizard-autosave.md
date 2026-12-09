# The setup wizard and landing editor autosave

**Date:** 2026-11-25
**Status:** accepted

## Decision

- The setup wizard's inline steps and the landing editor autosave; changing step saves what's waiting first.
- Autosave doesn't refetch, and nothing saves until the loaded state is marked, so loading (including template text) never triggers a save.
- Creating a campaign stays an explicit button. The Look and sharing rows keep their Save / Cancel buttons.

## Why

- Edits were lost when switching steps.
- Refetching after a save would drop text typed during it.

## Ruled out

- Autosaving the settings rows: it contradicts core's settings-row pattern.
- Autosaving campaign creation: a campaign would be created on the first keystroke.

## Open

- This departs on purpose from core DESIGN.md's SaveBar rule for forms.

## Where it lives now

[plans/2026-09-24-admin-app.md](../plans/2026-09-24-admin-app.md)
