# Signup asks when to be reminded; one commitment per prayer time

**Date:** 2026-09-25
**Status:** accepted

## Decision

- Signup asks when the person wants to be reminded (the Doxa model), not when they will pray. Days and time are required; weekly means picking a day.
- Duration is required for the prayer-time and 24/7 goals (default 15 minutes). For people mobilized it is asked only if the champion turns on "track time committed".
- One `commitment` row per prayer time, which counts correctly for all three goals: distinct people, summed duration, coverage slots.
- Who counts: on the web after email verification; in the app after joining a campaign and creating a reminder; fixed campaigns count everyone who committed to the run; ongoing campaigns count currently active people. Every campaign shows its people count.

## Why

- Not asking how long keeps signup simple.
- A separate reminder table would count differently per goal.

## Ruled out

- A reminder table separate from commitments.

## Open

- Whether an app commitment needs more than a reminder to count.

## Where it lives now

[plans/2026-09-25-campaign-setup.md](../plans/2026-09-25-campaign-setup.md), [plans/README.md](../plans/README.md)
