# A site is a Nuxtinator org; a campaign is a dated run on a site

**Date:** 2026-09-28
**Status:** accepted

## Decision

- A **site** owns the address, domains, team, branding and subscribers. A **campaign** is a dated run on a site; relaunching (Ramadan 2025, 2026) is a new campaign on the same site.
- Each site is a Nuxtinator org on the tenancy layer, with the shared CRM, inbox and marketing layers isolated per site by row-level security.
- One site is the default everywhere; cross-site features are secondary.
- Each site has its own CRM contact per intercessor, so what someone told one site is never visible to another. Bounces and complaints are suppressed per address across all sites.

## Why

- With org = site the database itself keeps a champion's work on one site from reaching any other; the shared layers only understand "the current org", so isolation has to be the tenant.
- Reusable layers bring contacts, conversations and campaign email without building them.

## Ruled out

- User-scoped row-level security without orgs ("no-orgs"): a missing site filter in app code would reach every site a champion runs.
- A single tenant, or two tenants (staff and campaigns): no separation between champions' sites.
- Our own tenancy layer: a fork that stops receiving upstream fixes.

## Where it lives now

[plans/2026-10-19-architecture.md](../plans/2026-10-19-architecture.md)
