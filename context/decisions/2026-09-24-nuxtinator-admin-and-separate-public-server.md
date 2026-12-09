# Nuxtinator for the admin app, a separate public server, a worker

**Date:** 2026-09-24
**Status:** accepted

## Decision

- The admin app (`app.prayer.tools`) is a Nuxtinator host, a single-page app.
- The public site is a separate Nuxt app rendered on the server, on its own process.
- A worker process runs reminders, jobs and sweeps. All three share one Postgres.
- Doxa's campaigns server is a source of patterns (reminder scheduler, check-ins, app inactivity, analytics relay), not a codebase to build on.

## Why

- Nuxtinator already has global users with memberships ("one login, all my campaigns"), row-level security and reusable layers.
- Public pages need server rendering and edge caching for SEO, link previews and fast first paint on low-end phones; Nuxtinator layers had never run with SSR.
- Champion sign-in stays on one origin, so admin cookies are never split across site hosts or custom domains.
- Caching rules become per host ("cache everything" for sites, "never cache" for the admin), and the public server is isolated from admin deploys and load.

## Ruled out

- Doxa as the base: effectively one organisation, SPA only, and Doxa-specific.
- One app for admin and public pages: mixes cached and uncached traffic, and SSR with layers that assumed a SPA.

## Where it lives now

[plans/2026-09-24-public-server.md](../plans/2026-09-24-public-server.md) ("Why a separate app"), [plans/2026-10-19-architecture.md](../plans/2026-10-19-architecture.md)
