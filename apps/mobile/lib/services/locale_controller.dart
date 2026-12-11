import 'package:cupertino_ui/cupertino_ui.dart'
    show GlobalCupertinoLocalizations;
import 'package:flutter_localizations/flutter_localizations.dart'
    show GlobalWidgetsLocalizations;
import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../models/campaign.dart' show CampaignLanguage;
import '../strings/app_strings.dart';
import 'hyphenation_service.dart';

/// The language the app's own text falls back to.
const Locale defaultLocale = Locale('en');

/// Every language the app's own text is translated into: the website's
/// interface languages (`UI_LANGUAGES` in packages/shared/src/languages.ts),
/// as `lib/l10n/` holds them.
const List<Locale> appLocales = AppStrings.supportedLocales;

/// The languages of [appLocales] as the server writes them, each by its own
/// name (`LANGUAGES` in packages/shared/src/languages.ts), so the language
/// setting offers all of them even when no listed campaign does.
const List<CampaignLanguage> appLanguages = [
  CampaignLanguage(code: 'en', name: 'English'),
  CampaignLanguage(code: 'es', name: 'Español'),
  CampaignLanguage(code: 'fr', name: 'Français'),
  CampaignLanguage(code: 'pt', name: 'Português'),
  CampaignLanguage(code: 'de', name: 'Deutsch'),
  CampaignLanguage(code: 'it', name: 'Italiano'),
  CampaignLanguage(code: 'nl', name: 'Nederlands'),
  CampaignLanguage(code: 'ro', name: 'Română'),
  CampaignLanguage(code: 'ru', name: 'Русский'),
  CampaignLanguage(code: 'uk', name: 'Українська'),
  CampaignLanguage(code: 'tr', name: 'Türkçe'),
  CampaignLanguage(code: 'ar', name: 'العربية'),
  CampaignLanguage(code: 'ur', name: 'اردو'),
  CampaignLanguage(code: 'hi', name: 'हिन्दी'),
  CampaignLanguage(code: 'ne', name: 'नेपाली'),
  CampaignLanguage(code: 'ta', name: 'தமிழ்'),
  CampaignLanguage(code: 'te', name: 'తెలుగు'),
  CampaignLanguage(code: 'kn', name: 'ಕನ್ನಡ'),
  CampaignLanguage(code: 'id', name: 'Bahasa Indonesia'),
  CampaignLanguage(code: 'wo', name: 'Wolof'),
  CampaignLanguage(code: 'zh-hans', name: '简体中文'),
  CampaignLanguage(code: 'zh-hant', name: '繁體中文'),
  CampaignLanguage(code: 'ko', name: '한국어'),
  CampaignLanguage(code: 'vi', name: 'Tiếng Việt'),
  CampaignLanguage(code: 'az', name: 'Azərbaycan'),
  CampaignLanguage(code: 'th', name: 'ไทย'),
];

/// The locale the app's text is shown in. It follows the person's one
/// language setting (`app.language`, which also picks the prayers' language
/// — decided 2026-12-10): that language when the app is translated into it,
/// otherwise English.
final ValueNotifier<Locale> localeController = ValueNotifier<Locale>(
  defaultLocale,
);

/// The app's text locale for language [code], as the server writes it
/// (`fr`, `zh-hant`): its own when the app is translated into it, else
/// English.
Locale uiLocaleFor(String code) {
  final parts = code.toLowerCase().split('-');
  final Locale wanted = switch (parts) {
    ['zh', 'hant', ...] => const Locale.fromSubtags(
      languageCode: 'zh',
      scriptCode: 'Hant',
    ),
    // Simplified is the Chinese the app's `zh` is written in.
    ['zh', ...] => const Locale('zh'),
    [final language, ...] => Locale(language),
    _ => defaultLocale,
  };
  return appLocales.contains(wanted) ? wanted : defaultLocale;
}

/// Shows the app's text in language [code], loading its hyphenation
/// patterns before any text is laid out.
Future<void> loadLocale(String code) async {
  final locale = uiLocaleFor(code);
  await preloadHyphenator(locale);
  localeController.value = locale;
}

/// The app's text where there is no [BuildContext] to look it up, such as
/// the reminder notifications scheduled in the background.
AppStrings currentStrings() => lookupAppStrings(localeController.value);

/// Material's and Cupertino's own text (date pickers, back buttons) for the
/// app's languages, falling back to English for one Flutter doesn't
/// translate (Wolof), so every screen still has them.
const List<LocalizationsDelegate<dynamic>> appLocalizationsDelegates = [
  AppStrings.delegate,
  _FallbackDelegate(GlobalMaterialLocalizations.delegate),
  _FallbackDelegate(GlobalCupertinoLocalizations.delegate),
  GlobalWidgetsLocalizations.delegate,
];

class _FallbackDelegate<T> extends LocalizationsDelegate<T> {
  const _FallbackDelegate(this._inner);

  final LocalizationsDelegate<T> _inner;

  @override
  bool isSupported(Locale locale) => true;

  @override
  Future<T> load(Locale locale) =>
      _inner.load(_inner.isSupported(locale) ? locale : defaultLocale);

  @override
  bool shouldReload(_FallbackDelegate<T> old) => false;

  // The inner delegate's type, not T: in a list of
  // LocalizationsDelegate<dynamic> T is inferred as dynamic, and Flutter
  // finds MaterialLocalizations by this type.
  @override
  Type get type => _inner.type;
}

/// The locale to format dates in for the app's text locale [name] (`fr`,
/// `zh_Hant`): its own where the intl package has its formats, else English
/// (Wolof has none).
String dateLocaleOf(String name) =>
    intl.DateFormat.localeExists(name) ? name : defaultLocale.languageCode;
