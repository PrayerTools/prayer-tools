# A site's address is chosen before it is created

**Date:** 2026-10-20
**Status:** accepted; where email identity lives superseded by [2026-12-11-site-email-settings-on-the-email-page.md](2026-12-11-site-email-settings-on-the-email-page.md); that the address never changes superseded (until someone signs up) by [2026-12-17-site-address-can-change.md](2026-12-17-site-address-can-change.md)

## Decision

- The new-site page asks only for the name and the address (filled from the name and checked live).
- Purpose, place and timezone are asked afterwards.
- Email identity lives in Settings → Email with code defaults.

## Why

- The org slug and its `/@slug` address must not change once the site exists.

## Ruled out

- A wizard that creates the site at the end
- A public subdomain kept separate from the slug
