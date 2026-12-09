# Data retention

**Date:** 2026-09-25
**Status:** accepted

## Decision

- People are kept while the site exists.
- Unsubscribed subscriptions and archived sites are anonymized after 12 months.
- Raw sessions are dropped after 24 months, only once rollups hold everything that is displayed.

## Why

- Corsac's condition that dropping raw rows changes no stats.
- Accepted cost: new stats can't be backfilled past 2 years. Champions can't shorten the periods yet.
