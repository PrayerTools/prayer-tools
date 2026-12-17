# A site's address can change, and the old one redirects

**Date:** 2026-12-17
**Status:** proposed

## Decision

- Owners change the site's address from Settings → General ("Site address", Change). The admin reloads under the new `/@slug`.
- The change dialog warns that links in emails already sent use the old address and may stop working, and says to change it only before anyone signs up. It shows how many people have signed up; when anyone has, the change needs an "I understand" tick.
- The old `{slug}.prayer.tools` is kept in `pt_site_alias`: the site and `go.` short links on it redirect (302) to the new address while the site is published, and no other site can take that address.
- Emails follow the new address unless the site set its own sending address.

## Why

- A tester looked in Settings for a way to rename the site's link and found none. The new-site form already said the address could be changed later, and `PUT /api/pt/site/slug` existed without a screen.
- Shared links, QR codes and short links keep working through the alias, which was the reason [2026-10-20-site-address-before-creation.md](2026-10-20-site-address-before-creation.md) gave for never changing it.

## Ruled out

- A separate public subdomain kept apart from the org slug: two names for one site.
- Freeing the old address for other sites: their links would land on someone else's campaign.
- Promising that old links always keep working: the redirect covers published sites only, so the dialog warns instead (Corsac asked for the warning).

## Open

- Admin bookmarks under the old `/@slug` stop working.
- Emails already sent from the old sending address get replies at that address.
