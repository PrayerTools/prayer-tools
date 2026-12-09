# Hero images: suggested in code, tinted, no default

**Date:** 2026-10-23
**Status:** accepted

## Decision

- The hero is a full-width image behind the title with an 80% brand tint.
- Suggested images per template live in code (`hero-images.ts`, alt text in code), and only the chosen URL is stored.
- There's no default image: no image means plain brand colour.

## Ruled out

- A random pick at creation
- Copying images into each site
