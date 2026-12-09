# Landing page per campaign, one campaign switcher, draft campaigns

**Date:** 2026-10-27
**Status:** accepted

## Decision

- Landing content, hero image, share image and share messages belong to each campaign. Color and logo stay site-wide.
- A relaunch copies the previous campaign's landing page; a new main campaign copies the latest main campaign's.
- One shared campaign switcher drives Content, Landing page, Share, Stats, Test emails and the Dashboard, remembered per site until the campaign ends.
- Campaigns start as drafts and open a setup wizard (Content, Landing page, Publish). Drafts stay off the public site except with a preview link; publishing waits for the checklist.
- Signup form and stories stay site-wide.

## Why

- Per campaign was the ask, and it removes the special case of side campaigns having their own landing.
- Color and logo also brand emails and the header, including sends with no campaign.
- A new main campaign starting empty would blank the public page when it takes over the root address.

## Ruled out

- A campaign hub with nested editors (two routes to every editor).
- A guidance-only wizard instead of a real draft state.
- Edit buttons drawn inside the public page.

## Where it lives now

[plans/2026-09-24-admin-app.md](../plans/2026-09-24-admin-app.md), [plans/2026-09-25-campaign-setup.md](../plans/2026-09-25-campaign-setup.md). The preview link format was later replaced: [2026-11-25-stable-preview-key.md](2026-11-25-stable-preview-key.md)
