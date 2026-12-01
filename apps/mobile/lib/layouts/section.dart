import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../components/misc/hyphenated_text.dart';
import '../components/misc/titles.dart';
import '../theme/app_palette.dart';
import '../theme/app_typography.dart';

class Section extends StatelessWidget {
  const Section({
    super.key,
    required this.title,
    required this.child,
    this.description,
  });

  final String title;
  final String? description;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.lg,
        children: [
          H2(title),
          if (description != null) ...[
            HyphenatedText(
              description!,
              style: AppTypography.caption.copyWith(
                color: context.palette.text.withValues(alpha: 0.7),
              ),
            ),
          ],
          child,
          const Divider(height: 1),
        ],
      ),
    );
  }
}
