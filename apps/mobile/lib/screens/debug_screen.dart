import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../components/buttons/action_button.dart';
import '../components/inputs/filter_section.dart';
import '../components/inputs/text_field.dart';
import '../components/inputs/theme_mode_selector.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/titles.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../config/server_config.dart';
import '../data/memory_cache.dart';
import '../data/sample/sample_state.dart';
import '../layouts/page_scaffold.dart';
import '../layouts/section.dart';
import '../services/app_log.dart';
import '../services/campaigns_service.dart';
import '../services/image_cache_manager.dart';
import '../services/device_reset.dart';
import '../services/referral_controller.dart';
import '../services/reminder_schedule.dart' show maxPendingNotifications;
import '../services/reminders_notifications.dart';
import '../services/review_prompt.dart';
import '../state/app_state.dart';
import '../state/identity.dart';
import '../state/sync.dart';
import '../services/wizard_completion_controller.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../components/misc/notice.dart';

/// Developer tools, in debug and internal builds only (see router.dart).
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
                  const _ServerSection(),
                  _prefsSection(context),
                  _notificationsSection(context),
                  _reviewSection(context),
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
    title: 'Data on this device',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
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
          description: 'Campaigns, prayers and photos load again.',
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
              label: 'Everything on this device',
              action: resetDevice,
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
            showNotice(
              messenger,
              'Test reminder scheduled. Background the app now; it '
              'arrives in about 10 seconds.',
            );
          },
        ),
        const _PendingReminders(),
      ],
    ),
  );

  Widget _reviewSection(BuildContext context) => Section(
    title: 'App store review',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: AppSpacing.md,
      children: [
        _clearRow(
          context,
          label: 'Review asked',
          description:
              'The app asks once, after $reviewAfterAmens Amens or when a '
              'campaign ends. Clear this and the next of those asks again.',
          onClear: clearReviewAsked,
        ),
        ActionButton.fullWidth(
          label: 'Ask for a review now',
          onPressed: () => _askForReview(context),
        ),
      ],
    ),
  );

  /// Only says what went wrong: when asking works, the popup is the answer,
  /// except in TestFlight, where Apple never shows it.
  Future<void> _askForReview(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    String? problem;
    try {
      if (!await askForReview()) problem = 'No review popup on this phone.';
    } catch (e) {
      problem = 'Asking for a review failed: $e';
    }
    if (problem != null) {
      showNotice(messenger, problem, kind: NoticeKind.error);
    }
  }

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
    showNotice(messenger, 'Cleared: $label', kind: NoticeKind.success);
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
        final server = app.config.baseHost;
        return HyphenatedText(
          info == null
              ? server
              : '${info.appName} ${info.version} (${info.buildNumber}) '
                    '· ${info.packageName} · $server',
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
    showNotice(
      messenger,
      'Referred campaign set to "$slug"',
      kind: NoticeKind.success,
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
              app.campaigns.state,
            ]),
            builder: (_, _) {
              final subscribed = app.campaigns.value;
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

/// The server the app talks to, and how its sync is doing. A change of
/// server clears everything on the device and takes effect on the next
/// launch (decision D17).
class _ServerSection extends StatefulWidget {
  const _ServerSection();

  @override
  State<_ServerSection> createState() => _ServerSectionState();
}

class _ServerSectionState extends State<_ServerSection> {
  final _host = TextEditingController(text: app.config.baseHost);
  int? _pending;

  @override
  void initState() {
    super.initState();
    _countPending();
  }

  @override
  void dispose() {
    _host.dispose();
    super.dispose();
  }

  /// Pulls the person's subscriptions and reloads the campaign list, then
  /// says how each went.
  Future<void> _pullNow() async {
    final messenger = ScaffoldMessenger.of(context);
    PullOutcome outcome;
    try {
      outcome = await app.sync.pull();
    } catch (e, s) {
      // Without this a pull that throws says nothing at all: after a hot
      // reload that changed the app's state classes, say, which needs a hot
      // restart.
      reportError(e, s, reason: 'Pull now failed');
      outcome = PullOutcome.failed;
    }
    String campaigns;
    var listLoaded = true;
    try {
      final list = await fetchCampaigns(
        lang: app.language.code.value,
        forceRefresh: true,
      );
      campaigns = '${list.length} campaigns loaded.';
    } catch (e) {
      listLoaded = false;
      campaigns = 'Campaign list failed to load: $e';
    }
    await _countPending();
    final subscriptions = switch (outcome) {
      PullOutcome.done => 'Subscriptions pulled.',
      PullOutcome.alreadyRunning => 'A pull was already running.',
      PullOutcome.notRegistered =>
        'Not registered yet: no subscriptions to pull.',
      PullOutcome.offline => 'Server unreachable: subscriptions not pulled.',
      PullOutcome.credentialRejected =>
        'Server refused this device: registering again.',
      PullOutcome.accountDeleted => 'The account was deleted: clearing.',
      PullOutcome.failed => 'Subscriptions pull failed (see the log).',
    };
    final pulled =
        outcome == PullOutcome.done || outcome == PullOutcome.alreadyRunning;
    showNotice(
      messenger,
      '$subscriptions $campaigns',
      kind: pulled && listLoaded ? NoticeKind.success : NoticeKind.error,
    );
  }

  Future<void> _countPending() async {
    final count = await app.outbox.pendingCount();
    if (mounted) setState(() => _pending = count);
  }

  Future<void> _switch(String? baseHost) async {
    final messenger = ScaffoldMessenger.of(context);
    await switchServer(baseHost);
    showNotice(
      messenger,
      'Server changed and local data cleared. Close and reopen the app.',
      kind: NoticeKind.warning,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Section(
      title: 'Server',
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          ValueListenableBuilder(
            valueListenable: app.identity.state,
            builder: (_, identity, _) => HyphenatedText(
              'Using ${app.config.baseHost}'
              '${buildBaseHost == app.config.baseHost ? ' (build default)' : ''}\n'
              'Device: ${switch (identity) {
                Registered(:final deviceId) => deviceId,
                Unregistered() => 'not registered',
              }}\n'
              'Waiting to send: ${_pending ?? '…'}',
              style: AppTypography.bodySmall,
            ),
          ),
          Row(
            spacing: AppSpacing.md,
            children: [
              Expanded(
                child: ActionButton(
                  label: 'Send now',
                  onPressed: () async {
                    await app.outbox.retryNow();
                    await _countPending();
                  },
                ),
              ),
              Expanded(
                child: ActionButton(label: 'Pull now', onPressed: _pullNow),
              ),
            ],
          ),
          AppTextField(
            label: 'Base host',
            hint: 'prayer.tools, localhost:3031 or sample',
            controller: _host,
          ),
          ActionButton.fullWidth(
            label: 'Use this server',
            onPressed: () => _switch(_host.text.trim()),
          ),
          ActionButton.fullWidth(
            label: 'Use the build default ($buildBaseHost)',
            onPressed: () => _switch(null),
          ),
        ],
      ),
    );
  }
}

