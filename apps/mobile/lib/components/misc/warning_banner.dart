import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import 'hyphenated_text.dart';

/// A warning-coloured box explaining a problem, with a button that fixes it,
/// such as reminders that can't fire because a permission is off.
class WarningBanner extends StatelessWidget {
  const WarningBanner({
    super.key,
    required this.icon,
    required this.message,
    required this.actionLabel,
    required this.onAction,
  });

  final IconData icon;
  final String message;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final warning = context.palette.warning;
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: warning),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(icon, color: warning),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: HyphenatedText(
                    message,
                    style: AppTypography.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ActionButton.fullWidth(
              label: actionLabel,
              color: ActionButtonColor.secondary,
              onPressed: onAction,
            ),
          ],
        ),
      ),
    );
  }
}
