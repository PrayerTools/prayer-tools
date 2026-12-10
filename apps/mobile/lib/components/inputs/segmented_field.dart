import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';

/// One choice of a [SegmentedField].
class SegmentedOption<T> {
  const SegmentedOption({required this.value, required this.label, this.icon});

  final T value;
  final String label;
  final IconData? icon;
}

/// A single choice among a few, as a segmented control in the app's colours.
class SegmentedField<T> extends StatelessWidget {
  const SegmentedField({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
  });

  final List<SegmentedOption<T>> options;
  final T value;
  final ValueChanged<T> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return SegmentedButton<T>(
      showSelectedIcon: false,
      segments: [
        for (final o in options)
          ButtonSegment<T>(
            value: o.value,
            label: Text(o.label),
            icon: o.icon == null ? null : Icon(o.icon, size: 18),
          ),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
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
    );
  }
}
