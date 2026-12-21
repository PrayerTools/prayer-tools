import 'package:mobile_prayer_tools/components/cards/elevated_card.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/campaign_theme.dart';
import '../../theme/app_typography.dart';
import '../../strings/app_strings.dart';
import '../misc/app_icon.dart';
import '../misc/hyphenated_text.dart';

/// One prayer time: its campaign, when, which days, and a button that pauses
/// it or starts it again, in the campaign's [brand] colour.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.time,
    required this.daysSummary,
    required this.paused,
    this.campaignName,
    this.brand,
    this.onPausedChanged,
    this.onTap,
  });

  final String? campaignName;

  /// The campaign's brand colour, or null for the app's own.
  final Color? brand;
  final String time;
  final String daysSummary;
  final bool paused;

  /// Called with true to pause the prayer time, false to resume it.
  final ValueChanged<bool>? onPausedChanged;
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
      // Keep the trailing button as its own semantics node so screen readers
      // can press it independently of tapping the card to edit.
      mergeSemantics: false,
      child: Row(
        children: [
          // A paused time dims everything but its button, so the card reads
          // as paused while the button stays easy to press again.
          Expanded(
            child: AnimatedOpacity(
              duration: const Duration(milliseconds: 150),
              opacity: paused ? 0.45 : 1,
              child: _details(context),
            ),
          ),
          _pauseButton(context),
        ],
      ),
    );
  }

  Widget _pauseButton(BuildContext context) {
    final l = AppStrings.of(context);
    final onChanged = onPausedChanged;
    final p = context.palette;
    // Filled in the campaign's colour with its readable "on" colour (white
    // on every brand in light mode), not Material's tonal colours, which
    // don't follow the campaign palette and left the icon dark on dark.
    return IconButton.filled(
      style: IconButton.styleFrom(
        backgroundColor: p.primary,
        foregroundColor: p.onPrimary,
      ),
      tooltip: paused ? l.resumePrayerTime : l.pausePrayerTime,
      icon: Icon(paused ? Icons.play_arrow_rounded : Icons.pause_rounded),
      onPressed: onChanged == null ? null : () => onChanged(!paused),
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
