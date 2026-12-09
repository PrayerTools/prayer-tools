# The rail is the only main navigation

**Date:** 2026-10-19
**Status:** accepted

## Decision

- The admin's rail is the only main navigation; there is no app sidebar. Sections with several pages use in-page tabs.
- Every rail entry means "this, for the current site". Switching sites is the header switcher's job.
- Multi-site sends are never in navigation: they appear in the Email list's overflow menu and on Library templates, only for users who can send on two or more sites.
- Site apps are host-controlled and switched on at site creation (`configureApp(id, { defaultStatus })`).

## Why

- Champions think in one site at a time.
- Two routes to the same editor made navigation confusing.

## Ruled out

- A site sidebar plus a rail for cross-site items.
- Folding apps into another app's sidebar.

## Where it lives now

[admin-navigation.md](../admin-navigation.md)
