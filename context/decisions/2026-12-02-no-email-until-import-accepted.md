# No email during the WordPress import

**Date:** 2026-12-02
**Status:** accepted

## Decision

- The worker is stopped for the whole import and started only after the acceptance checks pass and DNS has switched.
- The importer never sends confirmation emails; `scripts/wp-import/confirmations.ts` queues them afterwards (dry run by default).
- The import runs on the server, next to the databases.

## Why

- The worker sweeps continuously, so reminders would start per site the moment that site's import committed.
- If the import had to be redone, people would get emails twice.
- Over a slow link every one of hundreds of thousands of queries pays the round trip.

## Ruled out

- Sending confirmations from the importer (`--send-confirmations`).
- Running the import from a laptop against a remote database.

## Open

- Reminders that come due while the worker is stopped are sent up to 6 hours late on restart; the plan says they are skipped.

## Where it lives now

[plans/2026-09-24-migration.md](../plans/2026-09-24-migration.md)
