import 'package:mobile_prayer_tools/components/misc/titles.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../models/prayer_time.dart';
import '../../state/app_state.dart';
import '../../services/reminders_notifications.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../misc/hyphenated_text.dart';
import '../reminders/exact_alarm_permission_prompt.dart';
import '../reminders/reminder_form.dart';
import 'wizard_step_layout.dart';

class WizardStepReminder extends StatefulWidget {
  const WizardStepReminder({super.key, required this.controller});

  final WizardController controller;

  @override
  State<WizardStepReminder> createState() => _WizardStepReminderState();
}

class _WizardStepReminderState extends State<WizardStepReminder> {
  PrayerTime? _current;
  bool _saving = false;

  Future<void> _save() async {
    final r = _current;
    if (r == null || _saving) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    setState(() => _saving = true);
    try {
      // Capture before adding: is this the user's very first reminder?
      final wasFirstReminder = app.prayerTimes.value.isEmpty;
      final granted = await ensureNotificationPermission();
      await app.prayerTimes.add(r);
      if (!mounted) return;
      if (!granted) {
        messenger.showSnackBar(
          SnackBar(content: HyphenatedText(l.notificationsDisabledStatus)),
        );
      }
      if (await shouldPromptExactAlarms(
            wasFirstReminder: wasFirstReminder,
            notificationsGranted: granted,
          ) &&
          mounted) {
        await showExactAlarmPermissionPrompt(context);
      }
      if (!mounted) return;
      await widget.controller.complete(context);
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final canSave = _current != null && !_saving;
    return WizardStepLayout(
      content: [
        H1(l.wizardSetReminderTitle, textAlign: TextAlign.center),
        HyphenatedText(
          l.wizardSetReminderBody,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        ReminderForm(title: '', onChanged: (r) => setState(() => _current = r)),
      ],
      actions: (maxWidth) => ButtonBarWrap(
        maxWidth: maxWidth,
        leading: ActionButton(
          label: l.skip,
          color: ActionButtonColor.white,
          isOutlined: true,
          onPressed: _saving ? null : () => widget.controller.complete(context),
        ),
        trailing: ActionButton(
          label: l.save,
          color: ActionButtonColor.secondary,
          onPressed: canSave ? _save : null,
        ),
      ),
    );
  }
}
