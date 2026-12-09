# Migrate from WordPress in one cutover

**Date:** 2026-09-25
**Status:** accepted

## Decision

- Rehearse the import on staging from MySQL exports, then switch everything at once: maintenance mode, import, DNS switch.
- WordPress stays up with its email off, for rollback.
- Campaign creation continues in WordPress until the cutover.
- Campaigns on other servers with their own domains are imported one at a time.

## Why

- The DNS setup can't serve WordPress campaigns and v3 sites on prayer.tools at the same time, so a pilot running beside WordPress doesn't work.
- Moving everyone at once avoids a long period of two systems.

## Ruled out

- A pilot followed by a gradual move (the first plan).

## Where it lives now

[plans/2026-09-24-migration.md](../plans/2026-09-24-migration.md)
