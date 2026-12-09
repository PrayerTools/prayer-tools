# A site's address is chosen before it is created

**Date:** 2026-10-20
**Status:** accepted

## Decision

- The new-site page asks only for the name and the address (filled from the name and checked live), so the org slug and `/@slug` never change during setup.
- Purpose, place and timezone are asked afterwards.
- Email identity lives in Settings → Email with code defaults.

## Ruled out

- A wizard that creates the site at the end
- And a public subdomain kept separate from the slug
