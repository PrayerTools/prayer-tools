import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';
import 'field_error_text.dart';
import 'tappable_row.dart';

class CheckboxField extends StatelessWidget {
  const CheckboxField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.errorText,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  /// What is wrong, under the label, with the box in red.
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return TappableRow(
      onTap: () => onChanged(!value),
      children: [
        Checkbox(
          value: value,
          // The theme's own outline would win over `isError`.
          side: errorText == null
              ? null
              : BorderSide(color: context.palette.danger, width: 2),
          onChanged: (v) => onChanged(v ?? false),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        const SizedBox(width: 8),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HyphenatedText(label, style: AppTypography.bodyMedium),
              if (errorText case final message?) FieldErrorText(message),
            ],
          ),
        ),
      ],
    );
  }
}
