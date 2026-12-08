import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import 'exact_alarm_permission_prompt.dart';
import 'prayer_time_form.dart';

/// Opens the prayer-time sheet for [campaignKey], in one of three ways:
///
/// - with [existing], it edits that time, and can delete it;
/// - with [follow], a campaign not followed yet, it is the sign-up: saving
///   follows the campaign with the chosen times;
/// - otherwise it adds times to a campaign already followed.
///
/// Returns true when something was saved.
Future<bool> showPrayerTimeSheet(
  BuildContext context, {
  required String campaignKey,
  Campaign? follow,
  PrayerTime? existing,
}) async {
  // Pops with whether to nudge for exact alarms, or null when nothing was
  // saved. The nudge comes after the sheet has closed, so the dialog lands on
  // the page underneath rather than stacking over the closing sheet.
  final promptExactAlarms = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _PrayerTimeSheet(
      campaignKey: campaignKey,
      follow: follow,
      existing: existing,
    ),
  );
  if (promptExactAlarms == true && context.mounted) {
    await showExactAlarmPermissionPrompt(context);
  }
  return promptExactAlarms != null;
}

class _PrayerTimeSheet extends StatelessWidget {
  const _PrayerTimeSheet({
    required this.campaignKey,
    this.follow,
    this.existing,
  });

  final String campaignKey;
  final Campaign? follow;
  final PrayerTime? existing;

  Future<void> _onSaved(BuildContext context, List<PrayerTime> times) async {
    final prompt = await savePrayerTimes(
      context,
      times,
      follow: follow,
      editing: existing != null,
    );
    if (context.mounted) Navigator.of(context).pop(prompt);
  }

  Future<void> _onDelete(BuildContext context) async {
    final t = existing;
    if (t == null) return;
    if (await deletePrayerTimeFlow(context, t) && context.mounted) {
      Navigator.of(context).pop(false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final campaign = follow;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        child: PrayerTimeForm(
          campaignKey: campaignKey,
          campaign: campaign,
          initial: existing,
          title: campaign == null ? null : l.signUpToPray(campaign.name),
          saveLabel: campaign == null ? null : l.signUp,
          onSaved: (times) => _onSaved(context, times),
          onDelete: existing == null ? null : () => _onDelete(context),
        ),
      ),
    );
  }
}
