# Place wording typed per language

**Date:** 2026-10-21
**Status:** accepted

## Decision

- `{in_place}` / `{of_place}` hold per-language phrases typed by the champion.
- Only typed text is stored, and the fallbacks live in code.
- Now stored per campaign (pt_T013).

## Why

- The preposition depends on the place and the language (en France, au Maroc), so it can't be generated; WordPress used `[in location]` for the same reason.
- Typed phrases let the WordPress `[in location]` translations come in unchanged.

## Ruled out

- Rewriting those sentences per language
