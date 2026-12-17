# Mobile app to-dos

This file lists what [USE_CASES.md](../USE_CASES.md) expects of the app that this repo's side of it (the app API under `/v1` on the `api.` host, and the worker's push notifications) can't do yet. The plan for the app is in [plans/2026-09-24-mobile-app.md](../plans/2026-09-24-mobile-app.md).

## 1. Thank-you push has no call to action

- **Use case:** "Everyone who took part gets a thank-you (email, and push in the app), with the champion's message and a call to action" (Close a campaign).
- **Code:** the thank-you email carries the champion's message and the next step. The push carries only the end message or a default text, and its data is the site, the campaign and the kind. The app API has no field for the next step, so the app has nowhere to fetch it after the push is opened.
- **Effect:** an app intercessor who prayed through a side campaign is thanked but never invited to the main campaign. Signed-in app intercessors also get the email, which has it; for anonymous ones the push is the only thank-you.
- **Where:** `pushText` and the `ctx.push` call in `apps/worker/src/jobs/thank-you.ts`; `packages/shared/src/next-step.ts`; `apps/public/server/utils/app-api.ts`.
