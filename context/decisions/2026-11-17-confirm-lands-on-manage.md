# Confirmation links land on the manage page

**Date:** 2026-11-17
**Status:** accepted

## Decision

- Signup and add-times confirmation links start an account session (opening a mailed link proves the address) and land on `/<campaign>/manage?confirmed=1` with a banner, Pray link, calendar and share prompt.
- Signing out clears that site's manage cookie.

## Ruled out

- An "email verified" dead-end page
- The pray page (only fits running campaigns)
