# Side campaigns run beside a site's main campaign

**Date:** 2026-10-26
**Status:** accepted

## Decision

- A site can run a short campaign alongside its main one, at `/{slug}`, instead of creating a new site for an event.
- Side campaigns need an end date, have their own landing page, may overlap, and never take the root address.
- While one runs, the site's `/` landing page shows a notice linking to it; the main campaign's other pages don't.
- Side campaigns can use the site's custom consent options. Email audiences pick a campaign by name.

## Why

- Champions were creating many small sites for events.
- Key case: an ongoing country campaign plus a yearly Ramadan campaign on the same site.

## Ruled out

- A "pause my main-campaign reminders during the side campaign" option: not until needed.

## Open

- What happens to side-campaign intercessors when it ends.

## Where it lives now

[plans/2026-09-25-campaign-setup.md](../plans/2026-09-25-campaign-setup.md)
