# Site email settings live on the Email page, with their own header and footer

**Date:** 2026-12-11
**Status:** accepted

## Decision

- Everything about how a campaign site's emails look and who they come from is one form in the Email page's Settings tab, for site owners: from name, sending address, reply-to, signature, header layout, name in the header, logo and footer, beside a live preview of the welcome email. Site settings has no Email tab; its old `?tab=email` link opens the new tab.
- Site emails show the logo with the site name beside it unless the site picks another layout (logo above the name, logo only, name only). Without a logo the header shows the name.
- The header uses the site colour. There is no email colour setting.
- The settings are stored in the site's own email settings, only the fields someone chose. Site emails don't read Nuxtinator core's org email look.

## Why

- Corsac: once a site added a logo, its emails lost the campaign name, because the header showed the logo instead of the name. By default the logo and the name should sit side by side.
- Corsac: champions should be able to change the email template the way the staff org changes its email look, as a tab on the Email page, with all email settings moved there, a footer added, and the colour kept as the site colour.
- Claude's argument, accepted: site emails take their colour and logo from the site's look, not from core's email look. Core's form would show the host's look as the default, and its preview is a system email, not a site email. So site emails keep their own settings, with a preview of a real site email.

## Ruled out

- Showing core's email look form to champions under the org's settings: wrong defaults and preview for a site, and site emails would still ignore it.
- A separate email colour: the site colour is the brand everywhere.
- Keeping the sender settings under Site settings: two places to look for email settings.

## Open

- The header name is the site name, not the current campaign's name, because one site email can be about several campaigns.
