# App users get check-ins, and change their address with codes

**Date:** 2026-12-17
**Status:** accepted; the email parts are superseded by [One subscription for the web and the app](2026-12-21-one-subscription-for-web-and-app.md)

## Decision

- "Are you still praying?" reaches app users too: a push to every phone with notifications on, and the email as well once signed in. They follow the web's cycle: 30 quiet days, a reminder 7 days later, inactive 7 days after that. With a monthly campaign the first wait is 100 days.
- An app user check-ins can't reach, or don't cover (the site has them off, or the campaign is a short fixed one), still goes inactive after 30 quiet days (100 monthly).
- A signed-in app user gets the end-of-campaign email as well as the push. Someone who also signed up on the web gets one email, for that sign-up.
- Anyone signed in to the app can change their name, and their address unless they are an operator, whose address changes only in the admin app (the app's Change email button opens its account page for them): the same as My prayer. This holds with Google or Apple linked, which still opens the account afterwards. The new address is proved with a code, and the old one is told, with a link that undoes it. That link also signs out the account's phones.
- A phone that signed in more than 30 minutes ago proves the current address again before it can change it.
- A report of a site keeps who sent it: the account, and its address or the one typed. Deleting an account removes both and keeps the report.

## Why

- Someone who goes quiet in the app was dropped without being asked.
- A phone stays signed in for months, so a phone left unlocked must not be enough to take the account. My prayer has the same rule.
- Operators could not reply to a report, nor tell five reports from one person from five people's.

## Ruled out

- Locking the name and address of accounts with Google or Apple linked. The app first did this; changed the same day, because someone who signed in by email found their account locked over a login they linked earlier, and My prayer let them change both.
- A cadence for each campaign, for now: the functionality comes first.
- A silent push that stops reminders when the server changes a subscription. The phone finds out when it is next opened.
- Refusing a report without an address on the server. The app requires one, but an older app's report of harmful content is worth having without it.

## Where it lives now

`apps/worker/src/daily/checkins.ts`, `apps/worker/src/jobs/checkin.ts` and `packages/shared/src/campaign-end.ts`; `apps/public/server/routes/v1/me/account*`; `apps/public/server/routes/v1/sites/[slug]/report.post.ts`. Tests: `apps/worker/test/app-check-ins.test.ts`.
