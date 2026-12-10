# The WordPress cutover

**Date:** 2026-12-08
**Status:** accepted

## Decision

- The bare prayer.tools address moved to v3 on cutover day, not before, so nobody created campaigns on v3 early.
- `campaigns.prayer.tools` and `campaigns.pray4movement.org` redirect to the admin app, keeping the WordPress admin reachable for a rollback.
- WordPress's mail was stopped by removing the prayer campaigns plugin; a rollback reinstalls it.
- WordPress-era cache rules were removed; the new rules exclude names that aren't sites.
- Mail domains: `mail.prayer.tools` carries everything including reminders; `news.prayer.tools` marketing; `inbox.prayer.tools` the inbox and feedback.
- Server addresses stay out of the public repo.

## Why

- Old cache rules cached pages regardless of origin headers, which is unsafe for signed-in views.
- A server's address lets someone send traffic around Cloudflare.

## Ruled out

- A maintenance plugin on WordPress instead of removing the campaigns plugin.

## Where it lives now

[plans/2026-09-24-migration.md](../plans/2026-09-24-migration.md)
