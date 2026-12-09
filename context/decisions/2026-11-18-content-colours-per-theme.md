# Content colours adjusted per theme

**Date:** 2026-11-18
**Status:** accepted

## Decision

- Content keeps any stored text and highlight colour, including imported ones.
- The public site clamps lightness per theme with oklch relative colours, and emails use the raw colour.
- The toolbar offers 8 swatches each plus clear.

## Ruled out

- Mapping imports to a fixed palette
- Colours in light mode only
