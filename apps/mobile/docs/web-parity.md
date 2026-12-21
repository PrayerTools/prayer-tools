# Web and app parity

This compares what an intercessor sees and does on the Prayer.Tools website
(`apps/public`) with the Flutter app (`apps/mobile`). It also covers the
champion settings that change what intercessors get. It was checked against
the code on 2026-12-10, and updated as cards were built. Each table covers one area. **Web** and **App** say
where each side does the feature; paths are relative to the repo root, and app
paths are under `apps/mobile/lib/`. **Status** is one of:

- 🟢 Same
- 🟡 Different (the cell says how)
- 🔴 Missing in app
- 🔵 App only
- 🟣 Planned (card), meaning a backlog card exists
- ⚪ Decided, meaning a choice already made in discovery (see
  `apps/mobile/docs/data-layer.md`)

Gaps that are neither planned nor decided are listed under "Questions to work through" at the end.

## Landing page

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Hero: campaign name, subtitle, image, credit | `CampaignHero.vue`, `LandingView.vue` | `_Hero` in `screens/campaign_details_screen.dart` | 🟢 Same |
| Brand colour and site logo | `SiteShell.vue` | `theme/campaign_theme.dart`, `components/misc/campaign_image.dart` | 🟢 Same |
| Sections in the champion's order, hidden ones left out | `page.sections` (`shared/view.ts`) | `_landingCards` follows `sections` | 🟢 Same |
| Why and About text | `LandingView.vue` | `_HtmlCard` | 🟢 Same |
| Goal: progress, "Day 8 of 10", praying now, signed up since | `GoalProgress.vue`, `GoalCalendar.vue` | `_GoalCard`: the website's wording, order and rules (`campaignStanding`, `GoalProgressSummary`), with its calendar (`components/cards/goal_calendar.dart`) | 🟢 Same |
| Stories (read) | stories section | `_StoriesCard` | 🟢 Same |
| Share a story | `StoryForm.vue`, `server/api/story.post.ts` | `components/forms/story_form.dart` on the ended campaign's page, where the website also has it | 🟢 Same |
| How it works | `how` section | `_HowCard` | 🟢 Same |
| Today's prayer preview | `today` section | `_TodayCard` | 🟢 Same |
| Custom sections | image, video, button | `_CustomCard`: image, video (`components/misc/video_embed.dart`) and button | 🟢 Same |
| Contact the champion | `ContactView.vue`, `server/api/contact.post.ts` | `components/forms/contact_sheet.dart`, with the champion's own questions | 🟢 Same |
| Side campaign cards | `page.side` | `_SideCampaignsCard` | 🟢 Same |
| About page (about, praying together) | `AboutView.vue` | About tab, plus an "About Prayer.Tools" card | 🟢 Same |
| Champion's own wording (renamed section titles, sign-up button text) | `st()` reads `site.strings` (`app/composables/useSite.ts`) | `text` in `/v1/sites/<slug>/pages/…`: the champion's wording, else the website's; the app's strings stand in offline | 🟢 Same |
| Page language | `/<lang>/…` path, `LanguageSwitcher.vue` | `GET /v1/sites/<slug>/pages/<campaign>?language=` in the campaign's prayer language; the switcher lists the site's languages | 🟢 Same |
| Stats page | `StatsView.vue`, `StatsGrid.vue` | Stats tab beside About (`components/cards/stats_cards.dart`); an ended campaign's own page has its final results | 🟢 Same |
| 24/7 coverage page | `CoverageView.vue` | none | 🟣 Planned (card): 24/7 sign-up (D29) |
| The site's past campaigns (footer) | `SiteShell.vue` `footer.past` | Settings → Past campaigns lists only the person's own | 🟡 Different |
| Browse campaigns across sites | no public directory page | Campaigns tab from `/v1/directory` | 🔵 App only |
| Ended campaign: thanks, results | `BetweenView.vue` | `_betweenCards` | 🟢 Same |
| Ended campaign: champion's call to action, "keep praying in X", read the prayer guide | `page.next`, `page.hasGuide` | `BetweenPage.next`/`hasGuide`, `NextStepButton` on the ended page and the celebration screen | 🟢 Same |
| Ended campaign: next run of the series | `page.again` | `_againCampaign` card | 🟢 Same |
| Notify me when it runs again | `NotifyForm.vue`, `server/api/notify.post.ts` (email) | `components/cards/notify_card.dart`: one tap for a push, and by email too once signed in | 🟢 Same (the app adds the push) |
| Report a campaign | no web page; `/v1/sites/<slug>/report` exists for the app | `components/feedback/report_campaign_sheet.dart`; the reporter's email is required or taken from their account | 🔵 App only |

