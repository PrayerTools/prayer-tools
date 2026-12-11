import 'package:material_ui/material_ui.dart';

import '../../services/theme_mode_controller.dart';
import '../../strings/app_strings.dart';
import 'segmented_field.dart';

/// System / Light / Dark, as a segmented control. Writes the choice through
/// [setThemeMode], so it persists and the whole app follows.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeController,
      builder: (context, mode, _) => SegmentedField<ThemeMode>(
        options: [
          for (final m in ThemeMode.values)
            SegmentedOption(
              value: m,
              label: themeModeLabel(AppStrings.of(context), m),
              icon: switch (m) {
                ThemeMode.system => Icons.brightness_auto_outlined,
                ThemeMode.light => Icons.light_mode_outlined,
                ThemeMode.dark => Icons.dark_mode_outlined,
              },
            ),
        ],
        value: mode,
        onChanged: setThemeMode,
      ),
    );
  }
}
