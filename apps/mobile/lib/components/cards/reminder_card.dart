import 'package:mobile_prayer_tools/components/cards/elevated_card.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../misc/app_icon.dart';
import '../misc/hyphenated_text.dart';

class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.time,
    required this.daysSummary,
    required this.enabled,
    this.campaignName,
    this.onToggle,
    this.onTap,
  });

  /// The group this reminder is for. Null only for a reminder left over from
  /// before reminders belonged to a group, which is shown without a label
  /// rather than hidden.
  final String? campaignName;
  final String time;
  final String daysSummary;
  final bool enabled;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return ElevatedAppCard(
      onTap: onTap,
      padding: AppSpacing.xl,
      // Keep the trailing Switch as its own semantics node so screen readers
      // can toggle it independently of tapping the card to edit.
      mergeSemantics: false,
      child: Row(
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
          Switch(value: enabled, onChanged: onToggle),
        ],
      ),
    );
  }
}