## Sign-up

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Where it starts | form on the landing page and `/signup` (`SignupForm.vue`) | Follow → prayer-time sheet, then who you are and the champion's questions (`components/signup/signup_details_step.dart`); the same as onboarding's last two steps | 🟢 Same (the second step can be skipped) |
| Name and email | required | offered in that step, with Apple and Google; skipping it keeps the anonymous device account (D4, D14) | ⚪ Decided |
| Daily or weekly times, up to 10 in one sign-up | `CommitmentFields.vue` | `components/reminders/prayer_time_form.dart` (`kMaxTimesPerSignup`) | 🟢 Same |
| Monthly: the 1st, the 15th, or the first of a weekday | `CommitmentFields.vue` | `prayer_time_form.dart` | 🟢 Same |
| How long (required, optional or hidden; options; default) | `CommitmentFields.vue` | `prayer_time_form.dart` | 🟢 Same |
| Time zone | `signup.timezone` | `TimezoneField`, device zone by default | 🟢 Same |
| Personal-start campaign: one time | server keeps one commitment | D24 | 🟢 Same |
| 24/7 slot picker and specific dates | `SignupForm.vue` with `/api/coverage.json` | `components/reminders/coverage_times_form.dart` with `/v1/sites/<slug>/coverage`, step for step; the last step sums up the chosen times (`components/signup/schedule_summary.dart`) | 🟢 Same |
| Sign-up questions | `form.fields` | `components/forms/question_fields.dart`, in the sign-up's second step | 🟢 Same |
| Consents: site updates, Prayer.Tools news, the site's own options | `SignupForm.vue` consent fieldset | the sign-up's second step | 🟢 Same |
| Email verification | `verificationEmail`, check-email prompts | none needed | 🟡 Different: nothing to verify |
| Google or Apple at sign-up | `SignInButtons.vue` in the form | Settings → Account, merges the phone into the account | ⚪ Decided |
| Bot check | Turnstile | none | 🟣 Planned (card): App Attest |
| Referral (`?r=`) credited to the sharer | `server/api/signup.post.ts` `referral` | none | ⚪ Decided: not in the app |
| Joining a side campaign when already signed up | confirm by email (`addTimesEmail`) | follows at once | 🟡 Different: no confirmation step |
| Confirmation after signing up | lands on `/manage`, with the calendar link (`ManageView.vue`) | "You're signed up", with Add to calendar (`components/signup/signed_up_sheet.dart`, D42) | 🟢 Same |
| Share prompt after signing up | `SharePrompt.vue` | none | 🟣 Planned (card) |
| Sign-ups closed on an ended campaign | `signup.closed` | no Follow on an ended campaign (D29) | 🟢 Same |
| Prayer language | the site language at sign-up, one per site | per campaign, "Same as app" by default (D13) | 🟡 Different: the server still holds one language per site (data-layer "Known gaps") |

## Prayer

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| The day's prayer | `PrayView.vue` | `components/prayer_content/prayer_session_view.dart` | 🟢 Same |
| Moving between days | previous / next buttons | day bar, calendar sheet, list of days | 🟡 Different: the app adds the calendar and list |
| Personal-start: a day at a time, next opens tomorrow | `/api/pray/position` | `EntryProgress`, D28 | 🟢 Same |
| Campaign not started yet | `NotStartedView.vue` | `campaign_not_started_view.dart` | 🟢 Same |
| Amen | `server/api/pray/amen.post.ts` | `/v1/sites/<slug>/amen` through the outbox | 🟢 Same (the app also queues it offline) |
| After Amen | "Thank you" and a next-day button | thank-you verse modal (`prayer_thank_you_modal.dart`) | 🟡 Different |
| Praying now | shown only when `settings.showPrayingNow` | `PrayingNowBanner`; the `/v1` ping returns null when the site hides it | 🟢 Same |
| Prayer timer | `PrayTimer.vue`: countdown from the person's duration, chime at the end | `components/prayer_content/prayer_timer.dart`: the prayer time's length, else 15; a notification when time is up | 🟢 Same |
| Praying as a group | `server/api/pray/group.post.ts` | `praying_as_group.dart`; `group_size` on the `/v1` Amen, once per session | 🟢 Same |
| Session pings | 30 s, 60 s, then every minute | online only (D20) | 🟢 Same |
| Offline prayer (today plus 7 days stored) | none | D8, D26 | 🔵 App only |
| Share prompt after the 3rd and 7th Amen | `PrayView.vue` `amen()` | none | 🟣 Planned (card) |
| Prayer history | on the server | on the device (D9) | 🟣 Planned (card): `/v1` prayer history |

