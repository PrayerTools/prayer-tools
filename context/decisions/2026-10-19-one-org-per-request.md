# One org per request; multi-site sends visit each site

**Date:** 2026-10-19
**Status:** accepted

## Decision

- No cross-org reads. Every request and transaction works inside one site; cross-site features visit each site in turn.
- Multi-site sends work out recipients inside each site's org on the row-level-security role, then dedupe: each person gets one email, from the most recently joined chosen site where they consented.
- Unsubscribing from a multi-site send withdraws consent on every chosen site, read from a copy on each site's email (`marketing_email.parent_org_ids`).
- `marketing_parent_recipient` (the dedupe ledger) stays without row-level security; only the worker touches it, and the isolation test pins it.
- Guardrails: the send confirmation names the site and the count; the worker refuses and fails any site send whose deliveries outnumber the site's email channels or reach another site's channel.

## Why

- Nuxtinator's row-level-security invariant allows only "org_id = active org" policies.
- A champion must never accidentally email everyone on the server.

## Ruled out

- A cross-org read scope (`read_orgs`).
- Reading the multi-site parent row as its owner, or via the bypass role, for unsubscribe.
- Using the suppression list or the dedupe ledger for unsubscribe: suppression is for bounces, and the ledger only knows the assigned site.

## Where it lives now

[plans/2026-10-19-architecture.md](../plans/2026-10-19-architecture.md), [dev-context.md](../dev-context.md)
