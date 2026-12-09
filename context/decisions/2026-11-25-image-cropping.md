# Image cropping

**Date:** 2026-11-25
**Status:** accepted

## Decision

- One stored upload (rotated, max 1600px WebP), cropped per use.
- The logo is a freeform PNG crop.
- The share image is a 1200×630 JPEG.
- The hero keeps a focal point dragged in a wide-and-phone frame.
- Source URL and crop rectangle are kept for re-cropping.
- The crop route needs edit permission, reads own storage only, and allows 60 crops an hour.

## Ruled out

- A square site icon
- Focal-point sliders
