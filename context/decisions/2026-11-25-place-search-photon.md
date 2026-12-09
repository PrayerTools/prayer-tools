# Place search with Photon

**Date:** 2026-11-25
**Status:** accepted

## Decision

- The location field searches as you type through Photon (places and regions only, deduplicated, 300 ms debounce).
- The country code is stored in `place_country` for display, not in `place_name`, which feeds public wording.

## Why

- Nominatim's policy forbids autocomplete, and Photon is free with no key.
- Accepted cost: buildings and businesses can't be picked.
