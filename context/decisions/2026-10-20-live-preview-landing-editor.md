# The landing editor previews the real page

**Date:** 2026-10-20
**Status:** accepted

## Decision

- The landing editor frames the real public page.
- Clicks select in both directions.
- Unsaved content goes by postMessage to `/api/editor/view`, so the normal builder renders it.
- A signed editor token lets a draft be framed only by the admin origin (private, noindex).
- Text equal to the standard or template wording is never saved.

## Why

- Champions couldn't tell what a field ("top of the page", "why this campaign") changes without seeing the page next to it (Corsac).

## Ruled out

- Nuxt Studio (git-file content, no tenancy)
