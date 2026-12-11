import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A choice among an enum's [values], kept on this phone under [key] and
/// listened to like any [ValueNotifier]. Starts at [fallback] until [load]
/// reads the saved choice.
class EnumPreference<T extends Enum> extends ValueNotifier<T> {
  EnumPreference(this.key, this.values, this.fallback) : super(fallback);

  final String key;
  final List<T> values;
  final T fallback;

  Future<void> load() async {
    final stored = (await SharedPreferences.getInstance()).getString(key);
    value = values.firstWhere((v) => v.name == stored, orElse: () => fallback);
  }

  Future<void> set(T choice) async {
    value = choice;
    await (await SharedPreferences.getInstance()).setString(key, choice.name);
  }
}
