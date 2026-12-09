# Calendar as a download, not a feed

**Date:** 2026-11-17
**Status:** accepted

## Decision

- The calendar is a one-off .ics download covering 365 days, with no event cap. Old `/ics/` URLs still answer.

## Why

- A feed makes no sense for fixed campaigns, the old 60-day window was empty for early signups, feed URLs leak a non-revocable token, and Google's fetcher gets bot-blocked.
- Load was not the reason.

## Ruled out

- A webcal subscription
