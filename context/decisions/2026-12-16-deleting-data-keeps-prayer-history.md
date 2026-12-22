# Deleting your data keeps the prayer history

**Date:** 2026-12-16
**Status:** accepted

## Decision

- "Delete my account" in the app, "Delete my data everywhere" in My prayer and "Delete my data" on one site take the person off their prayers. They don't delete the prayers.
- Deleted: the contact with its name, address and answers, the email log, check-ins, and the subscription's links to the account and the contact.
- Kept, belonging to nobody: prayer sessions, prayer totals and prayer times. Prayer times in running campaigns end that day.
- A signup nobody confirmed is deleted outright, since no campaign counts it.

## Why

- The prayer happened. Deleting it lowered a campaign's people, coverage and committed minutes for days already past.

## Where it lives now

`detachSubscription` in `packages/shared/src/subscriptions.ts`, called from `apps/public/server/utils/account-removal.ts` and `apps/public/server/api/manage/delete.post.ts`. Tests: `apps/worker/test/delete-my-data.test.ts`.
