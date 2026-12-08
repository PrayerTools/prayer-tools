import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/prayer_time.dart';
import '../../services/campaign_names.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/campaign_theme.dart';
import '../inputs/select_field.dart';
import '../misc/hyphenated_text.dart';
import 'exact_alarm_permission_prompt.dart';
import 'prayer_time_form.dart';

/// Opens the prayer-time sheet, in one of four ways:
///
/// - with [existing], it edits that time, and can delete it;
/// - with [follow], a campaign not followed yet, it is the sign-up: saving
///   follows the campaign with the chosen times;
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
  final promptExactAlarms = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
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

  Future<void> _onSaved(List<PrayerTime> times) async {
    final prompt = await savePrayerTimes(
      context,
      times,
      follow: widget.follow,
      editing: widget.existing != null,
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
    final campaign = widget.follow;
    return Padding(
      padding: EdgeInsets.only(
        bottom: MediaQuery.of(context).viewInsets.bottom,
      ),
      child: SingleChildScrollView(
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
                brand: campaign?.brandColor ?? campaignBrandFor(key),
                child: PrayerTimeForm(
                  // A new campaign starts the times afresh: its days and
                  // lengths may differ, and a start-now one takes one time.
                  key: ValueKey(key),
                  campaignKey: key,
                  campaign: campaign,
                  initial: widget.existing,
                  title: campaign == null
                      ? null
                      : l.signUpToPray(campaign.name),
                  saveLabel: campaign == null ? null : l.signUp,
                  campaignField: _campaignField(l),
                  onSaved: _onSaved,
                  onDelete: widget.existing == null ? null : _onDelete,
                ),
              ),
      ),
    );
  }
}
