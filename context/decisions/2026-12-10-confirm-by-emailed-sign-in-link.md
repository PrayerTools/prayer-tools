# Accounts without a password confirm it's them by emailed sign-in link

**Date:** 2026-12-10
**Status:** accepted

## Decision

- In the admin's "Confirm it's you" prompt, an account with an email address, no password and no operator rights gets "Email me a sign-in link".
- The link signs the person in afresh on My prayer and hands them back to the admin page they were on, where they repeat the action within the step-up window.
- The admin hand-off stays open to accounts without a password or a linked Google/Apple sign-in.
- Nuxtinator core provides the extension point (`registerReauthMethod`, core 5.6.0); prayer.tools registers the method.

## Why

- Champions who sign in by emailed link had no way to confirm, so they could never set a password, link Google or Apple, change their email or delete their account.
- The hand-off is how those champions reach the admin, and it already needs a My prayer sign-in from the last day proven by email; the gap was the prompt, not the hand-off.
- A link that confirmed the session that asked would let someone holding a stolen session be confirmed by the owner's click; signing in afresh in the browser that opens the link avoids that.

These reasons are Claude's, accepted by Corsac.

## Ruled out

- Refusing the hand-off to accounts without a password or provider: locks email-only champions out of the admin, or forces passwords on everyone.
- Marking the session that asked as confirmed when the link is opened: see the stolen-session case above.
- Offering the link to accounts with a password: they keep the unchanged prompt and have "Forgot password".
