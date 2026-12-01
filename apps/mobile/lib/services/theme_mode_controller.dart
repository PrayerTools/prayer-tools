import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

const String _prefsKey = 'theme_mode';

/// System, Light or Dark, as chosen in Settings. Defaults to following the
/// device, as v3.prayer.tools does.
final ValueNotifier<ThemeMode> themeModeController = ValueNotifier<ThemeMode>(
  ThemeMode.system,
);

Future<void> loadThemeMode() async {
  final prefs = await SharedPreferences.getInstance();
  final stored = prefs.getString(_prefsKey);
  themeModeController.value = ThemeMode.values.firstWhere(
    (m) => m.name == stored,
    orElse: () => ThemeMode.system,
  );
}

Future<void> setThemeMode(ThemeMode mode) async {
  themeModeController.value = mode;
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(_prefsKey, mode.name);
}

String themeModeLabel(ThemeMode mode) => switch (mode) {
  ThemeMode.system => 'System',
  ThemeMode.light => 'Light',
  ThemeMode.dark => 'Dark',
};
