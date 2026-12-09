# Google and Apple sign-in run on the platform host

**Date:** 2026-11-02
**Status:** accepted

## Decision

- Google and Apple sign-in run only on prayer.tools (`/my/google`, `/my/apple`); sites get the sign-in back through the existing hand-off.
- Accounts match on the provider identity, then on verified email (which verifies the account and resets admin access if it was unverified), else a new verified account is created.
- Apple's cross-site `form_post` is re-posted from prayer.tools by a small auto-submitting form.
- The public server reads the same env names as Nuxtinator's social-auth layer.
- The public header has an account menu; on `/manage`, a sign-in takes priority over the manage cookie.

## Why

- Both providers need every origin or return URL registered, with no wildcards, and every site has its own host.
- A redirect to a GET would put Apple's name and email in the URL.

## Ruled out

- In-page Google Identity Services and Apple JS buttons.
- Nuxtinator social-auth's refusal to link on a matching email: prayer.tools treats proving an address as resetting whatever a stranger set up.

## Open

- Apple refresh tokens aren't stored, so deleting an account doesn't revoke it at Apple (required for iOS apps).

## Where it lives now

[plans/2026-09-24-public-server.md](../plans/2026-09-24-public-server.md)
