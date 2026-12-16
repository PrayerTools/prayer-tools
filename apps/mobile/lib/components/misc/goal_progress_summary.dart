import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../services/campaign_format.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'hyphenated_text.dart';

/// How far a campaign is towards its goal, as the website's `GoalProgress`
/// shows it: what has been reached ("37 of 100 people committed to pray")
/// over the bar, and the people count under it when the goal counts
/// something else.
///
/// [compact] is the campaigns list's: smaller text from the start edge, over
/// a thinner bar, in the campaign's colour once there is progress and muted
/// until then, like the card's other lines.
class GoalProgressSummary extends StatelessWidget {
  const GoalProgressSummary({
    super.key,
    required this.campaign,
    this.compact = false,
  });

  final Campaign campaign;
  final bool compact;

  /// Whether there is anything to show: a goal that counts people is hidden
  /// whole when the site hides its people count.
  static bool hasContent(Campaign c) =>
      c.progress != null && (c.progress!.goal != 'people' || c.showPeopleCount);

  @override
  Widget build(BuildContext context) {
    final progress = campaign.progress;
    if (progress == null || !hasContent(campaign)) {
      return const SizedBox.shrink();
    }
    final l = AppStrings.of(context);
    final muted = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.6);
    final align = compact ? TextAlign.start : TextAlign.center;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? AppSpacing.xs : AppSpacing.sm,
      children: [
        HyphenatedText(
          goalProgressLabel(progress, campaign.state, l),
          textAlign: align,
          style: (compact ? AppTypography.caption : AppTypography.bodyMedium)
              .copyWith(
                fontWeight: FontWeight.w600,
                color: !compact
                    ? null
                    : progress.value > 0
                    ? context.palette.secondary
                    : muted,
              ),
        ),
        if (campaign.shownPercent case final percent?)
          // The line above already says it.
          ExcludeSemantics(
            child: _GoalBar(percent: percent, height: compact ? 6 : 12),
          ),
        if (progress.goal != 'people' && campaign.showPeopleCount)
          HyphenatedText(
            peopleProgressLabel(progress.people, campaign.state, l),
            textAlign: align,
            style: compact
                ? AppTypography.caption.copyWith(color: muted)
                : AppTypography.bodySmall,
          ),
      ],
    );
  }
}

/// The bar itself, rounded at both ends as the website's is.
class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.percent, required this.height});

  final int percent;
  final double height;

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.circular(height);
    return LinearProgressIndicator(
      value: (percent / 100).clamp(0, 1).toDouble(),
      minHeight: height,
      borderRadius: radius,
      backgroundColor: context.palette.border,
      valueColor: AlwaysStoppedAnimation<Color>(context.palette.secondary),
    );
  }
}
