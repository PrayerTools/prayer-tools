# Prayer.Tools mobile app

Flutter app for praying for campaigns on prayer.tools. Its screens, layouts and
components are ported from the DOXA prayer app; its look follows
v3.prayer.tools: cream and navy, an orange brand colour, the system font and a
dark theme. See [docs/PLAN.md](docs/PLAN.md) for the plan and decisions.

The app talks to the public server's `/v1` API, works offline first, and
keeps its state in SQLite. See "Data" below and
[docs/data-layer.md](docs/data-layer.md) for the decisions behind it.

## Running

```bash
flutter run                                        # debug: the local server, localhost:3031
flutter run --dart-define=PT_BASE_HOST=v3.prayer.tools  # debug against staging
flutter run --dart-define=PT_BASE_HOST=sample           # recorded sample data, no server
flutter test
flutter analyze
dart run build_runner build --delete-conflicting-outputs  # after changing lib/data/db/
```

Production builds (`--dart-define=APP_ENV=production`) use `prayer.tools`;
debug builds use the local server `localhost:3031` (`bun run all` at the repo
root); other release builds use the staging server `v3.prayer.tools`. A debug
build on a physical phone needs `PT_BASE_HOST`, since `localhost` there is the
phone. `PT_BASE_HOST` overrides any of them, and is the server's `PT_SITE_BASE_HOST`: the API is `api.<base>`
and each site `<slug>.<base>`. A local server is reached over HTTP (on the iOS
simulator, `*.localhost` resolves to the Mac). The Debug screen can switch
server at runtime; that clears the device's data and takes effect on the next
launch.

There are no build flavors. Bundle / application ID: `tools.prayer.app`.

## Theme

- Colours live in `lib/theme/`: raw values in `app_colors.dart`, and the
  light/dark `AppPalette` in `app_palette.dart`. Everything else reads colours
  through `context.palette` — never `AppColors` or a `Color(0x…)` — so dark
  mode and campaign colours apply everywhere.
- The theme follows the device by default; Settings has System / Light / Dark
  (`services/theme_mode_controller.dart`).
- `CampaignTheme` (`lib/theme/campaign_theme.dart`) re-themes a subtree with a
  campaign's brand colour, adjusted for contrast in both modes.

## Gallery and Debug

In debug and internal-testing builds the top bar has a bug icon (Debug) and a palette icon
(Gallery). The Gallery shows every component, with switches for the theme and
for each sample campaign's brand colour. Neither route exists in production
builds (`APP_ENV=production`).

Useful debug links (they open before onboarding is finished):

```bash
# iOS simulator
xcrun simctl openurl booted "prayertools:///gallery"
xcrun simctl openurl booted "prayertools:///debug/skip-onboarding"
# Android
adb shell am start -a android.intent.action.VIEW -d "prayertools:///gallery" tools.prayer.app
```

`/debug/skip-onboarding` finishes onboarding following the first two live
campaigns and opens Home. Debug also has "Reset onboarding".

## Data

Decisions and the server behaviour they rest on are in
[docs/data-layer.md](docs/data-layer.md). In short:

- **Repositories** (`lib/data/repositories.dart`) are the border with the
  server: `CampaignRepository`, `PrayerContentRepository` and
  `AccountRepository`. `lib/data/api/` implements them over `/v1`;
  `lib/data/sample/` implements them
  from recorded responses in `assets/sample/api/`, for tests and for running
  with `PT_BASE_HOST=sample`. Re-record after reseeding or an API change, from
  the repo root: `bun run scripts/record-mobile-sample.ts [site base host]`.
