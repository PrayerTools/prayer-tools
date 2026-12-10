# Preview links use a short, stable key

**Date:** 2026-11-25
**Status:** accepted

## Decision

- Preview links are `?preview=<22-character key>` on any page. The key is an HMAC of `preview:<org>:<nonce>` cut to 16 bytes; the site stores only the nonce.
- The key stays in the URL and sets a cookie. Every landing-editor page link carries it.

## Why

- The previous raw token was stored hashed, so the admin couldn't show an existing link and rotated it on every view, breaking links people had shared.
- Nothing needs to be carried in the link: the host names the site and the server has the nonce.

## Ruled out

- A stored, hashed raw token.
- A 144-character signed JSON token.

## Open

- There's no way to reset a site's preview link.

## Where it lives now

[plans/2026-09-24-admin-app.md](../plans/2026-09-24-admin-app.md)
