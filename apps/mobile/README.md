# Prayer.Tools mobile app

Flutter app for praying for campaigns on prayer.tools. Its screens, layouts and
components are ported from the DOXA prayer app
(`/Users/nath/Work/GO/DOXA/doxa-prayer-mobile-app`); its look follows
v3.prayer.tools: cream and navy, an orange brand colour, the system font and a
dark theme. See [docs/PLAN.md](docs/PLAN.md) for the plan and decisions.

**There is no server behind the app yet.** Everything runs on bundled sample
data until the data layer is designed (see "Data" below).

## Running

```bash
flutter run            # any device or simulator
flutter test
flutter analyze
```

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

`/debug/skip-onboarding` finishes onboarding with the first two sample
campaigns and opens Home. Debug also has "Reset onboarding".

## Data

- `lib/data/repositories.dart` defines `CampaignRepository` and
  `PrayerContentRepository`; the app reads campaigns and prayer content only
  through them.
- `lib/data/sample/` implements them from real responses recorded from a
  running public server into `assets/sample/api/`: `directory.json` is
  `/v1/directory`, and each `sites/<slug>.json` holds that site's
  `/v1/sites/<slug>`, its content days (`/v1/sites/<slug>/content/<day>`) and
  each campaign's landing and about pages (`/api/view?path=/<campaign>`, the
  website's own view model, which `/v1` doesn't cover yet). Re-record after
  reseeding or an API change, from the repo root, with the sites listed in the
  directory: `bun run scripts/record-mobile-sample.ts [site base host]`.
  Only each site's default language is recorded.
- Every campaign (main, side and past) is its own card, keyed
  `<site>~<campaign>`. Prayer days are numbered by the API; the app maps a
  date to a day from the campaign's start date and cadence.
- `lib/data/memory_cache.dart` keeps loaded values in memory so screens paint
  without a skeleton when the data is already loaded.
- Subscriptions, reminders, saved prayers, prayer history and onboarding state
  are stored on the device, as in DOXA. News signup is shown but sends nothing.

To connect a server, implement the two repository interfaces and assign them
in `repositories.dart`.

## Strings

English only, written in Dart in `lib/strings/app_strings.dart` (started from
DOXA's English strings). Call sites use `AppStrings.of(context).name`.

## Deep links

| Link | Opens |
| --- | --- |
| `/app/<slug>` | Campaign details, or onboarding with the campaign preselected |
| `/<slug>/prayer` and `/<slug>/prayer/<YYYY-MM-DD>` | That campaign's prayer |

They work with the `prayertools://` scheme straight away
(`prayertools:///app/pray-for-tokyo`). `https://prayer.tools/...` links are
set up (Android intent filters with `autoVerify`, iOS
`applinks:prayer.tools`) but open the browser until the server serves:

- `https://prayer.tools/.well-known/apple-app-site-association`, listing
  `BU8VZ68HN6.tools.prayer.app` for `/app/*`, `/*/prayer` and `/*/prayer/*`;
- `https://prayer.tools/.well-known/assetlinks.json`, with package
  `tools.prayer.app` and the release signing certificate's SHA-256
  fingerprint.

iOS builds are signed by team `BU8VZ68HN6` (automatic signing); the App ID
has the Associated Domains capability.

## Releasing to Google Play

`release.sh` wraps fastlane (in `android/`); it finds Ruby and installs the
gems itself:

```bash
./release.sh release                # next build number + upload to internal testing
./release.sh deploy [track]         # upload the current version (default: internal)
./release.sh build [track]          # signed AAB only, no upload
./release.sh bump [build|patch|minor|major]
```

Tracks: `internal`, `alpha` (closed), `beta` (open), `production`. Play
needs a new build number for every upload, so use `release` (or `bump`
first).

One-time setup, all gitignored:

- `android/key.properties`, from `android/key.properties.example`, pointing
  at the upload keystore. Without it release builds fall back to the debug key
  and fastlane refuses to build.
- `android/fastlane/.env` with `PLAY_SERVICE_ACCOUNT_JSON=/path/to/key.json`,
  a service account with release access to `tools.prayer.app` in Play Console.
- The first AAB for a new Play app has to be uploaded by hand in Play
  Console (`./release.sh build`, then upload
  `build/app/outputs/bundle/release/app-release.aab`). If an API upload fails
  with "Only releases with status draft may be created on draft app", use
  `cd android && bundle exec fastlane deploy draft:true` and roll the release out in Play Console.

Internal, alpha and beta builds keep the Gallery and Debug screens; only
`track:production` builds with `--dart-define=APP_ENV=production`, which
removes them (`lib/build_env.dart`).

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
referral/install tracking, feedback form, account and storage settings, and
languages other than English.
