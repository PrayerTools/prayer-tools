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
import '../components/inputs/sort_menu.dart';
import '../strings/app_strings.dart';
import '../layouts/page_scaffold.dart';
import '../models/prayer_time.dart';
import '../services/campaign_names.dart';
import '../services/prayer_time_sort.dart';
import '../services/reminders_format.dart';
import '../services/reminders_notifications.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../components/misc/warning_banner.dart';

/// The person's prayer times: what they signed up to pray, each on a card in
/// its campaign's colours with a button that pauses it. Sorted by
/// time of day or by campaign. Tapping a time edits it; the add button asks
/// which campaign, then shows that campaign's sign-up form.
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
          child: ListenableBuilder(
            listenable: Listenable.merge([
              app.campaigns.state,
              app.prayerTimes.state,
              prayerTimeSort,
            ]),
            builder: (context, _) {
              final groups = app.campaigns.value;
              final times = app.prayerTimes.value;
              if (groups.isEmpty) return _buildEmpty(context, l);
              if (times.isEmpty) {
                return _buildEmpty(context, l, hasCampaigns: true);
              }
              return _buildList(context, l, groups, times);
            },
          ),
        ),
        floatingActionButton: ListenableBuilder(
          listenable: Listenable.merge([
            app.campaigns.state,
            app.prayerTimes.state,
          ]),
          builder: (context, _) {
            if (app.prayerTimes.campaignsTakingNewTimes().isEmpty) {
              return const SizedBox.shrink();
            }
            return FloatingActionButton(
              onPressed: () => showPrayerTimeSheet(context),
              backgroundColor: context.palette.primary,
              foregroundColor: context.palette.onPrimary,
              shape: const CircleBorder(),
              tooltip: l.newPrayerTime,
              child: PlusIcon(color: context.palette.onPrimary, size: 24),
            );
          },
        ),
      ),
    );
  }

  /// The warning banner scrolls with the content (rather than sitting in a
  /// fixed slot above it) so that at large font scales it cannot swallow the
  /// whole viewport. When notifications are switched off in the app or not
  /// allowed by the phone nothing fires at all, so show that banner alone;
  /// otherwise surface the exact-alarm warning (which self-hides when exact
  /// alarms are permitted).
  Widget _buildBanner() {
    return ListenableBuilder(
      listenable: Listenable.merge([
        app.notifications.on,
        notificationsBlocked,
      ]),
      builder: (context, _) => !app.notifications.on.value
          ? const _NotificationsSwitchedOffBanner()
          : notificationsBlocked.value
          ? const _NotificationsBlockedBanner()
          : const ExactAlarmWarningBanner(),
    );
  }

  Widget _buildEmpty(
    BuildContext context,
    AppStrings l, {
    bool hasCampaigns = false,
  }) {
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
                  hasCampaigns
                      ? l.noPrayerTimesYet
                      : l.noCampaignsForPrayerTime,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                if (!hasCampaigns) ...[
                  const SizedBox(height: AppSpacing.xl),
                  ActionButton(
                    label: l.chooseCampaign,
                    color: ActionButtonColor.secondary,
                    onPressed: () => context.go('/campaigns'),
                  ),
                ],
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
    final sort = prayerTimeSort.value;
    final times = sortPrayerTimes(all, sort, [
      for (final g in groups.list) g.slug,
    ]);
    return ListView(
      // Bottom padding keeps the last card clear of the add button.
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        _buildBanner(),
        Align(
          alignment: AlignmentDirectional.centerEnd,
          child: SortMenu<PrayerTimeSort>(
            value: sort,
            values: PrayerTimeSort.values,
            labelOf: (s) => switch (s) {
              PrayerTimeSort.earliestFirst => l.sortEarliestFirst,
              PrayerTimeSort.byCampaign => l.sortByCampaign,
            },
            onSelected: setPrayerTimeSort,
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        for (final t in times)
          Padding(
            padding: const EdgeInsets.only(bottom: AppSpacing.md),
            child: ReminderCard(
              campaignName: groups.bySlug(t.campaignKey)?.name,
              brand: campaignBrandFor(t.campaignKey),
              time: formatReminderTimeWithLocal(context, t),
              daysSummary: t.paused
                  ? '${formatReminderDays(context, t)} · ${l.prayerTimePaused}'
                  : formatReminderDays(context, t),
              paused: t.paused,
              onPausedChanged: (p) => app.prayerTimes.setPaused(t.id, p),
              onTap: () => showPrayerTimeSheet(context, existing: t),
            ),
          ),
      ],
    );
  }
}

class _NotificationsSwitchedOffBanner extends StatelessWidget {
  const _NotificationsSwitchedOffBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return WarningBanner(
      icon: Icons.notifications_off,
      message: l.appNotificationsOff,
      actionLabel: l.turnOn,
      onAction: () => app.notifications.set(true),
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
