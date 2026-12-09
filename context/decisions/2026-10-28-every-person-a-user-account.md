# Every person is a user account

**Date:** 2026-10-28
**Status:** accepted

## Decision

- Every verified signup finds or creates a Nuxtinator `users` row; app installs are users without an email. Accounts are created only once the address is verified.
- Each site keeps its own CRM contact per person, linked to the account (`records_entries.user_id`). The account owns name and email; changes reach every site.
- Intercessors are users without memberships; creating a site makes them a champion.
- Public sign-ins are rows in `pt_account_session`, not core's `sessions`. One cookie for the site base host covers My prayer and every subdomain site; custom domains get host-bound sessions through one-time hand-off codes.
- Proving an address resets admin access on an unverified account (password, sessions, social links, pending resets).
- Email change needs a sign-in from the last 15 minutes; the old address gets a 7-day undo link. The admin hand-off works only from a sign-in made in the last 24 hours.
- Cross-origin writes are refused (`Sec-Fetch-Site` / `Origin`), since every subdomain is the same site to the browser.

## Why

- One account links all of a person's campaigns, enables self-service edits and app sign-in.
- Review found that core's refresh accepts any `sessions` row, so public sign-ins stored there became admin refresh tokens.
- Creating accounts at signup let anyone block an address in the admin for days.

## Ruled out

- Core's register route (409 on existing email, needs a password, sends its own English email).
- A separate table for anonymous intercessors: every feature would handle two kinds of person and adding an email would need a merge.
- A cookie per host with a hand-off to every site.
- Merging the public and admin servers.

## Open

- Nothing under the shared cookie's domain may point at a third-party service (docs, status, email click tracking).

## Where it lives now

[plans/README.md](../plans/README.md), [plans/2026-09-24-public-server.md](../plans/2026-09-24-public-server.md), [plans/2026-10-19-architecture.md](../plans/2026-10-19-architecture.md)
