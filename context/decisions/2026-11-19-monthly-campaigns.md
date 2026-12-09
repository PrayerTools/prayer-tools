# Monthly campaigns

**Date:** 2026-11-19
**Status:** accepted

## Decision

- `monthly` cadence.
- A shared-calendar campaign starts on the 1st, with one entry per calendar month.
- Reminders are monthly only (1st, 15th or first weekday; `day_of_month`).
- No slow-down after unopened emails, no 24/7, and a 100-day app inactivity window.

## Why

- The plugin's 30-day blocks drifted about 5 days a year against calendar months.

## Ruled out

- The plugin's 30-day blocks and pre-expanded rows
