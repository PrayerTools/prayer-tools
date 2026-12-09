# All mail goes through the mail kernel

**Date:** 2026-11-17
**Status:** accepted

## Decision

- All mail goes through the Nuxtinator mail kernel with four streams (confirmations, site, marketing, platform).
- The public server only queues.
- Suppressions are the kernel's: hard bounces global, complaints per site (replaces the planned global complaint rule).
- Each shared domain has its own sending key.

## Why

- Three send paths and three suppression lists caused 401s and bolt-ons.

## Ruled out

- Per-stream keys on the old transport
- One account-level Mailgun key
