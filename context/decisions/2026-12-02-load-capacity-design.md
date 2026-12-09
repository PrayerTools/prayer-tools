# Designing for load: cached counts, stats on read, bounded queues

**Date:** 2026-12-02
**Status:** accepted

## Decision

- "Praying now" counts the last 5 minutes and is cached for a minute per site.
- Stats are summed on read: finished days go into `pt_stat_daily` once; later days are live from sessions.
- The prayer page pings at 0, 30 and 60 seconds, then every 60 seconds; the credited gap is capped at 90 seconds.
- Each public process limits requests in flight (default 300) and answers the rest with a fast 503 page in the visitor's language.
- Worker scheduled jobs hold a lease row (`pt_worker_lease`), not an advisory-lock transaction.
- Configuration is read once at startup.
- No transaction waits for a second connection from the same pool.

## Why

- Load tests at ten times the target found each of these as the bottleneck in turn: counting everyone on every ping, deadlocks from a transaction waiting on its own pool, and queueing until the process ran out of memory.

## Ruled out

- Workers sweeping every site to keep stats current.

## Where it lives now

[features/prayer-content/praying-now.md](../features/prayer-content/praying-now.md), [scripts/load/README.md](../../scripts/load/README.md)