## Managing prayer times

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| List of prayer times | `ManageView.vue`, `MyView.vue` with `CommitmentList.vue` | Prayer times screen (`screens/prayer_times_screen.dart`, D31) | 🟢 Same |
| Add, change, remove a time | `server/api/manage/commitments/*`, `server/api/my/[org]/[sub]/commitments/*` | `/v1/sites/<slug>/commitments` | 🟢 Same |
| Pause and resume | `manage.pause` | pause/play on each prayer-time card, sent as `paused` (D43) | 🟢 Same |
| Leave a campaign, keeping its history | `manage.leave` | Clear from Home (D19), Remove | 🟢 Same |
| Unsubscribe from a site, resubscribe | `server/api/manage/status.post.ts` | leaving a site's last campaign deletes the subscription | 🟡 Different |
| Time zone | per site on Manage and My prayer, and per time | per prayer time, the device's by default | 🟣 Planned (card): time-zone changes |
| Language | per site | per campaign (D13) | 🟡 Different |
| Add to calendar (.ics per time, calendar feed) | `CommitmentList.vue`, `server/routes/ics/[file].get.ts` | the phone's own new-event screen, filled in (`services/device_calendar.dart`); no feed | 🟢 Same (one-off, not a feed) |
| Stop all reminders or all emails, on every site | `server/api/my/stop-all.post.ts` | the phone's notification settings | 🟡 Different |
| One subscription per site, web and app (after sign-in) | web sign-ups show in the app; My prayer can pause, unsubscribe, stop all | the pull brings the account's web sign-ups and follows changes: "Unsubscribed" with Start again, and a paused time shows paused (D43) | 🟢 Same |
| Ongoing campaign: sign up for more or leave | — | `services/campaign_renewal.dart`, `screens/renew_campaign_screen.dart` | 🔵 App only: asks only once specific-date times have all passed. The app's own form makes recurring times with no end, so until the 24/7 sign-up (D29) adds specific dates, only date picks made on the website reach it |

