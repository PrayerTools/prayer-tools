# Legacy hosts skip the sign-in confirmation

**Date:** 2026-12-02
**Status:** accepted

## Decision

- Sign-in from a `PT_LEGACY_SITE_HOSTS` domain hands off without asking, because the platform owns it.
- Custom domains the person hasn't joined still ask, in a modal showing the address and the read-only name and email.
- Cancel, Esc or clicking outside returns without signing in.

## Ruled out

- An editable name field
