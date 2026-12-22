import 'package:material_ui/material_ui.dart';

import '../nav/form_sheet.dart';
import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_names.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/campaign_theme.dart';
import '../inputs/select_field.dart';
import '../misc/hyphenated_text.dart';
import '../signup/signup_details_step.dart';
import '../signup/signup_flow.dart';
import 'chosen_dates_view.dart';
import 'coverage_times_form.dart';
import 'exact_alarm_permission_prompt.dart';
import 'prayer_time_form.dart';

/// Opens the prayer-time sheet, in one of four ways:
///
/// - with [existing], it edits that time, and can delete it;
/// - with [follow], a campaign not followed yet, it is the sign-up: a second
///   step asks who the person is and the champion's questions
///   ([SignupDetailsStep]), and finishing or skipping it follows the campaign
///   with the chosen times;
/// - with [campaignKey] alone, it adds times to that followed campaign;
/// - with none of them (the Prayer times screen's add button), it asks which
///   campaign first, among those that can take a new time.
///
/// Returns true when something was saved.
Future<bool> showPrayerTimeSheet(
  BuildContext context, {
  String? campaignKey,
  Campaign? follow,
  PrayerTime? existing,
}) async {
  // Pops with whether to nudge for exact alarms, or null when nothing was
  // saved. The nudge comes after the sheet has closed, so the dialog lands on
  // the page underneath rather than stacking over the closing sheet.
  final promptExactAlarms = await showFormSheet<bool>(
    context,
    builder: (_) => _PrayerTimeSheet(
      campaignKey: campaignKey ?? existing?.campaignKey ?? follow?.slug,
      follow: follow,
      existing: existing,
    ),
  );
  if (promptExactAlarms == true && context.mounted) {
    await showExactAlarmPermissionPrompt(context);
  }
  return promptExactAlarms != null;
}

class _PrayerTimeSheet extends StatefulWidget {
  const _PrayerTimeSheet({this.campaignKey, this.follow, this.existing});

  /// Null when the person chooses the campaign in the sheet.
  final String? campaignKey;
  final Campaign? follow;
  final PrayerTime? existing;

  @override
  State<_PrayerTimeSheet> createState() => _PrayerTimeSheetState();
}

class _PrayerTimeSheetState extends State<_PrayerTimeSheet> {
  /// The campaigns to choose from; empty when the campaign is given.
  late final List<SubscribedCampaign> _choices = widget.campaignKey != null
      ? const []
      : app.prayerTimes.campaignsTakingNewTimes();

  /// The campaign the times are for: the one given, or the active campaign
  /// when it can be chosen, otherwise the first that can.
  late String? _key =
      widget.campaignKey ??
      [
        for (final g in _choices)
          if (g.slug == app.campaigns.active?.slug) g.slug,
      ].firstOrNull ??
      _choices.firstOrNull?.slug;

  /// The times chosen in the first step of a sign-up, while its second step
  /// shows; null in the first.
  List<PrayerTime>? _chosen;

  /// Scrolls each new step to its top. A key on the scroll view would do it
  /// too, but would rebuild the first step, losing the times chosen in it.
  final _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  void _toStep(List<PrayerTime>? chosen) {
    setState(() => _chosen = chosen);
    if (_scroll.hasClients) _scroll.jumpTo(0);
  }

  Future<void> _onSaved(List<PrayerTime> times) async {
    if (widget.follow != null) {
      _toStep(times);
      return;
    }
    final prompt = await savePrayerTimes(
      context,
      times,
      editing: widget.existing != null,
    );
    if (mounted) Navigator.of(context).pop(prompt);
  }

  Future<void> _signUp(Map<String, dynamic>? details) async {
    final prompt = await savePrayerTimes(
      context,
      _chosen!,
      follow: widget.follow,
      details: details,
    );
    if (mounted) Navigator.of(context).pop(prompt);
  }

  Future<void> _onDelete() async {
    final t = widget.existing;
    if (t == null) return;
    if (await deletePrayerTimeFlow(context, t) && mounted) {
      Navigator.of(context).pop(false);
    }
  }

  /// The choice of campaign, when there is one to make.
  Widget? _campaignField(AppStrings l) {
    if (_choices.length < 2) return null;
    return SelectField<String>(
      label: l.reminderCampaign,
      value: _key,
      items: [
        for (final g in _choices)
          DropdownMenuItem(value: g.slug, child: HyphenatedText(g.name)),
      ],
      onChanged: (v) {
        if (v != null) setState(() => _key = v);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final key = _key;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
        controller: _scroll,
        padding: const EdgeInsets.fromLTRB(
          AppSpacing.xxl,
          AppSpacing.xl,
          AppSpacing.xxl,
          AppSpacing.xxl,
        ),
        child: key == null
            ? const SizedBox.shrink()
            // In the campaign's colours, as on its own page, changing with
            // the choice of campaign.
            : CampaignTheme(
                brand: widget.follow?.brandColor ?? campaignBrandFor(key),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  spacing: AppSpacing.lg,
                  children: [
                    SignupFlow(
                      times: _times(l, key),
                      details: _chosen == null
                          ? null
                          : SignupDetailsStep(
                              campaign: widget.follow!,
                              times: _chosen!,
                              onDone: _signUp,
                              onBack: () => _toStep(null),
                            ),
                    ),
                    // Cancel as well as a swipe: once the form is taller
                    // than the screen (the keyboard up, or its errors
                    // showing), a swipe down scrolls it instead of closing
                    // the sheet. Below every step, so the steps, shared
                    // with the wizard, keep their own buttons.
                    TextButton(
                      onPressed: () => closeFormSheet<bool?>(context, null),
                      child: Text(l.cancel),
                    ),
                  ],
                ),
              ),
      ),
    );
  }

  Widget _times(AppStrings l, String key) {
    final follow = widget.follow;
    final existing = widget.existing;
    final campaign = follow ?? knownCampaign(key);
    if (existing != null && existing.kind == 'dates') {
      return ChosenDatesView(
        time: existing,
        campaignName: app.campaigns.value.bySlug(key)?.name ?? '',
        onDelete: _onDelete,
      );
    }
    if (existing == null && usesCoveragePicker(campaign)) {
      return Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.xl,
        children: [
          ?_campaignField(l),
          CoverageTimesForm(
            key: ValueKey(key),
            campaign: campaign!,
            steps: follow == null ? 2 : 3,
            submitLabel: follow == null ? l.save : l.continueLabel,
            onSubmit: _onSaved,
          ),
        ],
      );
    }
    return PrayerTimeForm(
      // A new campaign starts the times afresh: its days and
      // lengths may differ, and a start-now one takes one time.
      key: ValueKey(key),
      campaignKey: key,
      campaign: follow,
      initial: existing,
      title: follow == null ? null : l.signUpToPray(follow.name),
      saveLabel: follow == null ? null : l.continueLabel,
      campaignField: _campaignField(l),
      onSaved: _onSaved,
      onDelete: existing == null ? null : _onDelete,
    );
  }
}
