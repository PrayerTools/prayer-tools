import 'package:material_ui/material_ui.dart';

import '../../services/theme_mode_controller.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';

/// System / Light / Dark, as a segmented control. Writes the choice through
/// [setThemeMode], so it persists and the whole app follows.
class ThemeModeSelector extends StatelessWidget {
  const ThemeModeSelector({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: themeModeController,
      builder: (context, mode, _) => SegmentedButton<ThemeMode>(
        showSelectedIcon: false,
        segments: [
          for (final m in ThemeMode.values)
            ButtonSegment<ThemeMode>(
              value: m,
              label: Text(themeModeLabel(m)),
              icon: Icon(switch (m) {
                ThemeMode.system => Icons.brightness_auto_outlined,
                ThemeMode.light => Icons.light_mode_outlined,
                ThemeMode.dark => Icons.dark_mode_outlined,
              }, size: 18),
            ),
        ],
        selected: {mode},
        onSelectionChanged: (s) => setThemeMode(s.first),
        style: ButtonStyle(
          textStyle: WidgetStateProperty.all(AppTypography.bodySmall),
          side: WidgetStateProperty.all(BorderSide(color: p.border)),
          backgroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.primary : p.surface,
          ),
          foregroundColor: WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? p.onPrimary : p.text,
          ),
        ),
      ),
    );
  }
}
