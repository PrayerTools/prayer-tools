# The feedback widget signs in by hand-off

**Date:** 2026-12-08
**Status:** accepted

## Decision

- A signed-in public page gets a one-time `feedback` code (120 s) and trades it at the admin's `/api/pt/feedback-token` for a widget token.
- The widget signs out with the person.

## Why

- The public server must not hold the admin app's signing secret.
- Submissions should be linked to the person's account, which prefilled name and email wouldn't do.

## Ruled out

- The public server signing widget tokens
- Prefilling name and email
