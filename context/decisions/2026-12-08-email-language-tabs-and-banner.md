# Email composer language tabs and the email banner

**Date:** 2026-12-08
**Status:** accepted; the campaign site email header superseded by [2026-12-11-site-email-settings-on-the-email-page.md](2026-12-11-site-email-settings-on-the-email-page.md)

## Decision

- The composer shows tabs only for the source language, added languages and saved versions with text. An "Add language" menu lists the audience's languages first, with how many people read each; every language stays available.
- The staff org's emails use its saved Email settings look.
- The Banner setting (logo above the name, beside it, logo only, name only) lives in Nuxtinator core's email look and is stored only when chosen.
- Campaign site emails keep their header (logo on the left, else the name).

## Why

- 26 tabs squeezed every label away.
- Core's look save drops unknown keys, and core's preview and system emails should match.
- Many site logos already contain the name; a centred logo with the name under it would show the name twice on every reminder.

## Ruled out

- A prayer.tools copy of core's look page with its own setting (drifts, preview wouldn't match).

## Open

- A banner choice per email, and for campaign site emails.

## Where it lives now

[plans/2026-09-24-admin-app.md](../plans/2026-09-24-admin-app.md)
