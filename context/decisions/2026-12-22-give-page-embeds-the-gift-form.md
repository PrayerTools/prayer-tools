# The give page is ours; the gift form on it is Axia's

**Date:** 2026-12-22
**Status:** accepted

## Decision

- The donation page is `/give` on the platform host, served by the public app. "Give" links still point to `PT_DONATE_URL`, so a server must set it to `https://prayer.tools/give` for them to show.
- The page asks for one-time, recurring or check, and an amount. Card gifts then open Axia's embedded gift form inside the page, with Prayer.Tools' project and gift code.
- Our server never receives the amount or the donor's details.

This adds to [Giving links out to the donation page](2026-09-25-giving-links-out.md); its rule against payments in prayer.tools stands.

## Why

- Moving the bare prayer.tools address off WordPress left `/give` a 404 (Corsac asked for the old page back).
- The old page embedded the same Axia form, so gifts reach the same place as before (Claude's reasoning).

## Ruled out

- Linking to the give page on the old WordPress site: giving would depend on a server v3 no longer needs.
- Taking payments ourselves: amounts and donors stay out of our database.
