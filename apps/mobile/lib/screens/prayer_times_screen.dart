import 'package:mobile_prayer_tools/layouts/fill_viewport_scroll_view.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../components/buttons/action_button.dart';
import '../components/cards/reminder_card.dart';
import '../components/misc/background_image_container.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/plus_icon.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../components/reminders/exact_alarm_warning_banner.dart';
import '../components/reminders/prayer_time_sheet.dart';
import '../layouts/section.dart';
import '../strings/app_strings.dart';
import '../layouts/page_scaffold.dart';
import '../models/prayer_time.dart';
import '../services/reminders_format.dart';
import '../services/reminders_notifications.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../components/misc/warning_banner.dart';

/// The person's prayer times, by campaign: what they signed up to pray, each
/// with a switch for this phone's reminder. Tapping a time edits it; each
/// campaign can take more times, except a personal-start one, which has one
/// (decision D24).
class PrayerTimesScreen extends StatelessWidget {
  const PrayerTimesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return BackgroundImageContainer(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: DetailsNavBar(
          context: context,
          title: l.prayerTimes,
          onBack: () => safeBack(context),
        ),
        body: PageContainer(
          child: ValueListenableBuilder<SubscribedCampaigns>(
            valueListenable: app.campaigns.state,
            builder: (context, groups, _) =>
                ValueListenableBuilder<List<PrayerTime>>(
                  valueListenable: app.prayerTimes.state,
                  builder: (context, times, _) => groups.isEmpty
                      ? _buildEmpty(context, l)
                      : _buildList(context, l, groups, times),
                ),
          ),
        ),
      ),
    );
  }

  /// The warning banner scrolls with the content (rather than sitting in a
  /// fixed slot above it) so that at large font scales it cannot swallow the
  /// whole viewport. When notifications are off nothing fires at all, so show
  /// that banner alone; otherwise surface the exact-alarm warning (which
  /// self-hides when exact alarms are permitted).
  Widget _buildBanner() {
    return ValueListenableBuilder<bool>(
      valueListenable: notificationsBlocked,
      builder: (context, blocked, _) => blocked
          ? const _NotificationsBlockedBanner()
          : const ExactAlarmWarningBanner(),
    );
  }

  Widget _buildEmpty(BuildContext context, AppStrings l) {
    // Fills the viewport (message centered in the remaining space) and
    // scrolls when the banner alone is taller than the screen.
    return FillViewportScrollView(
      padKeyboardInset: false,
      builder: (context, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        // Equal slack above and below the message centres it in the space
        // left under the banner, without a flex child.
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          _buildBanner(),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
            child: Column(
              children: [
                HyphenatedText(
                  l.noCampaignsForPrayerTime,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                ActionButton(
                  label: l.chooseCampaign,
                  color: ActionButtonColor.secondary,
                  onPressed: () => context.go('/campaigns'),
                ),
              ],
            ),
          ),
          const SizedBox.shrink(),
        ],
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AppStrings l,
    SubscribedCampaigns groups,
    List<PrayerTime> all,
  ) {
    return ListView(
      padding: const EdgeInsets.only(bottom: AppSpacing.xxl),
      children: [
        _buildBanner(),
        for (final g in groups.list) _buildCampaign(context, l, g, all),
      ],
    );
  }

  Widget _buildCampaign(
    BuildContext context,
    AppStrings l,
    SubscribedCampaign g,
    List<PrayerTime> all,
  ) {
    // The area keeps them by time of day.
    final times = [
      for (final t in all)
        if (t.campaignKey == g.slug) t,
    ];
    final canAdd = g.isOpen && !(g.personalStart && times.isNotEmpty);
    return Section(
      title: g.name,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          for (final t in times)
            ReminderCard(
              time: formatReminderTime(context, t),
              daysSummary: formatReminderDays(context, t),
              enabled: t.remind,
              onToggle: (v) => app.prayerTimes.setRemind(t.id, v),
              onTap: () => showPrayerTimeSheet(
                context,
                campaignKey: g.slug,
                existing: t,
              ),
            ),
          if (canAdd)
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: TextButton.icon(
                onPressed: () =>
                    showPrayerTimeSheet(context, campaignKey: g.slug),
                icon: const PlusIcon(size: 16),
                label: HyphenatedText(l.addATime),
              ),
            ),
        ],
      ),
    );
  }
}

class _NotificationsBlockedBanner extends StatelessWidget {
  const _NotificationsBlockedBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return WarningBanner(
      icon: Icons.notifications_off,
      message: l.notificationsDisabledStatus,
      actionLabel: l.enableNotifications,
      onAction: promptEnableNotifications,
    );
  }
}
