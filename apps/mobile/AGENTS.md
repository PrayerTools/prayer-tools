# AGENTS.md: apps/mobile

The Flutter app (Dart). The repo-root AGENTS.md still applies. This file adds the code style for the app. `README.md` covers running, theming, the Gallery and the data layer.

## Keep it DRY

Every rule, value and widget lives in one place.

- **Search before you write.** Look in `components/`, `services/`, `models/` and `theme/` for an existing widget, helper or model before adding a new one. If what you need is close, extend what's there. Don't add a near copy.
- **Share at the second copy, not the third.** When you write something a second time, pull it out. This applies to a widget, a parsing step, a formatting rule or a magic number. Put shared widgets in `components/misc/` (or the matching `components/` folder), pure helpers in `services/`, and colours and spacing in `theme/`.
- **Give a variant a parameter, not a copy.** When two widgets differ only in size, layout or wording, make one widget with a parameter. `GoalProgressSummary(compact: true)` serves both the list card and the details page.
- **Parse each piece of JSON once.** A field from the API is read in one model constructor, and every screen reads that model. Don't parse the same object into two fields.
- **Keep one source for each domain rule.** If several screens depend on a rule, such as when a campaign's day 1 is or how its run is labelled, the rule lives in one function, and every screen calls it. `campaignWhenLabel` and `campaignRunLabel` are an example.
- **Wrap each risky call in one helper.** Platform calls that can throw or fail, such as opening a URL, go through one guarded helper (`openExternal`). Don't repeat `launchUrl(Uri.parse(...))` at each call site.
- **Delete dead code.** Remove a widget or helper when its last use goes, in the same change.

Don't over-apply DRY. Two pieces of code that only look alike but answer different questions should stay separate. Share code that has to change together.

## Object-oriented design: abilities, not family trees

Model what a class **can do** ("class A has ability X"), not what it **is a kind of**. Prefer composition, interfaces and mixins to inheritance chains.

**Default to composition.** A widget builds the widgets it needs. A service takes its collaborators in its constructor. Use these to share code:

| Need | Use | Example in this app |
|---|---|---|
| A role several classes fill, with different implementations | `abstract interface class` + `implements` | `CampaignRepository`, `PrayerContentRepository` and `AccountRepository` (`data/repositories.dart`), implemented by the API repositories and the sample ones. `SheetDrag` (`components/nav/sheet_page.dart`) |
| One piece of behaviour added to classes that already have a parent | `mixin`, restricted with `on` | `SheetPullPhysics on ScrollPhysics`, added with `with` in `SheetScrollPhysics` |
| A convenience on a type you don't own | `extension` | `AppPaletteContext on BuildContext` → `context.palette` |
| Shared look or behaviour between widgets | A small widget that the others use | `StatusPill`, `ErrorRetryView`, `GoalProgressSummary` |
| A pure calculation | A top-level function in `services/` | `campaignRunLabel`, `onColorFor` |

**Rules for inheritance:**

- **Extend a class only to plug into a framework.** Subclassing is fine where Flutter expects it: `StatelessWidget`, `StatefulWidget`/`State`, `CustomPainter`, `ScrollPhysics`, `RenderProxyBox`, `ChangeNotifier`, `Page`. Don't build your own base classes for app code.
- **Keep the chain to one level.** Below the framework class there is one level of app code: no `BaseCard → ElevatedCard → CampaignCard`. If you need a second level, the shared part probably belongs in a mixin, an interface or a widget to compose.
- **Mixins add one ability each.** Name a mixin after what it lets a class do (`SheetPullPhysics`), restrict it with `on` to the types it works with, and keep it small. If a mixin needs a lot of state from its host, make it a separate object that the host holds.
- **Use interfaces at the borders.** Data sources, platform services and anything a test swaps out sit behind an `abstract interface class`. Screens and widgets depend on the interface, never on the sample or API implementation.
- **Use `implements` when you swap, `extends` when you plug in.** `implements` means "fills this role". `extends` means "is a framework hook". If you want `extends` only to reuse code, that's a sign to compose instead.

## Forms

Every form shows what is missing the same way. Keep its send button on (off only while something loads or sends), wrap each field that can be wrong in a `CheckedField` (`components/forms/checked_field.dart`) inside a `Form`, and check before sending: `checkForm()` from `SendsForm`, or `checkFields()` without it. That marks the fields in red and scrolls to the first. Don't grey the button out until the form is complete; it doesn't say what is left to do. Label every required field with `requiredLabel()` (`strings/composed_strings.dart`), which adds a *; optional ones carry no mark.

## Text and icons on colour

Text or an icon put on a coloured background has to meet WCAG AA in light and dark mode, for every campaign brand colour: 4.5:1 for text (3:1 for large text), 3:1 for an icon that is a control's only label. Take colours from the palette (`context.palette`, whose brand colours `withBrand` already adjusts), pick a foreground for a fill with `onColorFor`, and darken or lighten one that falls short with `readableOn`. Don't use Material's derived colours (`filledTonal`, `secondaryContainer`): they don't follow the campaign palette. Add every component that puts text or an icon on a colour to `test/contrast_test.dart`, which checks it against a range of brands.

## Before you finish

- `flutter analyze` reports no issues and `flutter test` passes. Run both from `apps/mobile`.
- No new private widget repeats one that already exists somewhere else in `lib/`.
- No new class hierarchy is deeper than one level below a Flutter class.
