import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// The language the person prays in, chosen once for the whole app
/// (decision D13). Each campaign follows it unless the person picked a
/// language for that campaign. It doesn't translate the app's own text
/// (decision D25).
class PrayerLanguage {
  PrayerLanguage({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _key = 'prayer_language';
  static const String fallback = 'en';

  /// The language code, such as `en` or `fr`.
  final ValueNotifier<String> code = ValueNotifier(fallback);

  /// Loads the saved choice, or [deviceLanguage] the first time.
  Future<void> load({required String deviceLanguage}) async {
    code.value = await _prefs.getString(_key) ?? deviceLanguage;
  }

  Future<void> set(String value) async {
    if (value == code.value) return;
    code.value = value;
    await _prefs.setString(_key, value);
  }
}
