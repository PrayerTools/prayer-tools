import 'package:material_ui/material_ui.dart';

import 'hyphenation_service.dart';

/// The app is English-only for now; strings live in `lib/strings/`. The
/// controller stays so the hyphenation and content code that reads the
/// current language keeps one place to ask.
class AppLanguage {
  const AppLanguage({
    required this.locale,
    required this.nativeName,
    required this.flagCode,
  });

  final Locale locale;
  final String nativeName;
  final String flagCode;
}

const List<AppLanguage> appLanguages = <AppLanguage>[
  AppLanguage(locale: Locale('en'), nativeName: 'English', flagCode: 'GBR'),
];

const Locale defaultLocale = Locale('en');

final ValueNotifier<Locale> localeController = ValueNotifier<Locale>(
  defaultLocale,
);

/// Loads the hyphenation patterns before any text is laid out.
Future<void> loadLocale() async {
  await preloadHyphenator(defaultLocale);
  localeController.value = defaultLocale;
}

Future<void> setLocale(Locale locale) => loadLocale();