## Account and My prayer

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Sign in by email | `server/api/my/link.post.ts`: a link | `components/account/email_sign_in_sheet.dart`: a six-digit code | 🟢 Same (a code in the app, so it works whichever device the email is read on) |
| Sign in with Google or Apple | `server/utils/social-sign-in.ts` | Settings → Account (`components/account/account_section.dart`) | ⚪ Decided |
| Sign out | `server/api/my/logout.post.ts` | none | 🟣 Planned (card), undecided |
| Account name | editable (`server/api/my/account.post.ts`) | Settings → Account, for accounts that sign in by email | 🟢 Same |
| Change email | `server/api/my/email.post.ts` | Settings → Account, for accounts that sign in by email | 🟢 Same |
| Language | site language switcher; the account's email language | one Language setting for app text and prayers (D25) | ⚪ Decided |
| App text in the website's 26 interface languages | `i18n/locales/` | `lib/l10n/` → `AppStrings` | ⚪ Decided |
| Current campaigns on every site | My prayer, per site | Home: carousel or grid (D32) | ⚪ Decided |
| Past campaigns with prayer totals | `my.past` | Settings → Past campaigns (D33) | ⚪ Decided |
| News toggles (Prayer.Tools, GO, site updates, the site's own, champion updates) | `MyView.vue` "Emails" | none | 🟣 Planned (card) |
| Download my data | `server/api/my/export.get.ts`, `server/api/manage/export.get.ts` | Settings, `GET /v1/me/export` to the share sheet | 🟢 Same |
| Delete my account and data | `server/api/my/delete.post.ts`, `server/api/manage/delete.post.ts` | Settings, `POST /v1/me/delete`; says first when a champion's account stays (`GET /v1/me/deletion`) | 🟢 Same |
| Sites I manage, start a campaign | `MyView.vue` "managing" | none | 🔴 Missing in app |
| Theme | toggle on platform pages (`ThemeToggle.vue`) | System / Light / Dark in Settings | 🟡 Different |
| Feedback | `FeedbackWidget.vue` | `components/feedback/feedback_sheet.dart` | 🟢 Same |
| "Are you still praying?" | check-in emails (`apps/worker/src/jobs/checkin.ts`) | a push, and the same email once signed in | 🟢 Same |

## Emails and reminders

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Prayer reminder at the chosen time | `reminderEmail`, worker sweep | local notification (`services/reminders_notifications.dart`), and the email too when the site's emails are on (Settings → Notifications, D43) | 🟡 Different: local, generic text |
| Emails on or off for a site | unsubscribe and restart links | one switch per site and one for all, in Settings → Notifications (D43) | 🟡 Different: the web has no switch, only stop and start again |
| Reminders for monthly and date-based times | email | local notifications (D27) | 🟢 Same |
| The champion's reminder text | `email_text.reminder` in every reminder email | emails only: phone reminders keep the app's short text (decided 2026-12-17) | ⚪ Decided |
| Welcome with prayer times and manage link | `welcomeEmail` | sent the first time the person turns a site's emails on (D43) | 🟢 Same |
| Thank-you when a campaign ends | `thankYouEmail` with the end message and call to action | celebration screen (D19); push later | ⚪ Decided; push is Planned (card) |
| "It runs again" | `runsAgainEmail` | push, and `runsAgainEmail` for a signed-in person who asked | 🟢 Same |
| Restart reminders after going inactive | `restartEmail`, `RestartView.vue` | the next prayer reactivates | 🟡 Different |
| Site updates and champion's emails | marketing layer | none | 🟣 Planned (card): email linking and news |
| Champion's push announcements | `apps/worker/src/jobs/push-announcement.ts` | the app isn't registered for push | 🟣 Planned (card): OneSignal |
| Stop reminders when told to by the server | — | — | 🟣 Planned (card): silent push |
| Deep links into the app from links | reminder link `/pray#p=…` credits the prayer, so it stays on the website | campaign and prayer pages on `*.prayer.tools` and `go.prayer.tools` (`services/site_links.dart`) | 🟢 Same |

## Sharing and giving

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Share button | `ShareButton.vue`: native share or WhatsApp, copy link | `components/misc/share_campaign_modal.dart`: QR code and share sheet, on details and Home cards | 🟡 Different: QR in the app, no copy-link |
| Link shared | the site's own URL with `?r=<referral>` (`useSite.ts` `shareUrl`) | the campaign's page on its site's Prayer.Tools address, no referral | ⚪ Decided: no referrals in the app |
| Share message | the champion's per-language message (`site.shareMessage`) | `Campaign.shareMessage`: the champion's, else the website's | 🟢 Same |
| Share prompts | after sign-up, 3rd and 7th Amen | none | 🟣 Planned (card) |
| Give | `footer.give` → `site.donateUrl` | none | 🟣 Planned (card) |

## Campaign settings that reach intercessors

| Feature | Web | App | Status |
| --- | --- | --- | --- |
| Template (`generic`, `ramadan`, `disaster_4`, `anytime`) | `packages/shared/src/setup.ts` `TEMPLATES` | `Campaign.templateOf` (about title, labels) | 🟢 Same |
| Goal and target | `GoalProgress.vue` | `GoalProgressSummary`, on the details page and list cards | 🟢 Same |
| Cadence: daily, weekly, monthly | entry labels, monthly form | `campaignRunLabel`, monthly form | 🟢 Same |
| Start mode: on a date or when the person joins | `start_mode` | D28 | 🟢 Same |
| End: a date, a number of days, none | `end_mode` | `campaignWhenLabel` | 🟢 Same |
| Durations and default length | `durationRule`, `durations`, `default_duration_min` | prayer-time form | 🟢 Same |
| 24/7 slot length | `slot_min` | the picker's slots | 🟢 Same |
| Languages and default language | `pt_site.languages` | per-campaign language for content, lists and pages | 🟢 Same |
| Sign-up questions | `SignupForm.vue` `form.fields` | `components/forms/question_fields.dart`, in the sign-up's second step | 🟢 Same |
| Consent options | `form.consentOptions` | the sign-up's second step | 🟢 Same |
| Branding: colour, logo, hero image, credit | `SiteShell.vue`, `CampaignHero.vue` | `CampaignTheme`, `CampaignImage`, `CreditPopoverButton` | 🟢 Same |
| Landing text, order, hidden and custom sections | `LandingView.vue` | `campaign_details_screen.dart` | 🟢 Same |
| Champion's wording overrides, share messages, reminder text | `site.strings`, `campaign.share.messages`, `email_text` | `text` and `shareMessage`; reminder text stays in emails | 🟢 Same |
| `show_people_count` | hides the people count | `Campaign.showPeopleCount` (`_GoalCard`, `campaign_list_card.dart`) | 🟢 Same |
| `show_praying_now` | hides praying now | the `/v1` ping returns null | 🟢 Same |
| `share_prompts` | `SharePrompt.vue` | none | 🟣 Planned (card) |
| `checkins_enabled` | check-in emails | followed by the app's check-ins | 🟢 Same |
| End message | `BetweenView.vue`, thank-you email | between card | 🟢 Same |
| Call to action / hand-on campaign (`cta`, `next-step.ts`) | `BetweenView.vue`, thank-you email | ended page and celebration screen; thank-you push later | 🟢 Same |
| Ending a campaign by hand | `ended_at`, `endCampaign` | pull marks it ended; celebrated, cleared from Home (D19) | ⚪ Decided |
| Side campaigns | landing cards, own address | `_SideCampaignsCard` | 🟢 Same |
| Relaunch (next run of a series) | `page.again` | between card | 🟢 Same |
| Contact form fields | `ContactView.vue` | opens the website | 🟡 Different |

## Questions to work through

### Q1. Should the app follow the site's "show people count" and "show praying now" settings?

**Built 2026-12-15 (option a).**

The app shows the people count on the goal card and campaign cards, and the
Pray screen's praying-now line, even when the champion has turned them off.
`/api/view` and `GET /v1/sites/<slug>` respect `show_praying_now`, but
`POST /v1/sites/<slug>/pings` always returns a count (at least 1), and the
app shows whatever comes back.

- a) The server enforces both: the `/v1` ping returns null when praying now is
  off, and the app reads `site.settings.showPeopleCount` from `/api/view` to
  hide the count.
