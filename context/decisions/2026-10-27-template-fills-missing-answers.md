# Templates fill only missing answers

**Date:** 2026-10-27
**Status:** accepted

## Decision

- `applyTemplate` keeps every answer the champion sends and fills only the missing ones from the template.
- The server no longer enforces template locks; the UI still locks fields during onboarding.

## Why

- The old behaviour dropped sent end dates and failed fixed-length campaigns.

## Ruled out

- Server-enforced locks
