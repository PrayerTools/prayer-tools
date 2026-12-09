# Analytics go through our server to Statinator

**Date:** 2026-09-24
**Status:** accepted

## Decision

- Browser and app events go to our server (`/api/collect` on the site's host, `api.` for the app).
- The server works out the site from the host and forwards to Statinator in the background with location and hashed email.
- `prayer_fuel_viewed` comes from the praying-now ping, so it works on edge-cached pages.

## Why

- Per-site stats, Statinator's allowed-domains list stays small, fewer ad-block losses.

## Ruled out

- The WordPress script posting straight to Statinator
