# The public server and worker connect directly with prepared statements

**Date:** 2026-12-02
**Status:** accepted

## Decision

- In production the public server and the worker connect straight to Postgres with `DB_PREPARE=true`.
- The admin app keeps the managed PgBouncer pools with `prepare: false`.
- Connection counts per process are budgeted for the database plan in `deploy/make-env.sh`.

## Why

- With `prepare: false` every parameterized query takes two round trips.
- Prepared statements through the managed PgBouncer fail on every client after any column change, until the pooler recycles its server connections. Directly to Postgres, the driver recovers after one error per connection.

## Ruled out

- `prepare: true` through PgBouncer.
- An idle-in-transaction timeout on the old driver (postgres.js 3 hung when the server ended a transaction's connection).

## Where it lives now

[hosting.md](../hosting.md), [dev-context.md](../dev-context.md)
