import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../services/reminders_notifications.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';

/// How a prayer time of [campaignKey] reminds the person: on this phone
/// (the app's notifications switch and the OS permission) and by email (its
/// site's emails), or not at all while [paused]. Both are set on the
/// notifications page, which the button opens.
class ReminderStatus extends StatelessWidget {
  const ReminderStatus({
    super.key,
    required this.campaignKey,
    this.paused = false,
  });

  final String campaignKey;
  final bool paused;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final site = parseCampaignKey(campaignKey)?.$1;
    return ListenableBuilder(
      listenable: Listenable.merge([
        app.notifications.on,
        notificationsBlocked,
        app.campaigns.state,
        app.identity.account,
      ]),
      builder: (context, _) {
        final phone = app.notifications.on.value && !notificationsBlocked.value;
        final email =
            site != null &&
            app.identity.account.value != null &&
            app.campaigns.value.emailOn(site);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.xs,
          children: [
            if (paused)
              HyphenatedText(
                l.prayerTimePausedNote,
                style: AppTypography.bodyMedium,
              )
            else ...[
              HyphenatedText(
                phone ? l.phoneRemindersOn : l.phoneRemindersOff,
                style: AppTypography.bodyMedium,
              ),
              HyphenatedText(
                email ? l.emailRemindersOn : l.emailRemindersOff,
                style: AppTypography.bodyMedium,
              ),
            ],
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton(
                onPressed: () => context.push('/settings/notifications'),
                child: HyphenatedText(l.changeNotifications),
              ),
            ),
          ],
        );
      },
    );
  }
}
