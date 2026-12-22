# One subscription for the web and the app

**Date:** 2026-12-21
**Status:** accepted

## Decision

- An account has one subscription per site, shared by the web and the app (`pt_subscription_user_uniq`). Someone who signed up on the web sees those campaigns in the app once they sign in there, and campaigns joined in the app show in My prayer.
- `delivery` ('email' | 'app') is replaced by two independent columns:
  - `email`: whether the subscription's emails go out (reminders, welcome, check-ins, series, thank-you), once `verified_at` is set. A web sign-up turns it on. A subscription made in the app starts with it off, and signing in doesn't turn it on: the person turns it on in the app.
  - `app_synced_at`: when the app first pulled the subscription. It records a fact and is never cleared, not even on sign-out.
- Push is the phone's own setting: `pt_user_device.notifications`, the app's single notifications switch. With it off, the server's pushes skip that phone.
- Turning email on in the app confirms the subscription with the account's address (already proved), and the first time it does, the welcome email goes out.
- When a second subscription would become the account's on a site, it merges into the one already there (`mergeSubscriptionInto`). The web one is kept, because links in emails already sent name it. Active wins over inactive or unsubscribed. If the kept one was unsubscribed and the phone was still praying, it stays active with email off.
- Pausing a prayer time in the app pauses it on the server, so email reminders stop too, as on the web.
- Check-ins go by email when email is on, and by push when the app synced the subscription and a phone takes notifications; both when both. Praying anywhere counts as activity. A subscription with email off goes quietly inactive only when check-ins can't reach it or don't cover it. One with email on never goes quietly inactive, even once the app has synced it: only check-ins, which ask first, end it (changed 2026-12-22; it first included every subscription the app synced, which stopped the emails of web subscribers who had opened the app once).
- Signing out of the app deletes the device row, as before, and writes `app.signed_out` to core's `activity_logs` for the account.

## Why

- People who move from the web to the app (or back) lost their campaigns, and one person could hold two subscriptions on a site with separate totals.
- A single `delivery` value couldn't say "emails and the app", which is the common case after someone moves.
- Per-prayer-time reminder switches on the phone duplicated pausing and didn't tell the server, so emails kept coming for a time the person had switched off.

## Ruled out

- A per-subscription "synced" boolean: nothing would ever set it back to false (an uninstall can't be detected), and it means nothing with two phones.
- Keeping the app's row when merging: links in sent emails would break.
- Skipping email reminders while the app has push on: the person chose email for the subscription, and the phone reminds by itself.
- Changing how unsubscribe links and "Stop reminders" work here. They still set `status = 'unsubscribed'`, which also stops the phone. That is being discussed separately (PR #87).

## Partly supersedes

[2026-12-17 App users get check-ins](2026-12-17-app-check-ins-and-account-changes.md): a signed-in app user is now emailed (check-ins, thank-you) only when the subscription's email is on.

## Open

- What champions see in the admin and in stats now that a subscription can be both. For now the intercessor panel says "emails on/off · uses the app", and the app counts use `app_synced_at`.
- Turning email off stops the person's email series, and turning it back on doesn't restart it.

## Where it lives now

`apps/admin/apps/prayertools/migrations/pt_T047_one_subscription.ts`; `packages/shared/src/subscription-merge.ts`, `packages/shared/src/reach.ts`; `apps/public/server/routes/v1/sites/[slug]/subscription.put.ts`, `apps/public/server/routes/v1/me/subscriptions.get.ts`, `apps/public/server/routes/v1/devices/me.*`. Tests: `apps/worker/test/one-subscription.test.ts`, `apps/worker/test/app-check-ins.test.ts`.
