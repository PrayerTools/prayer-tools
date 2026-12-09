# Production size

**Date:** 2026-12-03
**Status:** accepted

## Decision

- A Premium AMD 2 vCPU droplet (`s-2vcpu-4gb-amd`) running two public server processes behind Caddy.
- The Basic 1 GB managed Postgres plan.
- Ubuntu 26.04.
- Scale up when monitors show a limit.

## Why

- Load tests compared droplet and database tiers one change at a time; the droplet's CPU type mattered and the database tier didn't, at the loads tested.
- Ubuntu 26.04 has security updates until 2031.

## Ruled out

- A larger database up front.

## Open

- The database's connection count has no alert yet.

## Where it lives now

[hosting.md](../hosting.md)
