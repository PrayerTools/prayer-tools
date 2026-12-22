import 'package:material_ui/material_ui.dart';

import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';
import 'tappable_row.dart';

class ToggleField extends StatelessWidget {
  const ToggleField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.subtitle,
  });

  final String label;
  final String? subtitle;
  final bool value;

  /// Null disables the switch.
  final ValueChanged<bool>? onChanged;

  @override
  Widget build(BuildContext context) {
    return TappableRow(
      onTap: onChanged == null ? null : () => onChanged!(!value),
      verticalPadding: 8,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HyphenatedText(label, style: AppTypography.bodyLarge),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                HyphenatedText(subtitle!, style: AppTypography.caption),
              ],
            ],
          ),
        ),
        Switch(value: value, onChanged: onChanged),
      ],
    );
  }
}
