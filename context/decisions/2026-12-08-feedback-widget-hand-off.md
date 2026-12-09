# The feedback widget signs in by hand-off

**Date:** 2026-12-08
**Status:** accepted

## Decision

- A signed-in public page gets a one-time `feedback` code (120 s) and trades it at the admin's `/api/pt/feedback-token` for a widget token.
- The widget signs out with the person.

## Ruled out

- The public server signing tokens (it would hold the admin signing secret)
- Prefilling name and email (submissions wouldn't be linked)
