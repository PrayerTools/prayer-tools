# Linking Google or Apple to an admin account needs confirmation

**Date:** 2026-12-08
**Status:** accepted

## Decision

- The first Google/Apple link to an account with admin access (password, team role or operator) emails a confirmation.
- Intercessor-only accounts link at once.
- `/my` explains why and that it happens once.
- A 30-minute `pt_identity_link` cookie finishes in the starting browser, and elsewhere a button page is used.
- Extends [2026-11-02-social-sign-in-on-platform-host.md](2026-11-02-social-sign-in-on-platform-host.md).

## Why

- A provider's "verified email" only means the address was verified once; a lapsed or reassigned address would otherwise hand admin access to whoever holds it now.

## Ruled out

- Trusting the provider's verified email for admin accounts