- **Areas** (`lib/state/`) hold the logic and the state, one class each:
  `IdentityArea` (device registration), `Outbox` (changes on their way to the
  server, one ordered queue per site), `SubscribedCampaignsArea`,
  `PrayerTimesArea` (prayer times in the server's commitment shape),
  `PrayerArea` (pings, amens, history), `PrayerContentArea` (day numbers,
  languages, the week ahead stored on the device) and `SyncArea` (the
  `/v1/me/subscriptions` pull). `AppState` builds them once; screens reach
  them through `app`.
- **Storage** is SQLite through `drift` (`lib/data/db/app_database.dart`), plus
  SharedPreferences for small settings. Public `GET` responses are kept in the
  database, so campaigns and stored prayers open offline.
- Nothing is sent until onboarding ends; the device then registers an
  anonymous account and sends what was queued.
- Every campaign (main, side and past) is its own card, keyed
  `<site>~<campaign>`. Prayer days are numbered by the API; the app maps a
  date to a day from the campaign's start date and cadence, or from the
  person's own start on a personal-start campaign.
- `lib/data/memory_cache.dart` keeps loaded values in memory so screens paint
  without a skeleton when the data is already loaded.

## Strings

The app's own text is in `lib/l10n/`: `app_en.arb` is the source, with one
ARB file per language the website's interface is translated into
(`UI_LANGUAGES` in `packages/shared/src/languages.ts`). `flutter gen-l10n`
(run by `flutter run` and `flutter build` too; settings in `l10n.yaml`)
generates `lib/strings/app_strings*.dart`, which are checked in. Call sites
use `AppStrings.of(context).name`; code without a `BuildContext` uses
`currentStrings()`. Wording built from several messages, such as "3 h 20 min",
is in `lib/strings/composed_strings.dart`.

To add or change text, edit `app_en.arb` (with an `@key` description when the
context isn't obvious), add the key to every other ARB file, and run
`flutter gen-l10n`. Missing translations fall back to English and are listed
in `build/untranslated_messages.json`.

The app's text follows the one language setting in Settings, which also
picks the prayers' language (decision D25 in `docs/data-layer.md`).

## Sign-in

Signing in is optional (the sign-up's second step, or Settings → Account): with an
emailed code, or with Google and Apple, through their
native sheets, then `POST /v1/devices/me/identity`, which merges this
phone's anonymous account into the person's account (see
`context/decisions/2026-12-10-app-sign-in.md`). Each provider shows only
when it is configured for the build:

- **Apple** (iOS only): the Sign in with Apple capability
  (`ios/Runner/Runner.entitlements`) must be enabled on the App ID. The
  server accepts tokens for the bundle id (`PT_APP_APPLE_BUNDLE_ID`, default
  `tools.prayer.app`).
- **Google**: two git-ignored files, picked up by every `flutter run` and
  release build with no extra flags:
  - `assets/config/google.json` (copy `google.example.json`): `serverClientId`
    is the web client id, the same one as the server's
    `NUXT_SOCIAL_AUTH_GOOGLE_CLIENT_ID`; `iosClientId` is an iOS OAuth client
    for the bundle id in the same Google Cloud project.
  - `ios/Flutter/Google.xcconfig` (copy `Google.example.xcconfig`): the iOS
    client id reversed, the URL scheme Google returns through. Rebuild after
    changing it (a hot restart doesn't pick it up).

  Without them the build has no Google button; the release lanes warn.
  The server must accept tokens for `serverClientId`. Production does, as its
  own web client. A local server whose `NUXT_SOCIAL_AUTH_GOOGLE_CLIENT_ID` is
  another Google project's (or unset) needs it in `PT_APP_GOOGLE_CLIENT_IDS`
  in `apps/public/.env`, then a restart. Only the id is needed, no secret.
  Without it every Google sign-in is refused (401) and the app says
  "Sign-in didn't work".
  Android also needs an Android OAuth client for the package name and signing
  key's SHA-1 in the same Google Cloud project.

## Crash reports

Release builds send crashes and errors passed to `reportError` to GlitchTip
(through the Sentry SDK, `lib/services/crash_reporting.dart`), tagged with
the app version, `production` or `testing`, and the site being prayed for.
Debug builds send nothing. Requests never become breadcrumbs, so the device
credential and prayer text stay out of reports.

The DSN is in a git-ignored file, picked up by every release build:
`assets/config/crash_reporting.json` (copy `crash_reporting.example.json`).
Without it the build sends no reports; the release lanes warn.

Release builds keep Dart's debug symbols in `build/symbols` rather than in
the app. The release lanes upload them (and iOS dSYMs) when `glitchtip-cli` is installed and
`GLITCHTIP_ORG` and `GLITCHTIP_PROJECT` are set in `fastlane/.env`,
so stack traces stay readable.

## Push notifications

Prayer reminders are local notifications. The server's own pushes (a
campaign's thank-you when it ends, the notice that one runs again,
champions' announcements, "Are you still praying?") come through
OneSignal (`lib/services/push_registration.dart`): the app sends its push
subscription id to the server (`PATCH /v1/devices/me`, `push_id`) and again
whenever it changes, and a tap opens Home, the campaign that runs again, or the prayer of
the one they went quiet in. It asks for no permission of its
own: the reminders' permission prompt covers it.

The OneSignal app ids are in a git-ignored file, picked up by every build:
`assets/config/push.json` (copy `push.example.json`), with a `testing` id
(debug, internal and TestFlight builds) and a `production` one. Without it
the build registers for no pushes. The server's `ONESIGNAL_APP_ID` and
`ONESIGNAL_API_KEY` (worker) must be the same OneSignal app's.

Setup outside the repo: the Push Notifications capability on the App ID
(`ios/Runner/Runner.entitlements` has `aps-environment`), an APNs key
uploaded to each OneSignal app, and Firebase Cloud Messaging credentials
for Android in each OneSignal app.

## Deep links

Links to a campaign site open the app on its campaign and prayer pages, in
any language; every other page, and every emailed link, stays in the browser
(`lib/services/site_links.dart`).

| Link | Opens |
| --- | --- |
| `https://<site>.prayer.tools/[<lang>/][<campaign>]` | Campaign details, or onboarding with the campaign preselected. Without a campaign, the site's current one |
| `https://<site>.prayer.tools/[<lang>/][<campaign>/]pray[/<day>]` | That campaign's prayer |
| `https://go.prayer.tools/<site>/…` | The same, behind a short link or a printed QR code |

The app shares `https://<site>.prayer.tools/<campaign>`, also for a site with
its own domain: an app can't claim champions' domains, and this address leads
browsers there.

The same links work with the `prayertools://` scheme and the server's host
(`prayertools://paris.localhost:3031/lent-2027`), which is how to try them on a
simulator. So do the app's own routes, `prayertools:///app/<site>~<campaign>`
and `prayertools:///<site>~<campaign>/prayer[/<YYYY-MM-DD>]`.

The https links are claimed for `*.prayer.tools` and `go.prayer.tools` (and
the same under the staging server, `v3.prayer.tools`) in
`ios/Runner/Runner.entitlements` and the Android manifest. They open the
browser until the public server has these set (`apps/public/.env.example`):

- `PT_APPLE_APP_IDS`: `BU8VZ68HN6.tools.prayer.app`;
- `PT_ANDROID_PACKAGE`: `tools.prayer.app`, and `PT_ANDROID_SHA256`: the
  release signing certificate's SHA-256 fingerprint (Play App Signing's).

Both systems read a wildcard's file from its root, so
`https://prayer.tools/.well-known/apple-app-site-association` and
`/.well-known/assetlinks.json` must reach the public server, and so must
`go.prayer.tools`'s. Apple caches the file for about a day, and phones for up
to a week.

iOS builds are signed by team `BU8VZ68HN6` (automatic signing); the App ID
has the Associated Domains capability.

## Calendar

"Add to calendar" opens the system's own new-event screen through a small
platform channel: `ios/Runner/CalendarChannel.swift` (EventKitUI, no
permission from iOS 17; before it the system asks, with
`NSCalendarsUsageDescription`) and `MainActivity.kt` (an insert intent).

## Releasing

`release.sh` wraps fastlane (`fastlane/Fastfile`, one setup for both
stores); it finds Ruby and installs the gems itself. The platform is `both`
(default), `ios` or `android`; iOS needs macOS and Xcode.

```bash
./release.sh beta    [both|ios|android] [track]   # testing build: TestFlight / Play internal
./release.sh release [both|ios|android] [bump]    # production build: App Store review / Play production
./release.sh build   [both|ios|android] [beta|release]   # signed build only, no upload
./release.sh verify  [both|ios|android]           # check the store keys and the next build number
```

- **Build numbers** come from the stores: the highest uploaded to TestFlight,
  or on any Play track, plus one. `pubspec.yaml` holds only the version.
- **Versions**: `release` tags the commit `app-ios-<version>` or
  `app-android-<version>` once it's uploaded. The next `beta` or `release` on
  that platform then moves `pubspec.yaml` to the next version and commits it
  (a store takes no new builds of a released version). The bump is `patch`
  unless `release` is given `minor` or `major`. Push with
  `git push --follow-tags`. To set a version by hand, edit `pubspec.yaml`; it
  is never lowered.
- **beta** builds keep the Gallery and Debug screens. On iOS it waits for
  TestFlight to process the build and sets What to Test from
  `docs/testflight.md`. On Android it goes to `internal`, or `alpha`
  (closed) or `beta` (open) as the track.
- **release** builds with `--dart-define=APP_ENV=production`, which removes
  those screens (`lib/build_env.dart`). On iOS it uploads to TestFlight,
  waits for processing and submits for App Store review; once Apple approves,
  release it in App Store Connect. On Android it goes to the production track.
  Both use `fastlane/whats_new.txt` as the release notes (at most 500
  characters, for Play): update it for each release.
- After each build the Dart symbols (and iOS dSYMs) go to GlitchTip when
  `glitchtip-cli` is installed and `GLITCHTIP_ORG` / `GLITCHTIP_PROJECT` are set.

Single lanes run from this folder:
`bundle exec fastlane ios release submit:false` (upload, don't submit),
`bundle exec fastlane android beta track:alpha draft:true`.

### One-time setup

All in gitignored files: copy `fastlane/.env.example` to `fastlane/.env`.

**iOS**

1. Create an App Store Connect API key: App Store Connect → Users and Access
   → Integrations → App Store Connect API → Team Keys → **+**, with **Admin**
   access (automatic signing needs it to create the distribution
   certificate). The push-notification (APNs) `.p8` is a different key and
   won't work. Download the `.p8` (only possible once) and keep it outside the
   repo.
2. In `fastlane/.env` set `ASC_KEY_ID`, `ASC_ISSUER_ID` (above the keys list),
   `ASC_KEY_PATH` (the `.p8`'s absolute path) and `APPLE_TEAM_ID=BU8VZ68HN6`.
   Set `APP_STORE_LOCALE` if the listing's main language isn't `en-US`.
3. `./release.sh verify ios`.

Signing is automatic: xcodebuild creates the distribution certificate and
profile in the team with the API key; there is no certificates repo.

Submitting for review needs the App Store listing complete, so do the
first version's by hand in App Store Connect: description, screenshots,
privacy details, age rating, review contact and a sign-in for Apple's
reviewers. After that, `release ios` submits each update by itself. The
encryption question is answered in `Info.plist`
(`ITSAppUsesNonExemptEncryption`).

**Android**

1. `android/key.properties`, from `android/key.properties.example`, pointing
   at the upload keystore. Without it release builds fall back to the debug
   key and fastlane refuses to build.
2. `PLAY_SERVICE_ACCOUNT_JSON` in `fastlane/.env`: a service account JSON key
   with release access to `tools.prayer.app` in Play Console.
3. `./release.sh verify android`.

The first AAB for a new Play app has to be uploaded by hand in Play Console
(`./release.sh build android`, then upload
`build/app/outputs/bundle/release/app-release.aab`). If an API upload fails
with "Only releases with status draft may be created on draft app", run
`bundle exec fastlane android beta draft:true` and roll the release out in
Play Console.

## Splash screen

`flutter_native_splash` (config in `pubspec.yaml`; regenerate with
`dart run flutter_native_splash:create`) shows the logo on cream, or on navy
when the device is in dark mode, on iOS and Android (including Android 12+).
`lib/components/misc/splash_transition.dart` continues from it and moves the
logo into the title bar.

The logo is the 240px PNG from v3.prayer.tools, upscaled for the splash, with
a light-lettered version generated for dark backgrounds. Replace
`assets/images/prayer-tools-logo*.png` and `assets/splash/*` with proper
artwork when it is available.

## Not included yet

Glossary, update prompt, Firebase Crashlytics, OneSignal push, analytics,
referral/install tracking, account and storage settings, and languages other
than English.

## Feedback

The speech-bubble button beside the settings cog opens a feedback sheet
(`components/feedback/feedback_sheet.dart`). It posts to the "Prayer.Tools
App" project on the go-apps Feedback board, through the public endpoint
the board's web widget uses (`POST https://apps.gospelambition.org/api/v1/feedback`;
`services/feedback_client.dart`). Each item carries the screen's route, the
app version, the device model and OS, and, unless the person switches it off,
a screenshot taken just before the sheet opened. `--dart-define=PT_FEEDBACK_HOST=…`
and `PT_FEEDBACK_PROJECT=…` point a build at another board.
