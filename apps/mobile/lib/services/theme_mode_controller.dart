import 'package:material_ui/material_ui.dart';

import '../strings/app_strings.dart';
import 'enum_preference.dart';

/// System, Light or Dark, as chosen in Settings. Defaults to following the
/// device, as v3.prayer.tools does.
final EnumPreference<ThemeMode> themeModeController = EnumPreference(
  'theme_mode',
  ThemeMode.values,
  ThemeMode.system,
);

Future<void> loadThemeMode() => themeModeController.load();

Future<void> setThemeMode(ThemeMode mode) => themeModeController.set(mode);

String themeModeLabel(AppStrings l, ThemeMode mode) => switch (mode) {
  ThemeMode.system => l.themeSystem,
  ThemeMode.light => l.themeLight,
  ThemeMode.dark => l.themeDark,
};
