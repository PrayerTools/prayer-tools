# The Ramadan page lists template campaigns on approved sites

**Date:** 2026-12-22
**Status:** accepted

## Decision

- `/ramadan` opens a page for the coming Ramadan (2027 first). It lists a campaign only when it is published, was made from the Ramadan template, and its site is listed in the directory.
- The start date only decides which year's Ramadan a campaign belongs to: less than 30 days before or after that Ramadan starts.

## Why

- Corsac on choosing by date alone: "Any published site that starts between those dates could pick up a bunch of different sites that aren't campaign for Ramadan."
- Anyone can create a site, so a page that promotes sites needs the same [operator approval](2026-09-25-directory-approval.md) as the directory (Claude's reasoning, accepted by Corsac).

## Ruled out

- Every published campaign that starts around Ramadan: it lists campaigns that have nothing to do with it.
- Every campaign made from the template, approved or not.

A Ramadan campaign built without the template is not listed, even on the right dates.
