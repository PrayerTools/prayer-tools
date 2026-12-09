# A short personal token

**Date:** 2026-11-17
**Status:** accepted

## Decision

- The personal token (pray `#p=`, calendar) is subscription id + 16-byte HMAC, about 45 characters.
- The site is bound through the signature only.
- It attributes prayers and serves the calendar; it never sets a cookie or session.
- Manage, unsubscribe and leave links keep the long versioned format.

## Ruled out

- A random stored code. Old links were dropped (pre-launch)
