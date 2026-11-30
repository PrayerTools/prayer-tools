# Plan: port DOXA's structure to Prayer.Tools, styled like the site

Source app: `/Users/nath/Work/GO/DOXA/doxa-prayer-mobile-app` (v2.2.4).

The app reuses DOXA's screens, layouts and components, but looks like
v3.prayer.tools: cream `#fffaf5` / navy `#202833` / orange `#f58220`, the
system font, a navy dark theme, and per-campaign brand colours. The data layer
is left out for now: screens run on sample data behind repository interfaces.

**One rule throughout:** outside `lib/theme/`, no ported file may use an
`AppColors.*` constant, a `Color(0x…)` value, or a text style with a colour
baked in. Every colour comes from `Theme.of(context)` or the `context.palette`
shortcut. A grep check at the end of each phase enforces this.

## Decisions

- Tabs: Home, Pray, Campaigns (DOXA's people-groups/search tab becomes Campaigns).
- Theme: follows the device by default; System / Light / Dark in Settings.
- Campaign screens take on the campaign's brand colour, falling back to orange.
- Gallery and Debug icons side by side in the top nav, debug builds only; their
  routes don't exist in release builds.
- Strings are English, written in code (no ARB files).
- Bundle ID `tools.prayer.app`; app name "Prayer.Tools".
- Production host `prayer.tools`; custom scheme `prayertools://`.
- Kept: onboarding wizard (device-only), local reminder notifications,
  hyphenation, deep links, splash screen (iOS + Android).
- Left out for now: map, glossary, update prompt, Firebase Crashlytics,
  OneSignal, flavors, referrals, analytics, feedback, news signup backend,
  account and storage settings.

## Phase 0: Setup
1. `git init` and commit the Flutter template as it is.
2. Bundle ID `tools.prayer.app` (Android namespace/applicationId and
   `MainActivity` package; iOS `PRODUCT_BUNDLE_IDENTIFIER`); display name
   "Prayer.Tools".
3. Check `material_ui` against DOXA's `package:flutter/material.dart` code and
   that dependencies resolve on Dart `^3.14`.
4. Add dependencies: `go_router`, `shared_preferences`, `flutter_svg`,
   `flutter_local_notifications`, `timezone`, `flutter_timezone`,
   `app_settings`, `url_launcher`, `share_plus`, `qr_flutter`,
   `cached_network_image`, `flutter_cache_manager`, `intl`,
   `package_info_plus`, `flutter_native_splash` (dev).
5. Copy `third_party/hyphenatorx`.
6. Copy the icons still in use; site logo as a placeholder.

## Phase 1: Theme
1. `lib/theme/app_palette.dart`: a `ThemeExtension` with light and dark
   values (background, surfaces, text levels, border, brand, on-brand, link,
   warning).
2. `app_typography.dart`: DOXA's scale, system font, no colours.
3. Port `app_spacing.dart` and `layouts/design_scale.dart`.
4. `ThemeModeController` (System / Light / Dark, saved in prefs).
5. `CampaignTheme`: re-themes a subtree from a campaign's brand colour, with
   contrast correction in both modes.

## Phase 2: Components and Gallery
1. Port `layouts/` and `components/` (misc, buttons, cards, nav, inputs,
   prayer_content, reminders, campaigns list), converting colours.
2. Leave out map components, `glossary_text`, `update_gate`, `feedback_form`,
   background image.
3. Port `gallery_screen.dart` with a header to switch System / Light / Dark and
   orange vs each sample campaign colour.

## Phase 3: Sample data layer
1. `Campaign` model replacing `PeopleGroup`; prayer content models kept.
2. `CampaignRepository` and `PrayerContentRepository` interfaces with
   `Sample…` implementations reading `assets/sample/` (4 campaigns, ~7 days of
   content, small artificial delay).
3. Device-only controllers: subscribed campaigns, pray override, prayer
   history, saved prayers, wizard + wizard completion, reminders.

## Phase 4: Shell, router and screens
1. App shell and router: Home / Pray / Campaigns, swipeable, double-back to
   exit; Gallery + Debug icons in debug builds.
2. Screens: Home, Pray (calendar sheet, saved prayers, thank-you dialog),
   Campaigns, Campaign details, Campaign prayer.
3. Settings: Theme, Reminders, notification permission.
4. Debug: reset onboarding, reset sample state, test reminder, theme switch,
   app version.

## Phase 5: Onboarding
All DOXA wizard steps with campaigns (news signup shown, saves nothing);
"new users go to the wizard first" redirect.

## Phase 6: Local reminders
Port reminder scheduling and permission checks; Android manifest permissions,
boot receivers and desugaring; iOS permission setup; tapping a reminder opens
the Pray tab on that campaign.

## Phase 7: Deep links
`/app/:slug` and `/:slug/prayer[/:date]` routes, `prayertools://` scheme,
Android intent filters for `https://prayer.tools`, iOS `applinks:prayer.tools`.
README documents the `apple-app-site-association` / `assetlinks.json` files the
server must serve.

## Phase 8: Splash screen
`flutter_native_splash` on iOS + Android (cream light / navy dark, logo);
port `splash_transition.dart`.

## Phase 9: Wrap-up
`flutter analyze` clean, colour-rule grep, widget smoke tests (light, dark,
campaign colour), README.

## Status (2026-11-30)

All phases implemented. Checked on the iOS simulator (iPhone 18 Pro) and a
Pixel 6 (Android 17), light and dark. Differences from the plan:

- `material_ui` turned out to be compatible: go_router 18 already imports it,
  so routes keep their plain builders.
- Strings live in `lib/strings/app_strings.dart`, generated from DOXA's English
  strings; call sites use `AppStrings.of(context)` as they used DOXA's lookup.
- Buttons are sentence case (DOXA's were all caps), as the site's are.
- The Home map button became "Browse campaigns".
- Debug adds "Skip onboarding with sample campaigns" and the link
  `prayertools:///debug/skip-onboarding`; Gallery and Debug open before
  onboarding is done (debug builds only).
- Android compiles against SDK 37 (required by flutter_local_notifications 23).

## Needed from the user
- Logo: transparent PNG/SVG that reads on cream and navy (or light + dark
  versions).
- Later, for https deep links: Apple team ID and Android signing fingerprint.
- App icon (template icon stays until then).