- b) The app reads both from `site.settings` and hides them; the server stays
  as it is.
- c) Leave it: the app always shows both.

Recommendation: a. The server already decides this for the web, and a champion
who turned a count off expects it off everywhere.

### Q2. Should the app use the champion's own wording?

**Built 2026-12-17 (option a),** except the reminder text, which stays in emails.

The website shows the champion's renamed section titles and button text
(`site.strings`), their per-language share message (`site.shareMessage`), and
their reminder text in every reminder email. The app uses its own fixed text
for all three.

- a) Use `site.strings` and `shareMessage` from `/api/view`, falling back to the
  app's own text. Add the reminder text to notifications once push or a
  `/v1` field carries it.
- b) Share message only, which is what reaches people outside the app.
- c) Keep the app's fixed wording.

Recommendation: a, starting with the share message. It costs little and keeps
the champion's voice.

### Q3. Should campaign pages follow the chosen language now, or wait for the `/v1` landing-page endpoint?

**Built 2026-12-15:** the `/v1` landing endpoint, `GET /v1/sites/<slug>/pages/<campaign>[/about]?language=`, which the app now uses instead of `/api/view`.

D25 says the campaign lists and details come in the chosen language, but
`_landing` asks `/api/view` for `/<campaign>` with no language prefix, so the
landing and about pages always come in the site's default language (data-layer
"Known gaps"). The server takes the language from the path (`/<lang>/<campaign>`).

- a) Ask for `/<lang>/<campaign>` (and `/<lang>/<campaign>/about`) when the site
  offers the chosen language.
- b) Wait for the `/v1` landing-page endpoint (D7's card).
- c) Leave pages in the default language.

Recommendation: a. It's a small change and fixes a mismatch someone praying in
another language will see straight away.

### Q4. Should the app show the champion's call to action when a campaign ends?

**Built 2026-12-15 (option a).** A campaign has either a call to action or a next campaign, never both; either is the celebration screen's main button.

The website's ended page and thank-you email offer the champion's own button,
an invitation to the campaign it hands on to ("Keep praying with X"), or "You're still praying with X", and a "Read the prayer guide" button (`page.next`,
`page.hasGuide`). The app reads only `again` and `endMessage`, so a side
campaign never sends app intercessors on to the main campaign. The thank-you
push has the same gap (`context/mobile-app/todos.md` item 1).

- a) Read `next` and `hasGuide`, and show them on the ended page and the
  celebration screen.
- b) Ended page only.
- c) Leave it.

Recommendation: a. Handing people on to the next campaign is how side
campaigns grow the main one.

