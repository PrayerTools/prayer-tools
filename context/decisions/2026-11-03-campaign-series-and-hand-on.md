# Campaign series and handing on to the next campaign

**Date:** 2026-11-03
**Status:** accepted

## Decision

- Relaunches record `relaunch_of`, and `campaignSeries` counts one series.
- An ended campaign without its own button invites people to its hand-on campaign; this is computed each time, with `cta.mode: 'none'` as the stored opt-out.
- Side campaigns pick up to 6 stories from any campaign (`landing.story_ids`).
- Old campaigns weren't backfilled.
