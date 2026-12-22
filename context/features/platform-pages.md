# Platform pages

Public pages on the platform host (prayer.tools) that belong to no site: the home page, About, prayer insight, the give page, and the Ramadan pages. The home page is translated; the others are in English only, like the legal pages. Search engines may index all of them. My prayer and the legal pages carry `noindex`, and `robots.txt` on this host blocks only `/api/` and `/my/`.

Paths and redirects are decided in [platform-pages.ts](../../apps/public/server/utils/platform-pages.ts).

| Path | Page |
|---|---|
| `/` | Home |
| `/about` | Our story, what a disciple making movement is, what we mean by strategic prayer |
| `/pray-with-amazing-insight` | The universal and common elements of movements, each with an anchor that About links to |
| `/give` | Give to Prayer.Tools, other ways to give, and the contact form |
| `/giving` | redirects to `/give` |
| `/ramadan` | redirects to the coming Ramadan |
| `/ramadan-<year>` | the coming Ramadan, or a finished year's results |
| `/ramadan_<year>` | redirects to `/ramadan-<year>` |
| `/ramadan-champions` | What leading a Ramadan campaign takes |
| `/ramadan-champions-<year>` | redirects to `/ramadan-champions` |

## Shared parts

The header menu ([PlatformNav.vue](../../apps/public/app/components/PlatformNav.vue)) is the same on all of them. "Manage campaigns" opens the admin app. `PlatformPage` lays out pages made of cards; `PlatformArticle` lays out pages made for reading (About and prayer insight).

The home page shows a Ramadan button from 60 days before Ramadan until it ends.

## The coming Ramadan

`RAMADAN_NEXT_YEAR` in [ramadan.ts](../../apps/public/shared/ramadan.ts) names the year. Its page shows the dates, why to pray and how to start, then the campaigns on a map and in a table. Without any campaigns, the map and table are hidden.

It lists published campaigns made from the Ramadan template, on sites an operator has listed in the directory ([why](../decisions/2026-12-22-ramadan-page-lists-template-campaigns.md)). A site shows at most one. The page reads a saved copy of each site's campaign, `pt_directory_entry.ramadan`. Approving a site writes it, so the site appears at once; the worker's nightly `stats_refresh` job keeps it up to date, so new sign-ups, or a Ramadan campaign created after approval, show the next day.

## Finished years

Each year is a file in `apps/public/server/data/ramadan/`: the intro, the video, the totals and the campaign list with its countries ([why they are saved copies](../decisions/2026-12-22-past-ramadan-pages-are-saved-copies.md)). The map uses the countries; a campaign without one is only in the table.

When a Ramadan is over, add its results file, put it first in `YEARS` in `platform-pages.ts`, and raise `RAMADAN_NEXT_YEAR`. The start dates come from `RAMADAN_START_DATES` ([setup.ts](../../packages/shared/src/setup.ts)).

## Give page

Card gifts open Axia's embedded form in the page ([decision](../decisions/2026-12-22-give-page-embeds-the-gift-form.md)). The project and gift code are constants in [GiveView.vue](../../apps/public/app/components/views/GiveView.vue). "Give" links in site footers, emails, the admin app and the mobile app show only where `PT_DONATE_URL` is set.

## Contact form

The form on `/give` opens a conversation in the staff org's inbox, tagged `contact` and with its topic, and notifies the staff org's admins ([staff-contact.ts](../../packages/shared/src/staff-contact.ts)). It uses the same Turnstile check and rate limits as a site's contact form, grants no email consent and sends no acknowledgement.
