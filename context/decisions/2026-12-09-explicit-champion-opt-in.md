# Champions are opted in to champion updates explicitly

**Date:** 2026-12-09
**Status:** accepted

## Decision

- Tagging a champion (site creation or the `champions.ts` backfill) records a `champion_updates` opt-in unless a choice exists.
- `staff_updates` stays opt-out and unregistered with the CRM.
- The CRM defaults `marketing` / `transactional` are unregistered.

## Why

- Opt-out champions showed "No consent" while receiving mail.
- Reverses the 2026-12-04 opt-out choice (an opt-in checkbox at creation was rejected then because it would start empty).

## Ruled out

- Implicit opt-out membership
- Hiding the defaults
