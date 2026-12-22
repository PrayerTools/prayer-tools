# Platform pages

Public pages on the platform host (prayer.tools) that belong to no site: the give page and a page per Ramadan. They are in English only, like the legal pages, and unlike the other platform pages they can be indexed by search engines.

Paths and redirects are decided in [platform-pages.ts](../../apps/public/server/utils/platform-pages.ts).

| Path | Page |
|---|---|
| `/give` | Give to Prayer.Tools, other ways to give, and the contact form |
| `/giving` | redirects to `/give` |
| `/ramadan` | redirects to the newest year |
| `/ramadan-<year>` | that year's results |
| `/ramadan_<year>` | redirects to `/ramadan-<year>` |

## Ramadan pages

Each year is a file in `apps/public/server/data/ramadan/`: the intro, the video, the totals and the campaign list ([why they are saved copies](../decisions/2026-12-22-past-ramadan-pages-are-saved-copies.md)). To add a year, add its file and put it first in `YEARS` in `platform-pages.ts`; `/ramadan` then opens it.

A card on every page invites people to start a campaign for the next Ramadan, dated from `RAMADAN_START_DATES` ([setup.ts](../../packages/shared/src/setup.ts)).

## Give page

Card gifts open Axia's embedded form in the page ([decision](../decisions/2026-12-22-give-page-embeds-the-gift-form.md)). The project and gift code are constants in [GiveView.vue](../../apps/public/app/components/views/GiveView.vue). "Give" links across the site, emails, admin and app show only where `PT_DONATE_URL` is set.

## Contact form

The form on `/give` opens a conversation in the staff org's inbox, tagged `contact` and with its topic, and notifies the staff org's admins ([staff-contact.ts](../../packages/shared/src/staff-contact.ts)). It uses the same Turnstile check and rate limits as a site's contact form, grants no email consent and sends no acknowledgement.
