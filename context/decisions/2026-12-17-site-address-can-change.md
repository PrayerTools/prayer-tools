# A site's address can change until someone signs up

**Date:** 2026-12-17
**Status:** proposed

## Decision

- Owners change the site's address from Settings → General ("Site address", Change). The admin reloads under the new `/@slug`.
- Only while no one has signed up. Once anyone has, the dialog shows how many and the address can't change; the server refuses it too. A signup counts once confirmed (email verified, or made in the app) and until the person is deleted, so an unconfirmed or deleted test signup doesn't lock the address. A confirmed "notify me when it runs again" request counts too: those people got emails linking to the address, and the form shows on a campaign that ended with no signups.
- The old address isn't kept: old links stop working, and another site can take it.
- Emails follow the new address unless the site set its own sending address.

## Why

- A tester looked in Settings for a way to rename the site's link and found none. The new-site form already said the address could be changed later, and `PUT /api/pt/site/slug` existed without a screen.
- Before anyone signs up, no emails link to the address, so changing it breaks little. After, emails, the app and one-click unsubscribe all rely on it, and redirecting the old address safely would take much more work.

## Ruled out

- Redirecting the old address to the new one, so the address could change at any time: unsubscribe and other actions in sent emails, and the app, would each need handling, and the old address would have to stay reserved.

- Also locking the address once the site's inbox has conversations, since replies go to `<slug>@<domain>` and the next site to take the old address would get them: Corsac judged that with renames possible only before anyone signs up, there is little or no inbox activity or email to go to the wrong place.

## Open

- Admin bookmarks under the old `/@slug` stop working.
- Links shared outside email (posts, QR codes) before anyone signed up stop working.
