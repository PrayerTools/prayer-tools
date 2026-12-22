import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/reminders_format.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../buttons/action_button.dart';
import '../misc/action_modal.dart';
import '../reminders/prayer_time_sheet.dart';

/// After signing in: the personal-start campaigns where the account already
/// had a different prayer time on the web, and the time kept in each. Told
/// once, with nothing to answer; "Change time" opens that time, or the
/// Prayer times screen when there are several.
Future<void> showCombinedTimesModal(
  BuildContext context,
  List<CombinedTime> combined,
) async {
  final l = AppStrings.of(context);
  final kept = <PrayerTime>[];
  final lines = <String>[];
  for (final c in combined) {
    final time = app.prayerTimes.forCampaign(c.campaignKey).firstOrNull;
    if (time != null) kept.add(time);
    final name =
        app.campaigns.state.value.bySlug(c.campaignKey)?.name ?? c.campaignKey;
    lines.add(
      l.combinedTimeLine(
        name,
        time != null ? formatReminderTime(context, time) : c.time,
      ),
    );
  }
  final change = await showDialog<bool>(
    context: context,
    builder: (ctx) => ActionModal(
      message: [l.combinedTimesIntro, '', ...lines].join('\n'),
      actionButtons: [
        ActionButton(
          label: l.done,
          onPressed: () => Navigator.of(ctx).pop(false),
          color: ActionButtonColor.white,
        ),
        ActionButton(
          label: l.combinedTimesChange,
          onPressed: () => Navigator.of(ctx).pop(true),
          color: ActionButtonColor.secondaryLight,
          isOutlined: true,
        ),
      ],
    ),
  );
  if (change != true || !context.mounted) return;
  if (combined.length == 1 && kept.length == 1) {
    await showPrayerTimeSheet(context, existing: kept.single);
  } else {
    await context.push('/prayer-times');
  }
}
