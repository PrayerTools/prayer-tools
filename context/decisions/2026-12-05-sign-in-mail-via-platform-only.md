# Sign-in mail always uses the platform's provider

**Date:** 2026-12-05
**Status:** accepted

## Decision

- The confirmations stream (anything that can start a session) is `orgAssignable: false`, so it always uses Prayer.Tools' provider.
- Site owners keep `org.mail.manage` for their own provider later.

## Ruled out

- Withholding `org.mail.manage` (it blocks planned own-domain sending)
