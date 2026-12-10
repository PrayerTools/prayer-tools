# A campaign's description falls back to "Why we pray", then the subtitle

**Date:** 2026-12-10
**Status:** accepted

## Decision

- Until a campaign has its own description, search results, shared links, the app's site info and the directory listing show the opening of its "Why we pray" text (about 160 characters, cut at a word), else its subtitle, else nothing.
- Each is the text the page shows in that language: the page language, else the site's default language.
- The fallback is worked out each time it is shown and never stored, so a description written later takes over.
- The setup wizard has no link preview step. The launch checklist asks for a description only when the campaign hides "Why we pray".

## Why

- Corsac's call: use "Why we pray" by default in link previews and remove the step from the wizard. Corsac set the order (description, "Why we pray", subtitle, nothing) and asked that it show whatever the page shows.
- Every campaign writes "Why we pray" during setup, so links are rarely empty without asking for another text.

## Ruled out

- A separate link preview step in the wizard.
- Leaving the app and directory on the written description only: they would have been empty for most campaigns.
- A description per language even where "Why we pray" isn't translated: links in that language would have nothing under the title, unlike the page.

## Where it lives now

`campaignDescription` in [packages/shared/src/i18n/landing.ts](../../packages/shared/src/i18n/landing.ts).
