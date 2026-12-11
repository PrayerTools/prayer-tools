import 'package:mobile_prayer_tools/components/cards/elevated_card.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/campaign_theme.dart';
import '../../theme/app_typography.dart';
import '../misc/app_icon.dart';
import '../misc/hyphenated_text.dart';

/// One prayer time: its campaign, when, which days, and the switch for this
/// phone's reminder, in the campaign's [brand] colour.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.time,
    required this.daysSummary,
    required this.enabled,
    this.campaignName,
    this.brand,
    this.onToggle,
    this.onTap,
  });

  final String? campaignName;

  /// The campaign's brand colour, or null for the app's own.
  final Color? brand;
  final String time;
  final String daysSummary;
  final bool enabled;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => CampaignTheme(
    brand: brand,
    child: Builder(builder: _card),
  );

  Widget _card(BuildContext context) {
    return ElevatedAppCard(
      onTap: onTap,
      padding: AppSpacing.xl,
      // Keep the trailing Switch as its own semantics node so screen readers
      // can toggle it independently of tapping the card to edit.
      mergeSemantics: false,
      child: Row(
        children: [
          // A reminder that's off dims everything but its switch, so the card
          // reads as disabled while the switch stays easy to turn back on.
          Expanded(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: enabled ? 1 : 0.45,
              child: _details(context),
            ),
          ),
          Switch(value: enabled, onChanged: onToggle),
        ],
      ),
    );
  }

  Widget _details(BuildContext context) {
    return Row(
      children: [
        AppIcon(AppIconName.bell, color: context.palette.primary),
        const SizedBox(width: 16),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (campaignName != null)
                HyphenatedText(
                  campaignName!,
                  style: AppTypography.caption.copyWith(
                    color: context.palette.secondary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              HyphenatedText(time, style: AppTypography.titleMedium),
              const SizedBox(height: 2),
              HyphenatedText(daysSummary, style: AppTypography.caption),
            ],
          ),
        ),
      ],
    );
  }
}
