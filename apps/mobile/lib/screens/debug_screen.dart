import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../components/buttons/action_button.dart';
import '../components/inputs/text_field.dart';
import '../components/inputs/theme_mode_selector.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/titles.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../data/memory_cache.dart';
import '../data/sample/sample_state.dart';
import '../layouts/page_scaffold.dart';
import '../layouts/section.dart';
import '../services/image_cache_manager.dart';
import '../services/prayer_history_service.dart';
import '../services/referral_controller.dart';
import '../services/reminders_controller.dart';
import '../services/reminders_notifications.dart';
import '../services/subscribed_campaigns_controller.dart';
import '../services/theme_mode_controller.dart';
import '../services/wizard_completion_controller.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Developer tools, in debug builds only (see router.dart). Everything here
/// works without a server: the app runs on sample data for now.
class DebugScreen extends StatelessWidget {
  const DebugScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: 'Debug',
        onBack: () => safeBack(context),
      ),
      body: SafeArea(
        child: ListView(
          children: [
            PageContainer(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.xl,
                children: [
                  const H1('Debug'),
                  const _VersionLine(),
                  _themeSection(context),
                  _onboardingSection(context),
                  _prefsSection(context),
                  _notificationsSection(context),
                  const _SimulateReferralCard(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _themeSection(BuildContext context) => Section(
    title: 'Theme',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        const ThemeModeSelector(),
        ActionButton.fullWidth(
          label: 'Open the gallery',
          onPressed: () => context.push('/gallery'),
        ),
      ],
    ),
  );

  Widget _onboardingSection(BuildContext context) => Section(
    title: 'Onboarding',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        HyphenatedText(
          'Starts the onboarding wizard again now. Your campaigns and '
          'reminders are kept.',
          style: AppTypography.caption,
        ),
        ActionButton.fullWidth(
          label: 'Skip onboarding with sample campaigns',
          onPressed: () async {
            await skipOnboardingWithSampleCampaigns();
            if (context.mounted) context.go('/home');
          },
        ),
        ActionButton.fullWidth(
          label: 'Reset onboarding',
          onPressed: () async {
            await clearWizardCompleted();
            if (context.mounted) context.go('/wizard');
          },
        ),
      ],
    ),
  );

  Widget _prefsSection(BuildContext context) => Section(
    title: 'Sample state',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _clearRow(
          context,
          label: 'Campaigns',
          description: 'Stops praying for all of them.',
          onClear: clearCampaigns,
        ),
        _clearRow(
          context,
          label: 'Reminders',
          description: 'Also cancels all scheduled notifications.',
          onClear: clearReminders,
        ),
        _clearRow(
          context,
          label: 'Prayer history',
          onClear: clearPrayerHistory,
        ),
        _clearRow(
          context,
          label: 'Referred campaign',
          description:
              'Forgets the slug from a "Pray on the app" link, so the wizard '
              'stops auto-selecting it.',
          onClear: clearReferredCampaign,
        ),
        _clearRow(
          context,
          label: 'Loaded data and photos',
          description: 'Sample data and photos load again.',
          onClear: () async {
            clearMemoryCache();
            await AppImageCacheManager.clear();
          },
        ),
        const SizedBox(height: AppSpacing.md),
        ActionButton.fullWidth(
          label: 'Reset everything',
          onPressed: () async {
            await _runClear(
              context,
              label: 'All sample state',
              action: () async {
                await Future.wait([
                  clearCampaigns(),
                  clearReminders(),
                  clearPrayerHistory(),
                  clearReferredCampaign(),
                  setThemeMode(ThemeMode.system),
                  AppImageCacheManager.clear(),
                ]);
                clearMemoryCache();
                await clearWizardCompleted();
              },
            );
            if (context.mounted) context.go('/wizard');
          },
        ),
      ],
    ),
  );

  Widget _notificationsSection(BuildContext context) => Section(
    title: 'Notifications',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        HyphenatedText(
          'Schedules a one-off reminder-style notification about 10 seconds '
          'out, on the same channel as a real reminder. Background the app '
          'straight after; when it arrives, tap it and check it opens the '
          'Pray tab.',
          style: AppTypography.caption,
        ),
        ActionButton.fullWidth(
          label: 'Schedule test reminder (10s)',
          onPressed: () async {
            final messenger = ScaffoldMessenger.of(context);
            await scheduleTestReminderNotification();
            messenger.showSnackBar(
              const SnackBar(
                content: HyphenatedText(
                  'Test reminder scheduled. Background the app now; it '
                  'arrives in about 10 seconds.',
                ),
              ),
            );
          },
        ),
      ],
    ),
  );

  Widget _clearRow(
    BuildContext context, {
    required String label,
    String? description,
    required Future<void> Function() onClear,
  }) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              HyphenatedText(label, style: AppTypography.titleMedium),
              if (description != null)
                HyphenatedText(description, style: AppTypography.caption),
            ],
          ),
        ),
        const SizedBox(width: AppSpacing.md),
        ActionButton(
          label: 'Clear',
          onPressed: () => _runClear(context, label: label, action: onClear),
        ),
      ],
    );
  }

  Future<void> _runClear(
    BuildContext context, {
    required String label,
    required Future<void> Function() action,
  }) async {
    final messenger = ScaffoldMessenger.of(context);
    await action();
    messenger.showSnackBar(
      SnackBar(content: HyphenatedText('Cleared: $label')),
    );
  }
}

class _VersionLine extends StatelessWidget {
  const _VersionLine();

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (context, snapshot) {
        final info = snapshot.data;
        return HyphenatedText(
          info == null
              ? 'Sample data build'
              : '${info.appName} ${info.version} (${info.buildNumber}) '
                    '· ${info.packageName} · sample data',
          style: AppTypography.caption,
        );
      },
    );
  }
}

/// Stashes a referred campaign slug as a `/app/<slug>` link would before
/// onboarding, so the wizard's auto-select branch can be tried without one.
/// Pair with "Reset onboarding".
class _SimulateReferralCard extends StatefulWidget {
  const _SimulateReferralCard();

  @override
  State<_SimulateReferralCard> createState() => _SimulateReferralCardState();
}

class _SimulateReferralCardState extends State<_SimulateReferralCard> {
  final _controller = TextEditingController();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _apply() async {
    final slug = _controller.text.trim();
    if (slug.isEmpty) return;
    final messenger = ScaffoldMessenger.of(context);
    await setReferredCampaign(slug);
    messenger.showSnackBar(
      SnackBar(content: HyphenatedText('Referred campaign set to "$slug"')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Simulate a referral',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          ListenableBuilder(
            listenable: Listenable.merge([
              referredCampaignController,
              campaignsController,
            ]),
            builder: (_, _) {
              final subscribed = campaignsController.value;
              return HyphenatedText(
                'Referred: ${referredCampaignController.value ?? '(none)'}\n'
                'Praying for: '
                '${subscribed.isEmpty ? '(none)' : subscribed.list.map((g) => g.slug).join(', ')}',
                style: AppTypography.bodySmall,
              );
            },
          ),
          HyphenatedText(
            'Sample slugs: pray-for-tokyo, kurdish-peoples, pray-for-lebanon, '
            'sahel-30-days.',
            style: AppTypography.caption,
          ),
          AppTextField(
            label: 'Campaign slug',
            hint: 'e.g. pray-for-tokyo',
            controller: _controller,
          ),
          ActionButton.fullWidth(
            label: 'Set referred campaign',
            onPressed: _apply,
          ),
        ],
      ),
    );
  }
}
