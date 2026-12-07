import 'package:material_ui/material_ui.dart';

import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';
import 'tappable_row.dart';

class CheckboxField extends StatelessWidget {
  const CheckboxField({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final bool value;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return TappableRow(
      onTap: () => onChanged(!value),
      children: [
        Checkbox(
          value: value,
          onChanged: (v) => onChanged(v ?? false),
          materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        const SizedBox(width: 8),
        Expanded(child: HyphenatedText(label, style: AppTypography.bodyMedium)),
      ],
    );
  }
}
