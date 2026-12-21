import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/inputs/toggle_field.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/titles.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../components/notifications/watches_notification_permission.dart';
import '../layouts/page_scaffold.dart';
import '../services/reminders_notifications.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';
import '../strings/app_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Settings → Notifications: the app's one switch for this phone's
/// notifications (with the OS permission they need), and each followed
/// site's emails, with one switch for all of them.
class NotificationPermissionSettingsScreen extends StatefulWidget {
  const NotificationPermissionSettingsScreen({super.key});

  @override
  State<NotificationPermissionSettingsScreen> createState() =>
      _NotificationPermissionSettingsScreenState();
}

class _NotificationPermissionSettingsScreenState
    extends State<NotificationPermissionSettingsScreen>
    with WidgetsBindingObserver, WatchesNotificationPermission {
  Future<void> _onEnable() async {
    final granted = await promptEnableNotifications();
    if (granted && mounted) setState(() => notificationsGranted = true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: l.notifications,
        onBack: () => safeBack(context),
      ),
      body: SafeArea(
        child: PageContainer(
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _phone(l),
                const SizedBox(height: AppSpacing.xl),
                const Divider(height: 1),
                const SizedBox(height: AppSpacing.xl),
                const _CampaignEmails(),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _phone(AppStrings l) => ValueListenableBuilder<bool>(
    valueListenable: app.notifications.on,
    builder: (context, on, _) => Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        H2(l.notificationsOnThisPhone),
        const SizedBox(height: AppSpacing.sm),
        ToggleField(
          label: l.prayerRemindersOnThisPhone,
          subtitle: l.prayerRemindersOnThisPhoneHelp,
          value: on,
          onChanged: app.notifications.set,
        ),
        // On here but not allowed by the phone: nothing appears until it is.
        if (on && notificationsGranted == false) ...[
          const SizedBox(height: AppSpacing.md),
          Row(
            children: [
              Icon(Icons.notifications_off, color: context.palette.warning),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: HyphenatedText(
                  l.notificationsDisabledStatus,
                  style: AppTypography.bodyMedium,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.sm),
          HyphenatedText(
            l.notificationsHowToEnable,
            style: AppTypography.bodySmall,
          ),
          const SizedBox(height: AppSpacing.lg),
          ActionButton.fullWidth(
            label: l.openSettings,
            color: ActionButtonColor.secondary,
            onPressed: _onEnable,
          ),
        ],
      ],
    ),
  );
}

/// Which followed sites email the person: one switch each, named by the
/// campaigns followed there, and one for all of them. A site the person
/// stopped can't be switched on here. Without an account there is no
/// address to email, so it offers to add one.
class _CampaignEmails extends StatelessWidget {
  const _CampaignEmails();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([app.identity.account, app.campaigns.state]),
      builder: (context, _) {
        final campaigns = app.campaigns.value;
        final signedIn = app.identity.account.value != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            H2(l.campaignEmailsHeading),
            const SizedBox(height: AppSpacing.sm),
            if (!signedIn)
              ..._addEmail(context, l)
            else if (campaigns.sites.isEmpty)
              HyphenatedText(
                l.campaignEmailsNone,
                style: AppTypography.bodyMedium,
              )
            else
              ..._switches(l, campaigns),
          ],
        );
      },
    );
  }

  List<Widget> _addEmail(BuildContext context, AppStrings l) => [
    HyphenatedText(l.campaignEmailsAddEmail, style: AppTypography.bodyMedium),
    const SizedBox(height: AppSpacing.lg),
    ActionButton.fullWidth(
      label: l.signIn,
      color: ActionButtonColor.secondary,
      onPressed: () => context.push('/settings/account'),
    ),
  ];

  List<Widget> _switches(AppStrings l, SubscribedCampaigns campaigns) {
    final open = [
      for (final s in campaigns.sites)
        if (!campaigns.isStopped(s)) s,
    ];
    return [
      if (open.length > 1)
        ToggleField(
          label: l.campaignEmailsAll,
          value: open.every(campaigns.emailOn),
          onChanged: app.campaigns.setAllEmails,
        ),
      for (final site in campaigns.sites)
        ToggleField(
          label: [for (final g in campaigns.onSite(site)) g.name].join(', '),
          subtitle: campaigns.isStopped(site) ? l.campaignUnsubscribed : null,
          value: campaigns.emailOn(site),
          onChanged: campaigns.isStopped(site)
              ? null
              : (on) => app.campaigns.setEmail(site, on),
        ),
    ];
  }
}
