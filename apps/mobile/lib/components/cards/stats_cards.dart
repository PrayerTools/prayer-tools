import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/campaign_stats.dart';
import '../../services/campaign_format.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import 'flat_card.dart';

/// A campaign's numbers as the website's `StatsGrid` shows them, two across:
/// people, prayer times, prayers and time, following the site's settings for
/// the people count and "praying now". Once it has ended, the time its
/// prayer times committed to takes the place of the time prayed, and nobody
/// is praying now.
class StatsGrid extends StatelessWidget {
  const StatsGrid({super.key, required this.campaign, required this.stats});

  final Campaign campaign;
  final CampaignStats stats;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final committed = stats.minutesCommitted;
    final tiles = [
      if (campaign.showPeopleCount) ...[
        (l.statsPeople, countLabel(stats.progress?.people ?? 0, l)),
        if (stats.signedUp case final n?)
          (l.statsSignedUpTotal, countLabel(n, l)),
      ],
      (l.statsCommitments, countLabel(stats.commitments, l)),
      (l.statsPrayers, countLabel(stats.prayers, l)),
      committed != null
          ? (l.statsTimeCommitted, l.prayedTime(committed))
          : (l.statsMinutes, l.prayedTime(stats.prayerMinutes)),
      if (stats.groupPrayers > 0)
        (l.statsGroupPrayers, countLabel(stats.groupPrayers, l)),
      if (committed == null && campaign.showPrayingNow)
        (l.statsPrayingNow, countLabel(stats.prayingNow, l)),
    ];
    // One across once large text would squeeze two.
    final across = MediaQuery.textScalerOf(context).scale(1) > 1.6 ? 1 : 2;
    return Column(
      spacing: AppSpacing.md,
      children: [
        for (var i = 0; i < tiles.length; i += across)
          // Both tiles of a row as tall as the taller one.
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              spacing: AppSpacing.md,
              children: [
                for (var j = i; j < i + across; j++)
                  Expanded(
                    child: j < tiles.length
                        ? _tile(tiles[j])
                        : const SizedBox.shrink(),
                  ),
              ],
            ),
          ),
      ],
    );
  }

  // Plain [Text]: hyphenated text can't say how tall it will be, which the
  // row asks.
  Widget _tile((String, String) tile) => FlatCard(
    padding: const EdgeInsets.all(AppSpacing.lg),
    child: MergeSemantics(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xs,
        children: [
          Text(tile.$1, style: AppTypography.caption),
          Text(tile.$2, style: AppTypography.titleLarge),
        ],
      ),
    ),
  );
}
