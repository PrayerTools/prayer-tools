# The app signs in by emailed code, and tells people by push when a campaign runs again

**Date:** 2026-12-16
**Status:** accepted

## Decision

- Email sign-in in the app uses a six-digit code typed into the app, not the web's link. A code works for 15 minutes, once, only on the phone that asked for it, and stops after 5 wrong tries. One address is sent at most 5 an hour and 10 a day, whichever phones ask.
- Signing in with a code moves the phone's anonymous account into the address's account, as Google and Apple sign-in do ([2026-12-10](2026-12-10-app-sign-in.md)). An account with admin access signs in this way too, without confirming on the web first.
- "Notify me when this campaign runs again" in the app is one tap, saved against the phone's account (`pt_app_notify_request`) and answered by a push when the next run opens. It needs no email.
- An email is optional. Once it is confirmed, the person hears both ways, even when the push arrives. The app says first that the site may then send its updates, since the email request carries that consent, as on the web.
- Only campaign and prayer pages open the app. Every other page, and every emailed link, stays in the browser. The app shares a campaign's page on its site's Prayer.Tools address, and has no referral codes.

## Why

- A link only works on the phone that has the app, and needs the app links to be live. People read email on other devices.
- A provider's "verified email" may be old; a code proves the person holds the address now, as My prayer's link does. So admin accounts need no second step, and the phone only gets the prayer side of the account.
- An allow-list of pages means a new kind of emailed link can't be caught by the app by accident.

## Ruled out

- A magic link that opens the app (the plan's shape), and a code and link together.
- An email form before anyone can ask to be notified: it would ask for personal details a push doesn't need.
- Storing app requests in `pt_notify_request`: its rows count by the contact's confirmed address, which an anonymous account doesn't have.

## Where it lives now

`packages/shared/src/auth-codes.ts`, `app-sign-in.ts` and `notify-requests.ts`; `apps/worker/src/daily/runs-again.ts`; `apps/public/server/utils/app-links.ts`; [apps/mobile/README.md](../../apps/mobile/README.md) (Deep links).
