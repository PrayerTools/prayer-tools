import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/reminders_format.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import 'add_to_calendar_button.dart';
import 'reminder_status.dart';

/// A 24/7 prayer time's chosen dates: each one still to come, to add to the
/// calendar, and how they remind the person. They can be stopped but not
/// changed, as on the website; the person signs up for others instead.
class ChosenDatesView extends StatelessWidget {
  const ChosenDatesView({
    super.key,
    required this.time,
    required this.campaignName,
    required this.onDelete,
  });

  final PrayerTime time;
  final String campaignName;
  final Future<void> Function() onDelete;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final now = DateTime.now();
    final moments = [
      for (final d in time.dates)
        if (DateTime.tryParse(d) case final at? when at.isAfter(now)) at,
    ]..sort();
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        Center(child: H2(l.prayerSchedule, textAlign: TextAlign.center)),
        HyphenatedText(
          campaignName,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        for (final at in moments)
          Row(
            children: [
              Expanded(
                child: Text(
                  formatMomentOf(context, time, at),
                  style: AppTypography.bodyMedium,
                ),
              ),
              AddToCalendarButton(
                time: time,
                campaignName: campaignName,
                at: at,
                iconOnly: true,
              ),
            ],
          ),
        const SizedBox(height: AppSpacing.sm),
        ReminderStatus(campaignKey: time.campaignKey, paused: time.paused),
        const SizedBox(height: AppSpacing.sm),
        ActionButton.fullWidth(
          label: l.stopPrayerTime,
          color: ActionButtonColor.white,
          isOutlined: true,
          onPressed: onDelete,
        ),
      ],
    );
  }
}
