# Account language and browser language

**Date:** 2026-12-04
**Status:** accepted

## Decision

- `users.language` is set once at account creation (signup page, app, provider sign-in or WordPress meta; never guessed or overwritten) and editable on My prayer.
- Staff-org mail uses it.
- Unprefixed multi-language site pages redirect before paint to the first browser language the site offers, unless the person chose one with the switcher.

## Ruled out

- Server Accept-Language negotiation (one cached copy per URL)
- A language field on signup
