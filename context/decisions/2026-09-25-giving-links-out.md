# Giving links out to the donation page

**Date:** 2026-09-25
**Status:** accepted

## Decision

- "Give" links to Prayer.Tools' donation page (`PT_DONATE_URL` with a source tag), from the dashboard, Share, the thank-you, the footer and app settings, never after each prayer.
- With `PT_DONATE_URL` unset there is no donation page, so every Give link is left out (site, emails, admin, and the app via `donate_url: null`) rather than pointing at a page that doesn't exist.

## Why

- Amounts and donors stay out of our DB, and giving never looks tied to access.

## Ruled out

- Payments in prayer.tools
