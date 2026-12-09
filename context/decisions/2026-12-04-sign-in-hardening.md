# Sign-in hardening

**Date:** 2026-12-04
**Status:** accepted

## Decision

- Verify links are bound to the address they were mailed to (`verify_email`).
- Invites to existing accounts are pending until accepted, give the same response either way, are capped hourly, and strip markup from names.
- Operators can't use the My prayer → admin hand-off or change their email there.
