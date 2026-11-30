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
import '../components/reminders/reminder_editor.dart';
import '../strings/app_strings.dart';
import '../layouts/page_scaffold.dart';
import '../services/reminders_controller.dart';
import '../services/reminders_format.dart';
import '../services/reminders_notifications.dart';
import '../services/subscribed_campaigns_controller.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

class RemindersScreen extends StatelessWidget {
  const RemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    // Its own page now, opened from Settings and the home screen, so it
    // carries the background and back button the tab shell used to supply.
    return BackgroundImageContainer(
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: DetailsNavBar(
          context: context,
          title: l.reminders,
          onBack: () => safeBack(context),
        ),
        body: PageContainer(child: _buildReminders(context, l)),
        // No campaigns means no reminder can be created — every reminder
        // belongs to one. The empty state offers the way out instead.
        floatingActionButton: ValueListenableBuilder<SubscribedCampaigns>(
          valueListenable: campaignsController,
          builder: (context, groups, _) {
            if (groups.isEmpty) return const SizedBox.shrink();
            return FloatingActionButton(
              onPressed: () => showReminderEditor(context),
              backgroundColor: context.palette.primary,
              foregroundColor: context.palette.onPrimary,
              shape: const CircleBorder(),
              tooltip: l.newReminder,
              child: PlusIcon(color: context.palette.onPrimary, size: 24),
            );
          },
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

  Widget _buildReminders(BuildContext context, AppStrings l) {
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: campaignsController,
      builder: (context, groups, _) => ValueListenableBuilder<Reminders?>(
        valueListenable: remindersController,
        builder: (context, reminders, _) =>
            _buildList(context, l, groups, reminders),
      ),
    );
  }

  Widget _buildList(
    BuildContext context,
    AppStrings l,
    SubscribedCampaigns groups,
    Reminders? reminders,
  ) {
    // Sorted by time: the screen answers "when do I get reminded?", and the
    // group name on each card carries the grouping.
    final list = [...(reminders?.list ?? const <Reminder>[])]
      ..sort(
        (a, b) => (a.hour * 60 + a.minute).compareTo(b.hour * 60 + b.minute),
      );
    if (list.isEmpty) {
      // Fills the viewport (message centered in the remaining space)
      // and scrolls when the banner alone is taller than the screen.
      return FillViewportScrollView(
        padKeyboardInset: false,
        builder: (context, _) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          // Equal slack above and below the message centres it in the
          // space left under the banner, without a flex child.
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            _buildBanner(),
            Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Column(
                children: [
                  HyphenatedText(
                    groups.isEmpty
                        ? l.noCampaignsForReminder
                        : l.noRemindersYet,
                    style: AppTypography.bodyMedium,
                    textAlign: TextAlign.center,
                  ),
                  if (groups.isEmpty) ...[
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
    return ListView(
      // Bottom padding keeps the last reminder clear of the FAB.
      padding: const EdgeInsets.only(bottom: 96),
      children: [
        _buildBanner(),
        Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          spacing: AppSpacing.xxl,
          children: [
            Column(
              children: [
                for (final r in list)
                  Padding(
                    padding: const EdgeInsets.only(bottom: AppSpacing.md),
                    child: ReminderCard(
                      campaignName: groups.bySlug(r.slug)?.name,
                      time: formatReminderTime(context, r),
                      daysSummary: formatReminderDays(context, r),
                      enabled: r.enabled,
                      onToggle: (v) => setReminderEnabled(r.id, v),
                      onTap: () => showReminderEditor(context, existing: r),
                    ),
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _NotificationsBlockedBanner extends StatelessWidget {
  const _NotificationsBlockedBanner();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.lg),
      child: Container(
        padding: const EdgeInsets.all(AppSpacing.md),
        decoration: BoxDecoration(
          color: context.palette.warning.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: context.palette.warning),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.notifications_off, color: context.palette.warning),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: HyphenatedText(
                    l.notificationsDisabledStatus,
                    style: AppTypography.bodySmall,
                  ),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.md),
            ActionButton.fullWidth(
              label: l.enableNotifications,
              color: ActionButtonColor.secondary,
              onPressed: promptEnableNotifications,
            ),
          ],
        ),
      ),
    );
  }
}