/// The notifications the phone holds, soonest first, behind a header that
/// opens them: iOS keeps at most [maxPendingNotifications], so this shows
/// which ones made the cut. Closed, it takes one line.
class _PendingReminders extends StatefulWidget {
  const _PendingReminders();

  @override
  State<_PendingReminders> createState() => _PendingRemindersState();
}

class _PendingRemindersState extends State<_PendingReminders> {
  bool _expanded = false;
  List<PendingReminder>? _pending;

  static final DateFormat _when = DateFormat('EEE d MMM HH:mm');

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final pending = await pendingReminders();
    if (mounted) setState(() => _pending = pending);
  }

  void _toggle() {
    setState(() => _expanded = !_expanded);
    // Opening it shows the phone's list as it is now.
    if (_expanded) _load();
  }

  @override
  Widget build(BuildContext context) {
    final pending = _pending;
    return FilterSection(
      title:
          'Pending reminders: '
          '${pending?.length ?? '…'} of $maxPendingNotifications',
      expanded: _expanded,
      onTap: _toggle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          if (pending != null && pending.isEmpty)
            HyphenatedText('None.', style: AppTypography.bodySmall),
          for (final r in pending ?? const <PendingReminder>[])
            HyphenatedText(
              '${r.at == null ? 'Time unknown' : _when.format(r.at!)}'
              ' · ${r.body ?? r.title ?? ''}'
              '${r.payload == null ? '' : ' (${r.payload})'}',
              style: AppTypography.bodySmall,
            ),
          ActionButton.fullWidth(label: 'Reload', onPressed: _load),
        ],
      ),
    );
  }
}
