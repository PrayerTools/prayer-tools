import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import 'hyphenated_text.dart';

class PeopleDetailsView extends StatelessWidget {
  const PeopleDetailsView({super.key, required this.text, required this.icon});

  final String text;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: AppSpacing.xs,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        Icon(
          icon,
          size: AppTypography.caption.fontSize,
          color: context.palette.text.withValues(alpha: 0.5),
        ),
        HyphenatedText(
          text,
          style: AppTypography.caption.copyWith(
            color: context.palette.text.withValues(alpha: 0.5),
          ),
        ),
      ],
    );
  }
}
