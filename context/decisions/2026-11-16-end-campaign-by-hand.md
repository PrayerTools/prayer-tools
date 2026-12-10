# Ending a campaign by hand

**Date:** 2026-11-16
**Status:** accepted

## Decision

- Owners and editors can end a running campaign.
- It runs the same routine as reaching the end date (reminders stop, the thank-you is queued once) and records only `ended_at`.
- Not offered through MCP (it sends email).
- No reopen.

## Why

- Ongoing campaigns never closed, so they never thanked anyone and blocked a new main campaign.
