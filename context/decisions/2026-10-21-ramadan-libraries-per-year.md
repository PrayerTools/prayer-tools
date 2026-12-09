# One platform library per Ramadan year

**Date:** 2026-10-21
**Status:** accepted

## Decision

- Each Ramadan year is its own platform library, credited "Prayer.Tools".
- Partial translations are left out.
- Images are named by content hash, so re-imports reuse them.

## Why

- Unedited followers show the latest version, so one library with a version per year would swap every site's text.

## Ruled out

- One multi-year library
- Import matched by title
