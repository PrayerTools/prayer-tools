# One marketing layer, one host per org

**Date:** 2026-12-04
**Status:** accepted

## Decision

- One marketing layer with a `MarketingHost` per org: the campaign host for sites, the generic host elsewhere (CRM consent and tag audiences, org sender, each person's language).
- Routing is in `apps/admin/server/marketing-hosts.ts`.
- Multi-site sends and templates are for campaign sites only.

## Ruled out

- Two layers (everything duplicated, the same app id, routes and tables claimed twice)
