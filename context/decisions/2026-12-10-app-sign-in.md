# Google and Apple sign-in in the app merge the phone into the account

**Date:** 2026-12-10
**Status:** accepted, revised 2026-12-11 (review of PR 79)

## Decision

- Sign-in in the app is optional. The app keeps working on the phone's anonymous account (`POST /v1/devices`), and "Sign in with Google / Apple" is offered in Settings.
- The app uses the providers' native sign-in sheets and sends the ID token to `POST /v1/devices/me/identity`. The server verifies it against the providers' keys, with the app's audiences (Google: the web's client id, which the app asks for as its server client id, plus `PT_APP_GOOGLE_CLIENT_IDS`; Apple: the bundle id). There is no nonce.
- The account is found as on the web (`accountForIdentity`): by the identity, else by the verified email, else a new account.
- Everything on the phone's anonymous account moves into that account (`appSignIn` and `joinAppAccount` in `packages/shared/src/app-sign-in.ts`), one site at a time: its app subscriptions, prayer times, prayers and totals, and its devices. Where the account already has an app subscription on a site (another phone), the phone's prayer times and totals join it. The account's web subscriptions stay separate, so the phone's prayer times keep their app reminders and get no email ones. The anonymous account is deleted once nothing is left on it. One site per transaction means the move can't be atomic, so it can be resumed instead: a sign-in that fails partway leaves the phone on its anonymous account, and signing in again moves the rest.
- Once signed in, the account's name and email go on its contact on each of its sites, as a web sign-up's do, so champions see who is praying. The app says so on the sign-in screen.
- An account with admin access (a password, a team role or the operator role) that the login isn't linked to yet is refused (403 `confirm_on_web`), and nothing on the phone moves. The app says to sign in once on the website with the same login and offers a button to `/my`; the web confirms by email and links the identity, and from then on the app finds the account by it. Every other account gets the identity linked, as on the web, so the same login works on My prayer.
- A phone already signed in to one account that signs in with a login belonging to another account, or to none yet, is refused (409 `signed_in_elsewhere`) and stays on the first. The check reads only, before the account lookup that can create an account or link the login, so a refusal writes nothing. A second provider whose login matches the phone's own account by email is linked to it, as on the web. What switching accounts should do belongs to the sign-out card.

## Why

- Parity with the web, where Google and Apple sign-in already exist: "we want to have parity with the web in nearly all cases."
- Losing a phone's campaigns or history at sign-in would surprise people, so the phone's data is merged, not replaced.
- A linked identity is also a way into the admin app, so it is never written onto an admin's account on the strength of a provider login alone ([2026-12-08](2026-12-08-admin-accounts-confirm-provider-link.md)). A provider's "verified email" isn't always proof that the person holds the address now, so the app doesn't hand such an account's name, email and subscriptions to the phone either until the web has confirmed it. Admins are few and already use the website, so sending them there once costs little.

## Ruled out

- Required sign-in at onboarding: it costs installs, and the anonymous path already works.
- Replacing the phone's data with the account's, or asking each time.
- The web's sign-in in an in-app browser with a deep link back: no native sheet (which Apple expects), and a cookie hand-off to manage.
- Moving the phone's prayer times into the account's email subscription: the app manages only its app subscription, and those times would start getting email reminders.
- The web's confirm-by-email step for admin accounts in the app: it would make sign-in depend on the magic-link card. (Email sign-in came later, by code: [2026-12-16](2026-12-16-app-email-codes-and-run-notices.md).)
- Signing admin accounts in at prayer level without linking the identity (this record's first version): the review of PR 79 pointed out that the phone still received the account's personal data on the strength of the provider's email alone.
- Switching a signed-in phone to the other account, or merging the two: left to the sign-out card.

## Open

- What signing out does to the phone's campaigns and reminders (board card "Decide what signing out of the app does to the phone's campaigns and reminders").
- An admin who never linked that provider and later changes their email isn't found by the old address at the next app sign-in.
- Apple's "Hide my email" gives a relay address, so someone who signed up on the web with their real address gets a second account.
- App Store rule 4.8: Google and Apple ship together.

## Where it lives now

[apps/mobile/docs/data-layer.md](../../apps/mobile/docs/data-layer.md) (A1, A8, A9), and `server/openapi/v1.json` in `apps/public`.
