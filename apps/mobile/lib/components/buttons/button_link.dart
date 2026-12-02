import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';

class ButtonLink extends StatelessWidget {
  const ButtonLink({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return MergeSemantics(
      child: Semantics(link: true, button: true, child: _build(context)),
    );
  }

  Widget _build(BuildContext context) {
    return InkWell(
      onTap: onPressed,
      borderRadius: BorderRadius.circular(4),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
        child: HyphenatedText(
          label,
          style: AppTypography.bodyMedium.copyWith(
            color: context.palette.secondary,
            decoration: TextDecoration.underline,
            decorationColor: context.palette.secondary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
    );
  }
}
