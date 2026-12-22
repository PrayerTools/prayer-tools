# Prayer times when two subscriptions merge

**Date:** 2026-12-22
**Status:** accepted

## Decision

When an account's web and app subscriptions on a site merge (`mergeSubscriptionInto`, see [one subscription for the web and the app](2026-12-21-one-subscription-for-web-and-app.md)):

- A prayer time both hold in a campaign (same rule, time and timezone) becomes one. It takes the further progress, the earlier start, the later end, and the sent reminders. Nobody is told, because nothing changes for them.
- In other campaigns, every different prayer time is kept, with no limit.
- In a personal-start campaign, where a person has one prayer time that carries their progress, the time further along is kept. On a tie, the one prayed at most recently is kept, and if neither has been prayed at, the phone's. The other ends the way leaving does (`endCommitments`), so past days keep its slot and nothing is counted twice.
- Email reminders then follow the kept subscription's settings for every prayer time, so a prayer time from the phone gets reminder emails when the web subscription has them on.
- The app is told in the sign-in answer (`combined_times`: site, campaign, time kept) and shows it once in a dialog, with "Change time". The server stores nothing, so a dialog the person missed isn't shown again.
- On the web a merge doesn't leave two times: a web sign-up finds the subscription the app already uses and replaces the time. When the subscription has synced to the app (`app_synced_at`), the page after signing up says which time they have now, with a link to change it.

## Why

- Asking which time to keep before anything happens leaves the person in a broken state (two times, two progress tracks) until they answer, and many won't. Keeping one automatically and saying which is right in almost every case, and the change is one tap away.
- Ending the other time instead of deleting it keeps the campaign's past coverage as it was before the merge.

## Ruled out

- A question in the app that has to be answered before the merge, or while both times wait: it needs a pending state on the server and a rule for reminders while waiting.
- Deleting the time that isn't kept: the campaign's past coverage would lose its slots.
- Storing the notice until it is dismissed, so My prayer could show it too.

## Open

- Editing a prayer time anywhere still rewrites the past: the old time's past slots move to the new time.

## Where it lives now

`packages/shared/src/subscription-merge.ts`, `packages/shared/src/app-sign-in.ts`, `createWebSignup` in `packages/shared/src/subscriptions.ts`; `apps/public/server/routes/v1/devices/me/identity.post.ts`, `apps/public/server/routes/v1/devices/me/email/confirm.post.ts`, `apps/public/app/components/TimeKeptAlert.vue`; `apps/mobile/lib/components/account/combined_times_modal.dart`. Tests: `apps/worker/test/subscription-merge.test.ts`, `apps/worker/test/one-subscription.test.ts`, `apps/mobile/test/state/identity_test.dart`.
