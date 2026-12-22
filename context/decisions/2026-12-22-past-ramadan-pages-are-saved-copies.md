# Past Ramadan pages are saved copies

**Date:** 2026-12-22
**Status:** accepted

## Decision

- `/ramadan-2022` to `/ramadan-2026` on the platform host show results saved in the code, one JSON file per year, as the old WordPress pages showed them on 2026-12-22.
- `/ramadan` redirects to the newest year.
- Campaigns whose sites are gone stay in the list, without a link.
- The totals are kept as published. In 2025 and 2026 one Afghanistan campaign makes up nearly all of the time prayed; Corsac confirmed those numbers are right.

## Why

- Corsac wanted the historical pages kept on prayer.tools.
- The old pages asked the WordPress campaigns system for their lists and totals on every load, so they can't outlive it (found in the old theme's code).
- A finished year doesn't change, so it needs no database or operator screen (Claude's reasoning).

## Ruled out

- Computing past years from the imported campaigns: many of the 2022 and 2023 sites no longer exist, so the totals would not match what was published.

## Open

- Whether `/ramadan` becomes a live page for Ramadan 2027, and whether it lists only sites approved for the directory.
