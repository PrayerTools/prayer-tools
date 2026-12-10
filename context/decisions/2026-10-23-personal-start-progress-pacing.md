# Start-anytime campaigns pace by progress

**Date:** 2026-10-23
**Status:** accepted

## Decision

- Start-anytime campaigns run for their longest library's length unless a length is set, and the derived length isn't stored.
- Pacing is by progress (`entries_done` / `advanced_on`): opening the current entry advances at most once per day or week.
- Missed days aren't skipped.
- Reminders drop to weekly after 3 unopened.

## Why

- A start-anytime campaign works like a devotional with clear progress: a missed day is still done, and racing through the whole library in one sitting isn't made easy (Corsac).

## Ruled out

- Calendar pacing
- Amen as the gate
- Working out the position from reading records
- A catch-up cap
