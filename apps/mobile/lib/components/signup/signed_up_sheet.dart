import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/reminders_notifications.dart';
import '../../services/campaign_names.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_typography.dart';
import '../../theme/campaign_theme.dart';
import '../buttons/action_button.dart';
import '../forms/form_sheet_body.dart';
import '../misc/hyphenated_text.dart';
import '../nav/form_sheet.dart';
import '../reminders/add_to_calendar_button.dart';
import 'schedule_summary.dart';

/// Says the person is signed up to the campaign [slug], once it is followed,
/// with the prayer times they chose.
Future<void> showSignedUpSheet(BuildContext context, String slug) async {
  final campaign = app.campaigns.value.bySlug(slug);
  final times = app.prayerTimes.forCampaign(slug);
  if (campaign == null || times.isEmpty) return;
  await showFormSheet<void>(
    context,
    builder: (context) => CampaignTheme(
      brand: campaignBrandFor(slug),
      child: SignedUpView(
        campaignName: campaign.name,
        times: times,
        onDone: () => closeFormSheet<void>(context, null),
      ),
    ),
  );
}

/// "You're signed up": the [times] just saved, each to add to the phone's
/// calendar. A time of several chosen dates would need adding date by date,
/// so it says where to do that instead.
class SignedUpView extends StatelessWidget {
  const SignedUpView({
    super.key,
    required this.campaignName,
    required this.times,
    required this.onDone,
  });

  final String campaignName;
  final List<PrayerTime> times;
  final VoidCallback onDone;

  static bool _isOneEvent(PrayerTime t) =>
      t.kind != 'dates' || t.dates.length == 1;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final only = times.length == 1 ? times.single : null;
    return FormSheetBody(
      title: l.signedUpTitle,
      children: [
        HyphenatedText(
          l.signedUpThanks,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        ScheduleSummary(
          times: times,
          trailing: only != null
              ? null
              : (t) => _isOneEvent(t)
                    ? AddToCalendarButton(
                        time: t,
                        campaignName: campaignName,
                        iconOnly: true,
                      )
                    : null,
        ),
        if (times.any((t) => t.reminds))
          ValueListenableBuilder<bool>(
            valueListenable: notificationsBlocked,
            builder: (context, blocked, _) => blocked
                ? FormErrorText(l.notificationsDisabledStatus)
                : const SizedBox.shrink(),
          ),
        if (only != null && _isOneEvent(only))
          Center(
            child: AddToCalendarButton(time: only, campaignName: campaignName),
          ),
        if (!times.every(_isOneEvent))
          HyphenatedText(
            l.calendarFromPrayerTimes(l.prayerTimes),
            style: AppTypography.bodySmall,
            textAlign: TextAlign.center,
          ),
        ActionButton.fullWidth(
          label: l.done,
          color: ActionButtonColor.secondary,
          onPressed: onDone,
        ),
      ],
    );
  }
}
