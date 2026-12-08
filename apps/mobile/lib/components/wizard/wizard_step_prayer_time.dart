import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../services/wizard_controller.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import '../reminders/exact_alarm_permission_prompt.dart';
import '../reminders/prayer_time_form.dart';
import 'wizard_step_layout.dart';

/// Onboarding's last step: the prayer time for the campaign just chosen.
/// Signing up follows the campaign with it, as everywhere else; there is no
/// Skip, since a followed campaign always has a prayer time. Back returns to
/// the list.
class WizardStepPrayerTime extends StatefulWidget {
  const WizardStepPrayerTime({super.key, required this.controller});

  final WizardController controller;

  @override
  State<WizardStepPrayerTime> createState() => _WizardStepPrayerTimeState();
}

class _WizardStepPrayerTimeState extends State<WizardStepPrayerTime> {
  List<PrayerTime>? _current;
  bool _saving = false;

  Future<void> _save() async {
    final times = _current;
    final campaign = widget.controller.chosenCampaign;
    if (times == null || campaign == null || _saving) return;
    setState(() => _saving = true);
    try {
      final prompt = await savePrayerTimes(context, times, follow: campaign);
      if (prompt && mounted) await showExactAlarmPermissionPrompt(context);
      if (!mounted) return;
      await widget.controller.complete(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final campaign = widget.controller.chosenCampaign;
    if (campaign == null) return const SizedBox.shrink();
    return WizardStepLayout(
      content: [
        H1(l.wizardPrayerTimeTitle, textAlign: TextAlign.center),
        HyphenatedText(
          l.wizardPrayerTimeBody(campaign.name),
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        PrayerTimeForm(
          campaignKey: campaign.slug,
          campaign: campaign,
          title: '',
          onChanged: (times) => setState(() => _current = times),
        ),
      ],
      actions: (maxWidth) => ButtonBarWrap(
        maxWidth: maxWidth,
        leading: ActionButton(
          label: l.back,
          color: ActionButtonColor.white,
          isOutlined: true,
          onPressed: _saving ? null : widget.controller.back,
        ),
        trailing: ActionButton(
          label: l.signUp,
          color: ActionButtonColor.secondary,
          onPressed: _current != null && !_saving ? _save : null,
        ),
      ),
    );
  }
}
