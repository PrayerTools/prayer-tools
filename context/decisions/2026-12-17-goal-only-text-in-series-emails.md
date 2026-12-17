# Series emails show goal-only paragraphs for the campaign's goal

**Date:** 2026-12-17
**Status:** accepted

## Decision

Series text can mark blocks that show only to campaigns with given goals (`::: goal coverage` … `:::`, several goals comma-separated). The Ramadan champion emails use them where the advice depends on the goal: what to aim for, and how to fill the gaps. With no goal set, no goal-only block shows. Staff previewing the champion series pick a goal in the preview. The markup is described in [email-series.md](../email-series.md#text-markup).

## Why

- Corsac: the "It takes 96 people to cover all 24 hours" paragraph only makes sense for a campaign with the 24/7 goal, which is no longer the default goal.
- Corsac: aim for about 200 people for 24/7 coverage, because some time slots are hard to fill (the middle of the night when most of the audience lives in one place), and look for networks in other time zones.

## Ruled out

- One text for every goal: the 24/7 numbers would mislead champions counting people or hours of prayer.
- A separate email per goal: most of each email is the same for every goal.

## Open

- Whole emails sent only for some goals. Corsac hasn't thought these through yet.
