# A site's address is chosen before it is created

**Date:** 2026-10-20
**Status:** accepted

## Decision

- The new-site page asks only for the name and the address (filled from the name and checked live).
- Purpose, place and timezone are asked afterwards.
- Email identity lives in Settings → Email with code defaults.

## Why

- The org slug and its `/@slug` address must not change once the site exists.

## Ruled out

- A wizard that creates the site at the end
- A public subdomain kept separate from the slug
