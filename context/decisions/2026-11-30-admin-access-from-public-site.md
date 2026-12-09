# Getting to the admin from a public site

**Date:** 2026-11-30
**Status:** accepted

## Decision

- An "Admin sign-in" footer link, plus `/admin`, `/wp-admin` and `/wp-login.php` on a site host, redirect to that site's admin.
- "View site" hands over a one-time sign-in that keeps the admin sign-in's age.

## Ruled out

- Forcing a public sign-in first
- A WordPress-style team bar
- Per-page deep links
