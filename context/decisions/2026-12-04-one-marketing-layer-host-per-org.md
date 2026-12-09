# One marketing layer, one host per org

**Date:** 2026-12-04
**Status:** accepted

## Decision

- One marketing layer with a `MarketingHost` per org: the campaign host for sites, the generic host elsewhere (CRM consent and tag audiences, org sender, each person's language).
- Routing is in `apps/admin/server/marketing-hosts.ts`.
- Multi-site sends and templates are for campaign sites only.

## Why

- Two layers would duplicate everything and claim the same app id, routes and tables twice.

## Ruled out

- Two marketing layers
