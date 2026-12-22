# Past Ramadan pages are saved copies

**Date:** 2026-12-22
**Status:** accepted

## Decision

- `/ramadan-2022` to `/ramadan-2026` on the platform host show results saved in the code, one JSON file per year, as the old WordPress pages showed them on 2026-12-22.
- Campaigns whose sites are gone stay in the list, without a link.
- The totals are kept as published, with two exceptions. The old 2024 page added up 2024, 2025 and 2026, so 2024 shows its own totals. The old 2023 page gave no number of time slots, so it shows an estimate ("About 198,600") worked out from the published 5 years 244 days; Corsac accepted estimates there. In 2025 and 2026 one Afghanistan campaign makes up nearly all of the time prayed; Corsac confirmed those numbers are right.

## Why

- Corsac wanted the historical pages kept on prayer.tools.
- The old pages asked the WordPress campaigns system for their lists and totals on every load, so they can't outlive it (found in the old theme's code).
- A finished year doesn't change, so it needs no database or operator screen (Claude's reasoning).

## Ruled out

- Computing past years from the imported campaigns: many of the 2022 and 2023 sites no longer exist, so the totals would not match what was published.

The coming Ramadan has a live page instead: [what it lists](2026-12-22-ramadan-page-lists-template-campaigns.md).
