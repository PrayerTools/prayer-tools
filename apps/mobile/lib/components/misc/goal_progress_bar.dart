import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';

/// How far a campaign is towards its goal, with [label] ("42% of goal").
///
/// [compact] is the list card's thin bar with the label beside it; otherwise
/// the bar is thicker with the label under it.
class GoalProgressBar extends StatelessWidget {
  const GoalProgressBar({
    super.key,
    required this.percent,
    required this.label,
    this.compact = false,
  });

  final int percent;
  final String label;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final bar = ClipRRect(
      borderRadius: BorderRadius.circular(999),
      child: LinearProgressIndicator(
        value: (percent / 100).clamp(0, 1).toDouble(),
        minHeight: compact ? 6 : AppTypography.md,
        backgroundColor: context.palette.surfaceMuted,
        valueColor: AlwaysStoppedAnimation<Color>(context.palette.secondary),
      ),
    );
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: compact
            ? Row(
                spacing: AppSpacing.md,
                children: [
                  Expanded(child: bar),
                  Text(label, style: AppTypography.caption),
                ],
              )
            : Column(
                spacing: AppSpacing.xs,
                children: [
                  bar,
                  Text(label, style: AppTypography.bodySmall),
                ],
              ),
      ),
    );
  }
}
