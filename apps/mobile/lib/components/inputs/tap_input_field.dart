import 'package:material_ui/material_ui.dart';

import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';

/// A field that shows a value and opens a picker when tapped: the time and
/// time zone fields.
class TapInputField extends StatelessWidget {
  const TapInputField({
    super.key,
    required this.label,
    required this.text,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final String text;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          borderRadius: BorderRadius.circular(12),
          child: InputDecorator(
            decoration: InputDecoration(
              labelText: label,
              suffixIcon: Icon(icon),
            ),
            child: HyphenatedText(text, style: AppTypography.bodyMedium),
          ),
        ),
      ),
    );
  }
}
