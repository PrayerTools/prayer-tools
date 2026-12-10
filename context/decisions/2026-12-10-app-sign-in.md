# Google and Apple sign-in in the app merge the phone into the account

**Date:** 2026-12-10
**Status:** accepted

## Decision

- Sign-in in the app is optional. The app keeps working on the phone's anonymous account (`POST /v1/devices`), and "Sign in with Google / Apple" is offered in Settings.
- The app uses the providers' native sign-in sheets and sends the ID token to `POST /v1/devices/me/identity`. The server verifies it against the providers' keys, with the app's audiences (Google: the web's client id, which the app asks for as its server client id, plus `PT_APP_GOOGLE_CLIENT_IDS`; Apple: the bundle id). There is no nonce.
- The account is found as on the web (`accountForIdentity`): by the identity, else by the verified email, else a new account.
- Everything on the phone's anonymous account moves into that account (`joinAppAccount` in `packages/shared/src/app-sign-in.ts`), one site at a time: its app subscriptions, prayer times, prayers and totals, and its devices. Where the account already has an app subscription on a site (another phone), the phone's prayer times and totals join it. The account's web subscriptions stay separate, so the phone's prayer times keep their app reminders and get no email ones. The anonymous account is deleted.
- Once signed in, the account's name and email go on its contact on each of its sites, as a web sign-up's do, so champions see who is praying. The app says so on the sign-in screen.
- An account with admin access (a password, a team role or the operator role) is signed into at prayer level: no `user_identities` row is written, and no confirmation email is sent. Every other account gets the identity linked, as on the web, so the same login works on My prayer.

## Why

- Parity with the web, where Google and Apple sign-in already exist: "we want to have parity with the web in nearly all cases."
- Losing a phone's campaigns or history at sign-in would surprise people, so the phone's data is merged, not replaced.
- The app reaches only prayer data. A linked identity is also a way into the admin app, so writing one onto an admin's account on the strength of a provider login alone would open the admin app to whoever holds that login. The web asks such an account to confirm by email first; the app avoids the question by not linking.

## Ruled out

- Required sign-in at onboarding: it costs installs, and the anonymous path already works.
- Replacing the phone's data with the account's, or asking each time.
- The web's sign-in in an in-app browser with a deep link back: no native sheet (which Apple expects), and a cookie hand-off to manage.
- Moving the phone's prayer times into the account's email subscription: the app manages only its app subscription, and those times would start getting email reminders.
- The web's confirm-by-email step for admin accounts in the app: it would make sign-in depend on the magic-link card.

## Open

- What signing out does to the phone's campaigns and reminders (board card "Decide what signing out of the app does to the phone's campaigns and reminders").
- An admin who never linked that provider and later changes their email isn't found by the old address at the next app sign-in.
- Apple's "Hide my email" gives a relay address, so someone who signed up on the web with their real address gets a second account.
- App Store rule 4.8: Google and Apple ship together.

## Where it lives now

[apps/mobile/docs/data-layer.md](../../apps/mobile/docs/data-layer.md) (A1, A8, A9), and `server/openapi/v1.json` in `apps/public`.
