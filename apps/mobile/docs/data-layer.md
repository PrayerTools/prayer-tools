# Data layer: decisions and assumptions

The app is getting a business logic layer that connects it to the public
server's `/v1` API, for signups, prayer content and the user's state. This file
records the decisions and assumptions from discovery so they can be checked
again before and during the build. Each assumption names the code it rests on.
Re-check it when that code changes, especially when Google and Apple sign-in
arrive.

Started 2026-12-07. Paths are relative to the repo root.

## Decisions

| # | Decision | Why |
| --- | --- | --- |
| D1 | One class per area (subscriptions, reminders, prayer, outbox, identity) holds that area's logic and state as a `ValueNotifier`, and takes its repository through its constructor. Screens may be refactored to fit. | Each piece of logic lives in one place and can be tested without the UI. This follows `apps/mobile/AGENTS.md`: composition, and interfaces at the borders. |
| D2 | Explicit states are small state machines, one for each entity's sync status and one for each flow (signup, device registration, outbox), written as Dart `sealed` classes with an exhaustive `switch`. There is no single app-wide state machine. | The areas change independently. One global machine would multiply its states and couple the areas together. |
| D3 | Offline first. A choice made on the device applies at once and goes into an outbox, which sends it to the server and retries. A change made on the server comes back to the device when the app pulls. | People pray offline. `POST /v1/sites/<slug>/amen` already deduplicates on an id the client generates. |
| D4 | The device registers (`POST /v1/devices`) when the person finishes or skips onboarding, or earlier if an action needs a credential first. Analytics events before that are queued and sent once the device is registered. | `/v1/collect` needs a credential. Registering at the end of onboarding counts everyone who gets past the first screens, without creating an account for an install that is opened and closed straight away. |
| D5 | Adding a campaign calls `PUT /v1/sites/<slug>/subscription`, and each prayer time becomes a commitment (`POST …/commitments`). Following always asks for at least one prayer time (D29), so the server always holds every followed campaign. | Same as a web sign-up, which refuses one without a time (`apps/public/server/api/signup.post.ts`). Revised 2026-12-08: following without a time used to stay on the device only. |
| D6 | The app stores prayer times as commitments in the server's shape (`kind`, `frequency`, `days_of_week`, `day_of_month`, `dates`, `time`, `timezone`, `duration_min`). Local notifications are computed from them. `Reminder` goes away. | One model, read once. The fuller Prayer.Tools sign-up (board card "Use the Prayer.Tools sign-up in the app") needs this shape anyway. Cost: the reminders screen and `lib/services/reminders_notifications.dart` are reworked around monthly rules and specific dates. |
| D7 | Campaign landing and about pages come from `GET /v1/sites/<slug>/pages/<campaign>` and `…/about`, which return the same view model as the site's `/api/view`, in the language asked for (the campaign's prayer language, D13). | Revised 2026-12-15: pages follow the chosen language, and the API host serves every site, custom domains included, with no redirect (A10). |
| D8 | For each followed campaign, the app fetches today and the next 7 days of prayer content to disk in the background. Past days are kept, not deleted. When online, stored days are fetched again on launch so a champion's edits come through. | People pray offline, and today's prayer has to open without a connection. |
| D9 | Prayer history is kept on the device and restored from the server: amens and pings go through the outbox, and `GET /v1/me/history` (on launch, resume and sign-in) brings back the person's finished sessions. They merge by session id; the server's copy wins, and sessions only on the phone stay. | Built 2026-12-14. A one-time upload of old phone-only sessions was ruled out: the server refuses an Amen more than 90 days old. |
| D10 | News signup is hidden until `/v1` has an endpoint for it. | A device account has no email. Collecting one means verification, a site contact with consent, and linking the address to the account. Board card "Add a /v1 news signup for app users (email linking)", to be designed with Google/Apple sign-in. |
| D11 | Starred and downloaded prayers are removed: `lib/services/saved_prayers_service.dart`, `lib/screens/saved_prayers_screen.dart`, the `/saved-prayers` route, and their strings and icons. `fetchPrayerContent` stops reading saved copies first, and the disk store from D8 takes their place. | The new app has no star or download feature. |
| D12 | Push notifications are left out of this layer. Reminders stay local notifications. | Board card "Register the app for push notifications (OneSignal)". Until then, app users get no end-of-campaign thank-you and no announcements. |
| D13 | The app has a global language selector and a language selector for each campaign. Each campaign either follows the app language (the default, shown as "Same as app") or keeps a language the person picked. Changing the app language moves only the campaigns that follow it. Each site subscription's `language` is sent to the server, falling back to the site's default when the site doesn't offer that language. | The person chooses the language they pray in for each campaign, and the server's pushes and content follow it. |
| D14 | The device credential is kept with the app's other local data, not in the Keychain or Keystore. A reinstall starts a new anonymous account. A person gets their account and history back by signing in with Google or Apple after reinstalling (Settings → Account). | Restoring is sign-in's job. Until sign-in exists, a reinstall loses server-side history (see A7). |
| D15 | This is the production app, not a prototype. Local state is stored in SQLite through `drift`: subscriptions, commitments, the outbox, prayer history and the stored prayer content. SharedPreferences keeps only small settings. | Typed queries, schema migrations, transactions (an outbox entry and the local change it records are written together), and change streams to feed the area classes. Pruning and history queries stay cheap as data grows. |
| D16 | Start clean on `drift`. Delete the SharedPreferences storage code and its migrations from earlier layouts (the DOXA-era single campaign and others). | The app has no real users yet, so there is nothing to carry over. |
| D17 | One `--dart-define=PT_BASE_HOST`, defaulted for each `APP_ENV`: `prayer.tools` in production, the local server `localhost:3031` in debug builds, the staging server `v3.prayer.tools` otherwise. The API host (`api.<base>`) and the site host (`<slug>.<base>`) are derived from it. Builds with the Debug screen can override it at runtime, and switching servers clears the local store and the credential. | The server derives both hosts from one base (`PT_SITE_BASE_HOST`). Clearing on switch stops one server's ids from being sent to another. |
| D18 | Tests: each area class runs against in-memory fakes of its repository interfaces and an in-memory `drift` database. The HTTP repositories are tested against the recorded `/v1` responses in `assets/sample/api/`. The outbox has a test for every row of "Server responses the outbox must handle". Integration tests against a local seeded server come later. | Runs in `flutter test` with no server, using real responses. |
| D19 | A change the server made shows as a state on the campaign card ("Ended", "Finished", "No longer available"). Nothing is removed automatically, and local reminders for that campaign stop. An ended campaign is celebrated once, full screen, when Home first sees it (thanks, what the person prayed, "See the campaign", Clear from Home), and its card offers "See how it went" to open that again. Clearing it leaves the campaign on the server (`POST /v1/sites/<slug>/leave`), which keeps its prayer times on record, and forgets them on the phone. "Finished" and "No longer available" keep the Remove action. | Removing campaigns automatically surprises people, and reminders must not keep firing for a campaign that has ended. Revised 2026-12-10 (board card "Celebrate a finished campaign, clear it from Home, and keep a campaign history"): finishing a campaign is worth marking, and the history must survive. Revised 2026-12-11: its main button opens the campaign's page instead of Share. Revised 2026-12-15: the main button is the champion's call to action or the campaign it hands on to, when the ended page has one (`page.next`); the campaign's page otherwise. |
| D20 | Pings are sent only when online and dropped when offline. Amens are queued in the outbox. | A late ping would make "praying now" wrong. The amen alone records the prayer (`amen.post.ts`). |
| D21 | When the server rejects an outbox request for good (a 4xx not handled in the table below), the outbox drops it, logs it, undoes the local change where that's possible, and shows a brief notice. | A request that can never succeed must not block the queue or leave the device and server out of step. |
| D22 | A retried `POST …/commitments` doesn't create a duplicate (A11). | The server returns the prayer time the person already has when the same rule is sent again, and takes saves for one subscription in turn, so a retry while the first attempt is still running gets the same one. No client id is needed. |
| D23 | One ordered outbox queue for each site, with the sites running independently. A device-level queue (registration, device patch) runs first. | A site that keeps failing doesn't stall the others, and order within a site (subscription, then commitments; a create before its edit) is kept. |
| D24 | A personal-start campaign has one prayer time; a date-based campaign can have several, up to 10 in one sign-up as on the web. The sign-up and Prayer times screens follow the campaign's type. | It matches the server, which keeps one commitment per person per personal-start campaign because it carries their progress (A11). |
| D25 | The global language selector, labelled "Language", is the one language setting: it chooses the prayers' language and the app's own text. The app's text is translated into the website's 26 interface languages (`lib/l10n/`, generated into `AppStrings`); any other language shows the app's text in English. A campaign the person set to its own language keeps it. Material's and Cupertino's own text falls back to English where Flutter has no translation (Wolof). Campaign lists and details are fetched in the chosen language. | Parity with the web, where the language picker changes both. Decided in discovery on 2026-12-10. Translations reuse the website's wording where it matches; the rest is machine-translated, for native speakers to review. |
| D26 | The next 7 days of content are fetched while the app is open: on launch, on resume, and after following a campaign. There are no OS background tasks. | Anyone who opens the app weekly always has a week stored, without a native plugin or battery-related review. |
| D27 | The data layer gives the notification scheduler the list of commitments and nothing more. The scheduler (`lib/services/reminder_schedule.dart`) works out each actual reminder moment from the commitments, by the server's rules (daily, weekly, monthly on a day or the first of a weekday, date lists, start and end dates, each in its own time zone), and schedules the soonest 64 as one-off notifications, again on every launch, resume and change. | iOS keeps at most 64 waiting notifications per app. Someone who doesn't open the app for longer than those 64 cover stops getting reminders until they do (built 2026-12-14). |
| D28 | A personal-start campaign is prayed a day at a time, not by the calendar: "Day 3 of 40", and a list of the days reached. Praying the day the person is on (Amen, or the first ping 5 seconds in) opens the next one the following day; skipped days wait. The device keeps its own count (`EntryProgress` on the followed campaign) and takes the server's `current_entry`/`advanced_on` when it is further. A date campaign keeps the date bar; one that hasn't started shows when it starts, one that has ended opens on its last day. | The same rule as the server's `openEntry`, so app and web agree. The device count works offline; the server's is the authority once it arrives (every followed campaign has a commitment, D29). The server counts an amen sent late for the day of its `prayed_at`, so an offline day doesn't drift. |
| D29 | Following a campaign is a sign-up: the prayer-time sheet asks for the times in the web's shape (time; weekdays, or on a monthly campaign the 1st, the 15th or the first of a weekday; how long when the campaign asks; one time zone, the device's by default), and its Save follows the campaign with them. Every route uses it: the details page, a share link and onboarding, whose last step is the prayer time with no Skip. A campaign that has ended takes no sign-ups. | Decided in discovery on 2026-12-08: "follow the same pattern that the web uses in order to create the same commitment shape". 24/7 campaigns get the plain form until the 24/7 sign-up card; the champion's own sign-up questions have their own card. |
| D30 | ~~The reminder switch on a prayer time is device only.~~ Superseded 2026-12-21 by D43: each prayer time has a pause/play button that pauses it on the server, as My prayer does, so its emails stop too. | Superseded: a switch the server never heard of left email reminders running for a time the person had turned off. |
| D31 | The Reminders screen is "Prayer times": one list as before, sorted earliest first or by campaign (kept between visits), each card naming its campaign in the campaign's brand colour. Tapping a time edits it. The add button asks which campaign (open ones, except a start-now campaign that has its time), then shows that campaign's sign-up form. Deleting a campaign's last time asks whether to stop praying for the campaign. A campaign's details page links to the screen. | A followed campaign always has a time, so the screen lists commitments rather than alarms. Board card "Check that the Prayer times screen and leaving a campaign behave the way we want" re-checks this. |
| D32 | No limit on how many campaigns someone follows. The swap modal is gone. Home switches between the carousel and a 2-column grid of tiles, remembered on the phone; both keep the order campaigns were followed in. | The server has none. A grid, not a list, so Home doesn't look like the Campaigns tab (decided 2026-12-10). The 64-notification limit is D27's card. |
| D33 | Settings → Past campaigns lists the campaigns behind the person, from `past` in each site of `GET /v1/me/subscriptions` (the same list as My prayer's Past), with their prayer and minute totals. The last list pulled is kept on the phone. Each opens the campaign's details page. | Decided 2026-12-10: past campaigns come from the server, so history survives a reinstall and, later, sign-in. |
| D34 | "Notify me when this campaign runs again" is sent at once (`RunNoticesArea.ask`), not through the outbox, and the phone keeps the list so the page says they asked. The pull's `waiting_to_hear` replaces it. | Someone told "we'll let you know" should be able to rely on it. The server's list drops requests once answered and brings in the account's other phones. |

| D35 | Signing up has a second step: Apple, Google, or a name and email proved with a six-digit code, then the champion's questions and the consents. Skip leaves all of it out, required questions too, and follows the campaign anonymously. Someone signed in sees only the questions and consents. The answers go through the outbox after the sign-up (`OutboxKind.signupDetails`). | Nath, 2026-12-16: "matches the signup form on the web, but allow the user skip without signing up". |
| D36 | A campaign's section titles, button labels and share message come from the server (`text` on its pages): the champion's wording, else the website's. The app's own strings stand in when there are none, and cover only its own screens. Reminders keep the app's text. | One place for a site's translations. Decided 2026-12-11 and 2026-12-17. |
| D37 | 24/7 campaigns sign up with the website's slot picker. "Daily" makes one daily prayer time; chosen dates make one `dates` prayer time. Its dates can be removed but not edited. Coverage is never read from the stored copy, so the picker needs a connection. | Others are choosing slots too. Built 2026-12-17. |
| D38 | "Add to calendar" opens the phone's own new-event screen, filled in (`lib/services/device_calendar.dart`). The app never writes to the calendar, so a later change doesn't update the event, and it sets no alert. | No calendar permission, and the person decides on alerts. Ruled out: events the app keeps in step. |
| D39 | An app store review is asked for once, after the 3rd Amen in all or when a campaign ends, whichever is first. It goes before the invitation to share, which waits for the next Amen. | Nath, 2026-12-17: the 10th Amen was too far away. A campaign can end before 3 prayers. |
| D40 | A code can be resent once straight away; after that, each resend waits 30 seconds (`lib/services/code_cooldown.dart`), counted per address and kept while the app runs, so reopening the sheet doesn't reset it. The server's own limits (5 an hour, 10 a day) stay, and its `Retry-After` is shown as how long to wait. | Nath, 2026-12-17, after running into the limit by tapping resend. |
| D41 | The emailed-code sheet closes only by its Cancel button (`showEmailCodeSheet`): a tap outside, a swipe down and Android's back do nothing. Other form sheets still swipe away, and each has a Cancel too (report, feedback, contact, prayer time): once a form is taller than the screen, with the keyboard up or its errors showing, a swipe down scrolls it instead of closing the sheet. | Nath, 2026-12-17: a stray tap lost the sheet, and the sign-up had to start again with a new code. Nath, 2026-12-18: the report sheet could not be closed once its errors filled the screen. |
| D42 | A sign-up ends with "You're signed up" (`components/signup/signed_up_sheet.dart`): the times chosen, each with "Add to calendar", and Done. After onboarding it opens over Home. Several chosen dates get a line pointing to Prayer times instead. | Nath, 2026-12-17. After the sign-up, not a step in it, so it adds nothing to fill in and the times can no longer change under the event. Over Home, so the sign-up is sent even if the person leaves for their calendar. Ruled out: one button for every date, which needs calendar permission (D38). |
| D43 | One subscription per account per site, shared with the web (`context/decisions/2026-12-21-one-subscription-for-web-and-app.md`): after sign-in the pull brings the account's web sign-ups too. Notifications are one app-wide switch (`NotificationsSetting`, sent as `notifications` on `PATCH /v1/devices/me`); off, no local reminders are scheduled and the server sends no pushes. Each prayer time pauses and resumes with `paused`, and a time switched off on the phone before this was paused once on upgrade. Settings → Notifications holds the switch and each site's emails (`email` on `PUT /v1/sites/<site>/subscription`) with one for all; turning email on needs a signed-in account, and a refused change switches back. The prayer-time editor says whether the phone and email remind, with a button to that page. | Nath, 2026-12-21: people moving between the web and the app lost their campaigns, and a per-time phone switch didn't stop emails. |

## Sync assumptions

These came from an audit of every server path that writes `pt_subscription`,
`pt_commitment` or the device account. They were confirmed in discovery on
2026-12-07.

| # | Assumption | Evidence | Check |
| --- | --- | --- | --- |
| A1 | Only the app changes an anonymous app user's choices. Once the person signs in, My prayer on the web can change them too (the account has one subscription per site, shared with the web); the pull brings those changes in: an unsubscribe shows as `unsubscribed` and stops reminders, and a paused time shows paused. The system and admins change status and remove rows. | An anonymous device account has no email, so `/my` can't reach it. After sign-in the account has the provider's verified email, and its app subscriptions get a contact on each site (`joinAppAccount`), so the admin intercessor routes reach them like a web sign-up's. | Re-check with the magic-link card |
| A2 | The server wins on status and removals: `inactive`, `completed`, `unsubscribed`, a campaign ending, a site unpublished, archived, suspended or deleted, and a commitment deleted. The device wins on which campaigns are followed and on prayer times. | Worker `appInactivity` (`apps/worker/src/daily/subscriptions.ts:43-65`), `completePersonalStart` (`apps/worker/src/daily/campaigns.ts:43-87`), `endCampaign` (`packages/shared/src/campaign-end.ts:8-22`), and the admin intercessor routes. | Confirmed |
| A3 | The app pulls `GET /v1/me/subscriptions` on launch and on resume, and compares it field by field. | `/v1` exposes no timestamps (`apps/public/server/utils/app-api.ts:80-120`). `updated_at` is skipped by `endCampaign`, by the worker setting `finished_at`, by `refreshReminders` and by `recordActivity`, and no database triggers set it. | Confirmed |
| A4 | `inactive` is temporary, not removed. The next ping or amen reactivates it. | `recordActivity` changes `inactive` to `active` (`packages/shared/src/subscriptions.ts:376-381`). | Confirmed |
| A5 | `completed` is a dead end through `/v1`. The app shows the campaign as finished and doesn't try to revive it. | `PUT subscription` leaves `completed` as it is. Only `unsubscribed` comes back, and only with `resubscribe: true` (`apps/public/server/routes/v1/sites/[slug]/subscription.put.ts:24-26`). | Re-check before build |
| A6 | Server state is keyed by site slug. The server's subscription id is replaceable. | Anonymization (`apps/worker/src/daily/retention.ts:40-68`) and release after the device is removed (`retention.ts:74-93`) set `user_id` to null. The next PUT or POST creates a new subscription (`apps/public/server/utils/app-api.ts:71-76`) and the old commitments are not reattached. The pull names the subscription ids it holds. A site the server answers in `deleted_sites` (the person deleted their data there) is forgotten on the phone, not sent again. | Confirmed |
| A7 | A `401 Unknown credential` means the device was removed. The app registers again and replays its local state. The prayer history held under the old account on the server is lost. A `401 Account deleted` is different: the person deleted the account, so the app clears itself back to onboarding and sends nothing again. | `requireDevice` (`apps/public/server/utils/app-api.ts:17-27`). Devices unseen for 12 months are deleted (`retention.ts:74-93`). There is no recovery endpoint. | Confirmed |
| A8 | Real last-write-wins waits for a second editor. Sign-in now makes one possible (another phone of the account), but neither side has an `updated_at` that every write bumps; the pull still treats the server as right except for changes still in the outbox. | It needs an `updated_at` that every write bumps and that `/v1` returns. Neither exists today. | Re-check when two phones editing one account causes trouble |
| A9 | Signing in with Google, Apple or an emailed code merges the phone's anonymous account into the person's account on the server (`POST /v1/devices/me/identity` or `/me/email/confirm`, `joinAppAccount`); the phone keeps its credential, which then acts for that account. The pull takes on campaigns with prayer times that another phone of the account follows (`SyncArea._adoptNew`), except while anything for that site is still on its way. Where the account already had a different prayer time in a personal-start campaign, the answer's `combined_times` says which was kept, and the app shows it once (`showCombinedTimesModal`; see `context/decisions/2026-12-22-merged-prayer-times.md`). | Decided 2026-12-10, see `context/decisions/2026-12-10-app-sign-in.md`. Linking a typed-in email (magic link) is still its own card and should use the same merge. | Confirmed |
| A10 | Campaign pages work for every site, custom domains included: `/v1/sites/<slug>/pages/…` builds them on the `api.` host for the site's address, so nothing redirects to the custom domain. | `apps/public/server/utils/app-pages.ts`. Changed 2026-12-15; before, pages came from `/api/view` on `<slug>.<base host>` and followed a 301 to the custom domain. | Confirmed |
| A11 | `POST …/commitments` is idempotent by rule: sending a rule the person already holds in that campaign returns the held commitment. Saves for one subscription take turns (a row lock), so two at once can't both insert. For personal-start (`start_mode='join'`) campaigns, a person has only one commitment, and a second `POST` replaces its prayer time (restarting the campaign if it had finished). | `insertCommitment` (`packages/shared/src/subscriptions.ts`); worker test "gives two saves of the same prayer time at once one prayer time". | Checked 2026-12-14 |
| A12 | The server's subscription `id` is a UUID string. | Found by the live check on 2026-12-07: the app first stored it as an integer, and the first `PUT subscription` failed to apply. | Confirmed |

## Server responses the outbox must handle

An action queued in the outbox can reach the server after the server has
changed the row it acts on. These are the responses the outbox has to map to
local state.

| Call | Server state | Response |
| --- | --- | --- |
| `PUT /v1/sites/<slug>/subscription` | `inactive` | Reactivated by `recordActivity` |
| `PUT /v1/sites/<slug>/subscription` | `completed` | 200, still `completed` |
| `PUT /v1/sites/<slug>/subscription` | `unsubscribed` | 200, still `unsubscribed` unless `resubscribe: true`, which only following a campaign or Start again sends |
| `POST …/commitments` | Campaign ended | 409 "Campaign is not open" |
| `POST …/commitments` | Subscription `unsubscribed` | 409 "Unsubscribed": the site's campaigns show as unsubscribed |
| `POST …/commitments` | Subscription `inactive` or `completed` | 201, inserted; the status doesn't change |
| `PATCH` or `DELETE …/commitments/<id>` | Commitment deleted or left | 404 |
| Any `/v1/sites/<slug>/*` | Site draft, suspended or deleted | 404 "Site not found" |
| Any authed call | Device row deleted | 401 "Unknown credential" |
| `PUT` or `POST` after the subscription was anonymized or released | No subscription for this account | Silently creates a new subscription with a new id |

In `GET /v1/me/subscriptions`, a left commitment looks the same as a deleted
one: both are absent. A suspended org looks the same as a deleted site: the
subscription is absent. A finished personal-start commitment (`finished_at`)
isn't exposed. The app can infer it only from `current_entry`.

## Open questions

None.

## Follow-ups

| Item | Where | Raised |
| --- | --- | --- |
| Add a /v1 news signup for app users (email linking) | Backlog card under "Create prototype" | D10 |
| Register the app for push notifications (OneSignal) | Backlog card under "Create prototype" | D12 |
| Check that the Prayer times screen and leaving a campaign behave the way we want | Backlog card under "Create prototype" | D31 |
| Check Home's campaign carousel and switcher with many campaigns | Backlog card under "Create prototype" | D32 |
| Return a reliable `updated_at` from `/v1`, bumped by every write | `context/plans/2026-09-24-mobile-app.md`, Later: "Last write wins across devices" | A8 |
| A `/v1` way to bring back a `completed` subscription | `context/plans/2026-09-24-mobile-app.md`: "Praying a finished campaign again" | A5 |

## Build plan

The order of the build. Each step leaves `flutter analyze` and `flutter test` passing.

1. **Remove what's going.** Starred and downloaded prayers (D11), the news signup step and service (D10), and the SharedPreferences migrations from earlier layouts (D16).
2. **Foundation.**
   - `lib/config/server_config.dart`: `PT_BASE_HOST`, the Debug-screen override, and the API and site hosts (D17).
   - `lib/data/db/`: the `drift` database (D15) with followed campaigns, site subscriptions, commitments, the outbox, prayer records and stored content days.
   - `lib/data/api/`: an HTTP client with typed errors (`ApiException` by status) and the device credential (D14).
3. **Repositories.**
   - `ApiCampaignRepository`: `/v1/directory`, `/v1/sites/<slug>`, then `/v1/sites/<slug>/pages/<campaign>` (D7).
   - `ApiPrayerContentRepository`: `/v1/sites/<slug>/content/<day>`.
   - `ApiAccountRepository`: device registration, subscriptions, commitments, amen, pings, collect and `/v1/me/subscriptions`.
   - The sample repositories stay, for tests and for running with no server.
4. **Areas** (D1, D2), in `lib/state/`:
   - `IdentityArea`: registration as a sealed state, when onboarding finishes or before the first outbox send (D4).
   - `Outbox`: one queue per site, plus a device queue (D3, D21, D22, D23).
   - `FollowedCampaignsArea`: follow, unfollow, active campaign, language override (D13), server state (D19).
   - `CommitmentsArea`: prayer times in the server's shape (D6, D24), which replaces `Reminder`.
   - `PrayerArea`: pings online only (D20), amen through the outbox, history (D9).
   - `ContentStore`: 7 days stored on disk (D8, D26).
   - `SyncArea`: the `/v1/me/subscriptions` pull and merge (A2–A6).
5. **Wire the UI.** Replace the global controllers with the areas; turn the reminders form into a commitment form (daily or weekly; monthly on monthly campaigns; one prayer time on personal-start campaigns); schedule notifications from commitments (D27); show campaign card states (D19); add the "Prayer language" selectors (D13, D25).
6. **Tests** (D18) and the README's Data section.

## Build status

Built on 2026-12-07, steps 1–6 above. `flutter analyze` is clean and
`flutter test` passes (59 tests, including every row of "Server responses the
outbox must handle").

Checked against a local server (`PT_BASE_HOST=localhost:3031`):

- From a test: registering, following a campaign, adding a prayer time,
  editing it, an amen, the pull and leaving all landed on the server as
  expected, and `/v1/me/subscriptions` matched what the device had.
- In the iOS simulator: the campaign list loaded from the server; following a
  campaign registered the device (`ios`) and joined the site with the device's
  language and time zone; a new reminder became a daily commitment with the
  campaign's default length; turning it off paused it on the server.

### Where the build differs from the plan

- **Stored content.** Instead of a table of content days, public `GET`
  responses are kept in one `CachedResponses` table, read through the API
  client. Prayer content is read from it first (D8); campaign lists and pages
  are read from it only when offline. This also lets the app open campaigns
  and themes on an offline cold start, which a content-only table couldn't.
  The campaign list is loaded at launch and kept in memory; it is loaded
  again on resume once it is more than 5 minutes old, and on pull to
  refresh, so a campaign published, relaunched or ended while the app stayed
  open shows up.
- **Registration** isn't an outbox entry: the outbox registers first whenever
  it has something to send and onboarding has ended.
- **The prayer-time form** (D29) covers daily and weekly prayer times, a
  monthly one on the 1st, the 15th or the first of a weekday for monthly
  campaigns, how long when the campaign asks, several times in one sign-up
  and the time zone. 24/7 campaigns have their own (D37).
- **Editing the time zone** needed a server fix: `PATCH …/commitments/<id>`
  now applies `timezone` (`apps/public/server/utils/sub-actions.ts`).
- **Android Auto Backup is off** (`android:allowBackup="false"`), so the
  credential can't be copied onto a new phone (D14).

### Known gaps

- A site has one subscription language on the server. With two followed
  campaigns on one site in different languages, the last one changed wins
  there; each campaign's content still comes in its own language.
- The Android emulator can't resolve `<slug>.localhost`, so a local server
  works on the iOS simulator only.
