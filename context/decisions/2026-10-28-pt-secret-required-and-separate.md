# PT_SECRET is required and separate from the admin key

**Date:** 2026-10-28
**Status:** accepted

## Decision

- `PT_SECRET` signs every subscriber link and cookie and is required (`required('PT_SECRET')`).
- `JWT_SECRET` stays the admin's session key.

## Why

- The public server and worker must not hold a key that forges admin sessions, the keys rotate separately, and missing settings must fail at startup.

## Ruled out

- One shared secret
- And the fallback chain to `JWT_SECRET` or a dev string
