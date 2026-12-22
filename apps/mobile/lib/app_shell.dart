import 'dart:async';
import 'dart:developer' as developer;

import 'package:mobile_prayer_tools/components/misc/background_image_container.dart';
import 'package:mobile_prayer_tools/components/nav/top_nav_bar.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'components/account/combined_times_modal.dart';
import 'components/feedback/feedback_sheet.dart';
import 'components/misc/app_icon.dart';
import 'components/nav/bottom_nav_bar.dart';
import 'components/nav/campaign_switcher_button.dart';
import 'components/nav/sheet_page.dart';
import 'components/signup/signed_up_sheet.dart';
import 'router.dart';
import 'services/campaigns_service.dart';
import 'services/reminders_notifications.dart';
import 'services/wizard_completion_controller.dart';
import 'state/app_state.dart';
import 'state/prayer_times.dart';
import 'data/db/app_database.dart' show OutboxKind;
import 'components/misc/notice.dart';

class AppShell extends StatefulWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> with WidgetsBindingObserver {
  DateTime? _lastBackPress;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    reminderTapPayload.addListener(_onReminderTap);
    app.outbox.notice.addListener(_onOutboxNotice);
    app.combinedTimes.addListener(_onCombinedTimes);
    // A sign-in that finished before the shell was showing (onboarding).
    if (app.combinedTimes.value.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onCombinedTimes());
    }
    // Handle a payload that was already set (cold-start from notification tap).
    developer.log(
      'AppShell.initState: pendingPayload=${reminderTapPayload.value}',
      name: 'REMINDER_TAP',
    );
    if (reminderTapPayload.value != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _onReminderTap());
    }
    if (signedUpInWizard case final slug?) {
      signedUpInWizard = null;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) unawaited(showSignedUpSheet(context, slug));
      });
    }
    refreshNotificationsBlocked();
    refreshExactAlarmsBlocked();
    // Opening the app means the user has seen any waiting reminder — drop the
    // iOS app-icon badge a delivered reminder left behind (no-op elsewhere).
    clearNotificationBadge();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    reminderTapPayload.removeListener(_onReminderTap);
    app.outbox.notice.removeListener(_onOutboxNotice);
    app.combinedTimes.removeListener(_onCombinedTimes);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      // Re-check notification permission — the user may have just toggled it in
      // OS settings.
      refreshNotificationsBlocked();
      // Likewise re-check exact-alarm permission — the user may have granted it
      // via the system "Alarms & reminders" screen while away.
      refreshExactAlarmsBlocked();
      // Clear the iOS app-icon badge now the reminder has been seen.
      clearNotificationBadge();
      // After travel, reminders follow the phone's new time zone.
      refreshLocalTimezone();
      // Send what's waiting, pull the server's view, store the week ahead.
      unawaited(app.resumed());
      // Campaigns published, relaunched or ended while the app stayed open.
      unawaited(refreshCampaignsIfStale(lang: app.language.code.value));
    }
  }

  /// A change the server refused has been undone on the device (decision
  /// D21): say so briefly.
  void _onOutboxNotice() {
    final notice = app.outbox.notice.value;
    if (notice == null || !mounted) return;
    app.outbox.notice.value = null;
    final l = AppStrings.of(context);
    final post = notice.kind == OutboxKind.postCommitment;
    final message = post && notice.message == commitmentLimitMessage
        ? l.prayerTimeNotSavedLimit
        : post && notice.message == campaignNotOpenMessage
        ? l.prayerTimeNotSavedEnded
        : l.changeNotSaved;
    showNotice(ScaffoldMessenger.of(context), message, kind: NoticeKind.error);
  }

  /// Signing in kept one of two prayer times in a personal-start campaign:
  /// say which, once.
  void _onCombinedTimes() {
    final combined = app.combinedTimes.value;
    if (combined.isEmpty || !mounted) return;
    app.combinedTimes.value = const [];
    unawaited(showCombinedTimesModal(context, combined));
  }

  Future<void> _onReminderTap() async {
    final payload = reminderTapPayload.value;
    developer.log(
      'AppShell._onReminderTap: payload=$payload, mounted=$mounted',
      name: 'REMINDER_TAP',
    );
    if (payload == null) return;
    reminderTapPayload.value = null;
    if (!mounted) return;
    // A campaign whose prayer times have run out: Home has it in front, and
    // asks what to do.
    if (payload == openHomePayload || payload.startsWith(renewPayloadPrefix)) {
      widget.navigationShell.goBranch(AppRoute.home.index);
      // A campaign's thank-you push can be tapped with the app already open,
      // when nothing has told Home yet that the campaign ended.
      if (payload == openHomePayload) unawaited(app.sync.pull());
      return;
    }
    if (payload.startsWith(campaignPayloadPrefix)) {
      final key = payload.substring(campaignPayloadPrefix.length);
      unawaited(pushSheet<void>(context, '/campaigns/$key'));
      return;
    }
    // The payload is the slug the reminder was set for, so the Pray tab opens
    // on the group the user was just reminded about. Reminders scheduled by an
    // older build carry the flat 'pray' payload and simply open the tab.
    if (app.campaigns.value.contains(payload)) {
      await app.campaigns.setActive(payload);
      if (!mounted) return;
    }
    final prayIndex = AppRoute.values.indexOf(AppRoute.pray);
    developer.log(
      'AppShell._onReminderTap: switching to Pray branch (index=$prayIndex)',
      name: 'REMINDER_TAP',
    );
    widget.navigationShell.goBranch(prayIndex, initialLocation: true);
  }

  void _openSettings(BuildContext context) => context.push('/settings');

  void _openFeedback(BuildContext context) =>
      showFeedbackSheet(context, screen: GoRouter.of(context).state.uri.path);

  void _openDebug(BuildContext context) => context.push('/debug');

  void _openGallery(BuildContext context) => context.push('/gallery');

  void _onTabTap(int index) {
    widget.navigationShell.goBranch(
      index,
      initialLocation: index == widget.navigationShell.currentIndex,
    );
  }

  void _handleBack() {
    final shell = widget.navigationShell;
    // From any non-Home tab, switch to Home (deterministic — no reliance on
    // navigation history, so it works on the very first back press too).
    if (shell.currentIndex != AppRoute.home.index) {
      shell.goBranch(AppRoute.home.index);
      return;
    }
    // Already on Home: double-tap within 2s to exit.
    final now = DateTime.now();
    if (_lastBackPress != null &&
        now.difference(_lastBackPress!) < const Duration(seconds: 2)) {
      SystemNavigator.pop();
      return;
    }
    _lastBackPress = now;
    showNotice(
      ScaffoldMessenger.of(context),
      AppStrings.of(context).pressBackAgainToExit,
      duration: const Duration(seconds: 2),
    );
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) return;
        _handleBack();
      },
      child: BackgroundImageContainer(
        // Rebuilt when anything stops reminders from firing as expected —
        // notifications turned off, or exact alarms not permitted (reminders
        // would arrive late) — so the settings cog, where Reminders now lives,
        // can say so.
        child: ListenableBuilder(
          listenable: Listenable.merge([
            notificationsBlocked,
            exactAlarmsBlocked,
          ]),
          builder: (context, _) => Scaffold(
            backgroundColor: Colors.transparent,
            appBar: TopNavBar(
              context: context,
              onSettings: () => _openSettings(context),
              onFeedback: () => _openFeedback(context),
              onDebug: () => _openDebug(context),
              onGallery: () => _openGallery(context),
              // The Pray tab switches campaign from here, and only here.
              trailing:
                  widget.navigationShell.currentIndex == AppRoute.pray.index
                  ? const CampaignSwitcherButton()
                  : null,
              settingsBadge:
                  notificationsBlocked.value || exactAlarmsBlocked.value,
            ),
            body: widget.navigationShell,
            bottomNavigationBar: BottomNavBar(
              items: [
                BottomNavItemData(
                  icon: AppIconName.home,
                  selectedIcon: AppIconName.homeSolid,
                  label: AppStrings.of(context).home,
                ),
                BottomNavItemData(
                  icon: AppIconName.pray,
                  selectedIcon: AppIconName.praySolid,
                  label: AppStrings.of(context).pray,
                ),
                BottomNavItemData(
                  icon: AppIconName.campaign,
                  selectedIcon: AppIconName.campaignSolid,
                  label: AppStrings.of(context).campaignsTab,
                ),
              ],
              currentIndex: widget.navigationShell.currentIndex,
              onTap: _onTabTap,
            ),
          ),
        ),
      ),
    );
  }
}
