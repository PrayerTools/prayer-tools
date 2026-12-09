# "Prayer content", not "prayer fuel"

**Date:** 2026-09-25
**Status:** accepted

## Decision

- The UI, plans and URLs (`/pray/<n>`) say "prayer content".
- Old `/fuel/` URLs redirect.
- The `prayer_fuel_viewed` event keeps its name.

## Why

- It translates better, and the dashboards stay continuous.

## Ruled out

- Keeping "prayer fuel"
