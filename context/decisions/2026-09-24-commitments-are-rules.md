# Commitments are rules, never future rows

**Date:** 2026-09-24
**Status:** accepted

## Decision

- A commitment is one recurring rule (or a list of picked dates). The database stores no future slots.
- Coverage, the 24/7 calendar and reminder times are computed from the rules and picked times. History holds only what happened (prayer sessions, reminders sent).
- One global reminder sweep claims due rows with `FOR UPDATE SKIP LOCKED` over a partial index on `next_reminder_utc`. Nothing loops over every site.

## Why

- WordPress stored every slot as a row and pre-expanded recurring signups 90–180 days ahead, extended by JavaScript: large tables and drift.
- WordPress ran a 15-minute cron per subsite, so inactive sites still cost resources. A sweep keyed on the next due time costs in proportion to due work.

## Ruled out

- Pre-expanded slot rows.
- A cron or loop per site, including Nuxtinator's per-org job loop.

## Where it lives now

[plans/README.md](../plans/README.md), [plans/2026-09-25-campaign-setup.md](../plans/2026-09-25-campaign-setup.md)
