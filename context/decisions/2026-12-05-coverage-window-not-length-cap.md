# Coverage is computed a year at a time, length unlimited

**Date:** 2026-12-05
**Status:** accepted

## Decision

- Campaign length is unlimited.
- Coverage is computed at most 366 days at a time (all of it when it's a year or less, otherwise a year from today, or the last year once in its final year), with a hard 367-day grid cap.

## Why

- An end date like 9999 allocated about 840M cells.

## Ruled out

- Capping campaign length
