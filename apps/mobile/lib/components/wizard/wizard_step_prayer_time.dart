import 'package:material_ui/material_ui.dart';

import '../../models/prayer_time.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../services/wizard_controller.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../forms/checked_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import '../reminders/coverage_times_form.dart';
import '../reminders/exact_alarm_permission_prompt.dart';
import '../reminders/prayer_time_form.dart';
import '../signup/signup_details_step.dart';
import '../signup/signup_flow.dart';
import 'wizard_step_layout.dart';

/// Onboarding's last two steps: the prayer times for the campaign just
/// chosen, then who the person is and the champion's questions
/// ([SignupDetailsStep]), which can be skipped. Either way the campaign is
/// followed with those times, as everywhere else. The times have no Skip,
/// since a followed campaign always has a prayer time.
class WizardStepPrayerTime extends StatefulWidget {
  const WizardStepPrayerTime({super.key, required this.controller});

  final WizardController controller;

  @override
  State<WizardStepPrayerTime> createState() => _WizardStepPrayerTimeState();
}

class _WizardStepPrayerTimeState extends State<WizardStepPrayerTime> {
  List<PrayerTime>? _current;
  bool _saving = false;
  final _timesForm = GlobalKey<FormState>();

  void _continue() {
    if (checkFields(_timesForm) == null && _current != null) {
      widget.controller.timesChosen();
    }
  }

  Future<void> _save(Map<String, dynamic>? details) async {
    final times = _current;
    final campaign = widget.controller.chosenCampaign;
    if (times == null || campaign == null || _saving) return;
    _saving = true;
    try {
      final prompt = await savePrayerTimes(
        context,
        times,
        follow: campaign,
        details: details,
      );
      if (prompt && mounted) await showExactAlarmPermissionPrompt(context);
      if (!mounted) return;
      await widget.controller.complete(context, signedUpTo: campaign.slug);
    } finally {
      _saving = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final campaign = widget.controller.chosenCampaign;
    if (campaign == null) return const SizedBox.shrink();
    final details = widget.controller.step == WizardStep.details;
    final picker = usesCoveragePicker(campaign);
    return WizardStepLayout(
      content: [
        SignupFlow(
          times: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              H1(l.wizardPrayerTimeTitle, textAlign: TextAlign.center),
              HyphenatedText(
                l.wizardPrayerTimeBody(campaign.name),
                style: AppTypography.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: AppSpacing.xl),
              if (picker)
                CoverageTimesForm(
                  campaign: campaign,
                  steps: 3,
                  submitLabel: l.continueLabel,
                  onBack: widget.controller.back,
                  onSubmit: (times) async {
                    _current = times;
                    widget.controller.timesChosen();
                  },
                )
              else
                PrayerTimeForm(
                  formKey: _timesForm,
                  campaignKey: campaign.slug,
                  campaign: campaign,
                  title: '',
                  onChanged: (times) => setState(() => _current = times),
                ),
            ],
          ),
          details: details
              ? SignupDetailsStep(
                  campaign: campaign,
                  times: _current ?? const [],
                  onDone: _save,
                )
              : null,
        ),
      ],
      actions: (maxWidth) => picker || details
          ? const SizedBox.shrink()
          : ButtonBarWrap(
              maxWidth: maxWidth,
              leading: ActionButton(
                label: l.back,
                color: ActionButtonColor.white,
                isOutlined: true,
                onPressed: widget.controller.back,
              ),
              trailing: ActionButton(
                label: l.continueLabel,
                color: ActionButtonColor.secondary,
                onPressed: _continue,
              ),
            ),
    );
  }
}
