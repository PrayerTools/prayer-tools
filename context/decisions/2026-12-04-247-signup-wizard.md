# The 24/7 signup wizard

**Date:** 2026-12-04
**Status:** accepted

## Decision

- 24/7 signup is a 3-step wizard.
- Slots are filtered by time of day and show counts, and covered slots stay pickable.
- Reminders go two hours before each time, without asking ("Prayer at {time}"), and each slot gets its own reminder (`slot_key`).
- Other goals keep the two-column form.

## Ruled out

- A "pray whenever I can" path
- A language field
