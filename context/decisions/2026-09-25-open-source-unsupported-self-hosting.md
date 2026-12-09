# Open source, self-hosting unsupported

**Date:** 2026-09-25
**Status:** accepted

## Decision

- V3 is open source.
- Self-hosting is possible but unsupported.
- The WordPress plugin gets security fixes only, for a while.

## Why

- V3 depends on Cloudflare for SaaS, an email provider, Postgres and a worker, so the 2.0 self-hosting promise can't carry over.

## Ruled out

- Private code
- Freezing the plugin at once
- Running it in parallel
