# Deleting your data keeps the prayer history

**Date:** 2026-12-16
**Status:** accepted

## Decision

- "Delete my account" in the app, "Delete my data everywhere" in My prayer and "Delete my data" on one site take the person off their prayers. They don't delete the prayers.
- Deleted: the contact with its name, address and answers, the email log, the site's email series (added 2026-12-22), check-ins, and the subscription's links to the account and the contact.
- Kept, belonging to nobody: prayer sessions, prayer totals and prayer times. Prayer times in running campaigns end that day.
- A signup nobody confirmed is deleted outright, since no campaign counts it.
- The person's phones follow (added 2026-12-22). Deleting the account, in the app or in My prayer, removes every phone of the account. Each one's credential is kept, hashed, for a year (`pt_removed_device`). That phone is then answered `401 Account deleted` and clears itself back to onboarding, instead of registering again and sending everything back. Deleting on one site leaves the phone signed in. The app's pull names the subscriptions it holds, the server answers `deleted_sites` for those it has anonymized, and the phone forgets those sites without sending them again.

## Why

- The prayer happened. Deleting it lowered a campaign's people, coverage and committed minutes for days already past.

## Where it lives now

`detachSubscription` in `packages/shared/src/subscriptions.ts`, called from `apps/public/server/utils/account-removal.ts` and `apps/public/server/api/manage/delete.post.ts`. Phones: `removeDevicesForDeletion` in `packages/shared/src/accounts.ts`, `requireDevice` in `apps/public/server/utils/app-api.ts`, `apps/public/server/routes/v1/me/subscriptions.get.ts`, and `SyncArea` in `apps/mobile/lib/state/sync.dart`. Tests: `apps/worker/test/delete-my-data.test.ts`, `apps/mobile/test/state/sync_test.dart`.
