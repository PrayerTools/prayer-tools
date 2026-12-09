# News consent synced with the GO CRM

**Date:** 2026-12-07
**Status:** accepted

## Decision

- The signup box records `platform_news` and `go_news` separately, each with a My prayer switch.
- Withdrawals queue a CRM unsubscribe.
- CRM/Brevo changes return by a signed webhook, and older reports never override newer local choices.
- Champions go to the CRM's champion lists unless opted out.
- After the cutover, `scripts/go-crm-consents.ts` let the CRM's list state win where it had one, kept WordPress opt-ins otherwise, and recorded new opt-ins as WordPress import sign-ups and withdrawals as from the CRM.

## Why

- The WordPress sites asked for both newsletters and sent both to the GO CRM; prayer.tools continues that (Corsac).
- The CRM holds the current consent state, and people will choose each newsletter here, so changes flow both ways (Corsac).

## Ruled out

- No outbound withdrawals
- Brevo CSV
- Polling
- Matching the CRM exactly
