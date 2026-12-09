# Account language and browser language

**Date:** 2026-12-04
**Status:** accepted

## Decision

- `users.language` is set once at account creation (signup page, app, provider sign-in or WordPress meta; never guessed or overwritten) and editable on My prayer.
- Staff-org mail uses it.
- Unprefixed multi-language site pages redirect before paint to the first browser language the site offers, unless the person chose one with the switcher.

## Why

- Pages are cached at the edge as one copy per URL, so the server can't choose a language per visitor.

## Ruled out

- Server Accept-Language negotiation
- A language field on signup