### Q5. What should the app do when a signed-in person changes an app subscription on the web?

**Built 2026-12-17 (option a).**

After sign-in, My prayer lists the account's app subscriptions (A1) and can
pause a time, unsubscribe from a site, or stop everything. The app's pull
ignores `unsubscribed`. The app's next subscription change sends
`resubscribe: true`, which reverses the web's unsubscribe. A time paused on the
web stops reminding on the phone, but its switch still shows on, and the app
can't resume it, because it never sends `paused` (D30).

- a) The app follows the server: `unsubscribed` stops reminders and shows a
  state on the card with a way to rejoin, and only a person's own action
  sends `resubscribe`. A time paused on the web shows with its reminder off.
- b) My prayer shows app subscriptions read-only and points to the app.
- c) Leave it.

Recommendation: a. "The server wins on status" (A2) already says so, and
silently undoing an unsubscribe is a consent problem.

### Q6. Which link should the app share, and should it carry the sharer's referral code?

**Built 2026-12-16:** the site's own Prayer.Tools address, which opens in the app or any browser. No referral code: the app doesn't do referrals.

The app shares `https://prayer.tools/app/<site>~<campaign>`. On the platform
host the public server answers 404 for anything outside `/my`, `/privacy` and
`/terms` (`server/middleware/01.host.ts`), so a friend without the app may land
on a 404. The link also carries no referral code, and the app doesn't send
`referral` when it joins a site, so the champion never sees sign-ups that came
through app shares.

- a) Share the site's own address with `?r=<referral_code>` (the app already gets
  `referral_code` from `/v1`), let the deep-links card open it in the app, and
  send `referral` on `PUT …/subscription` when the app was installed or opened
  from such a link.
- b) Keep `/app/…`, and add a server route that sends a browser to the site or
  the store.
- c) Leave it.

Recommendation: a. One link works in every browser and counts toward the
champion's share numbers; it fits the deep-links card.

### Q7. Should the Pray screen get the prayer timer and "praying as a group"?

**Built 2026-12-15 (option a).** The timer takes the prayer time's length, else 15 minutes, and notifies when time is up; prayer time is still counted only while the screen is on. The group count goes with the session's Amen (`group_size`).

The web's prayer page has a countdown timer set to how long the person said
they'd pray, and a "Praying as a group? Tell us how many" count that feeds the champion's
group-prayer stats. The app has neither.

- a) Add both; the timer takes the prayer time's `duration_min`. A `/v1`
  endpoint is needed for the group count.
- b) Group count only, since it changes the champion's numbers.
- c) Neither; the app stays minimal.

Recommendation: b now, then the timer. Group prayer is the prayer-group
leader persona's main action, and the app currently undercounts it.

### Q8. How does an app user ask to hear when a campaign runs again?

**Built 2026-12-16 (option a, with email):** one tap, answered by a push. Someone signed in, or who then signs in with an emailed code, gets the email too.

The app's "Notify me" button opens the website's form, which asks for an email
and later sends `runsAgainEmail`. An anonymous app user has no email in the
app, and the notice comes by email, not in the app.

- a) App-native: tapping "Notify me" records it against the account, and the
  notice comes as a push when the next run opens (after the OneSignal card).
- b) Keep opening the website's form.
- c) Hide it for app users until push exists.

Recommendation: b until push lands, then a.

### Q9. Should the app let people send a story?

**Built 2026-12-17:** the form is in the app, on the ended campaign's page.

The landing page shows published stories in both. Only the website has
"Share a story" (`StoryForm.vue`), with its permission choices.

- a) Link to the website's stories page, as contact already does.
- b) A native form posting to a new `/v1` endpoint.
- c) No story sending in the app.

Recommendation: a. It's cheap, and stories are how champions hear what prayer
is doing.

### Q10. Should the app offer "Delete my account" and "Download my data"?

**Built 2026-12-15 (option a).** A champion's account stays, as on the web, and the app says so before deleting.

Both are on the web (My prayer, the manage page) but not in `/v1`. Now that the
app creates accounts (anonymous ones, and Google or Apple sign-in), App Store
guideline 5.1.1(v) requires account deletion inside the app. Download is the
other half of the intercessor's "download or delete their data" use case.

- a) Add `/v1` endpoints for both, and two rows in Settings.
- b) Deletion in the app; download only on the web for signed-in accounts.
- c) Link to My prayer. This doesn't work for anonymous accounts, which can't
  sign in there.

Recommendation: a, with deletion done before the store submission.
