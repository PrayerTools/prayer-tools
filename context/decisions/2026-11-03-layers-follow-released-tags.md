# Layers follow released tags

**Date:** 2026-11-03
**Status:** accepted

## Decision

- Every layer is locked to a released tag, with no version range by default (newest tag).
- A major is pinned only during a cutover (now core ^5, inbox ^1).
- A Nuxtinator change ships when it is tagged and a lock update is committed.

## Why

- Tracking master built untested code into production twice (tinfoil crypto, zod 4), cached Docker fetches hid fixes, and 0.x carets held back minors.

## Ruled out

- Master
- Long-term SHA pins
- Cache-busting builds
- Widening 0.x carets
