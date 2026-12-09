# A campaign is four setup answers, not a type

**Date:** 2026-09-25
**Status:** accepted; the goal order and preselection were later changed (see the goal step in [apps/admin/apps/prayertools/DESIGN.md](../../apps/admin/apps/prayertools/DESIGN.md)), and the crisis example no longer holds: there is one crisis template that hands on to the next campaign

## Decision

- There are no campaign types. A campaign is four answers: start, end, goal and cadence. Templates pre-fill them.
- Fixed or ongoing follows from length: an end date 50 days or less after the start is fixed; longer, or no end date, is ongoing.
- Personal start ("when each person joins") is a start option; those campaigns finish rather than loop, and people who finish are `completed`.
- Three goals, offered in this order: people mobilized (preselected), prayer time, 24/7 coverage.
- Every campaign has an end-of-campaign call to action set by the champion. A 4-day then 12-day crisis response is two campaigns linked by it.

## Why

- Types multiplied special cases; the answers cover every real campaign, and display follows from length and end date.
- People mobilized first keeps the simple path the default.

## Ruled out

- Campaign types.
- Phases (changing cadence partway through a campaign): moved to ideas.

## Where it lives now

[plans/2026-09-25-campaign-setup.md](../plans/2026-09-25-campaign-setup.md), [plans/ideas.md](../plans/ideas.md)
