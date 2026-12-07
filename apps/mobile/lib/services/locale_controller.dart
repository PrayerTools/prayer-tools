import 'package:material_ui/material_ui.dart';

import 'hyphenation_service.dart';

/// The app is English-only for now; strings live in `lib/strings/`. The
/// controller stays so the hyphenation and content code that reads the
/// current language keeps one place to ask.
const Locale defaultLocale = Locale('en');

/// Every language the app is offered in.
const List<Locale> appLocales = <Locale>[defaultLocale];

final ValueNotifier<Locale> localeController = ValueNotifier<Locale>(
  defaultLocale,
);

/// Loads the hyphenation patterns before any text is laid out.
Future<void> loadLocale() async {
  await preloadHyphenator(defaultLocale);
  localeController.value = defaultLocale;
}
