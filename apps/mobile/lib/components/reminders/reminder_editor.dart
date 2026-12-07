import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../models/prayer_time.dart';
import '../../state/app_state.dart';
import '../../services/reminders_notifications.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import 'exact_alarm_permission_prompt.dart';
import 'reminder_form.dart';
import '../misc/hyphenated_text.dart';

Future<void> showReminderEditor(
  BuildContext context, {
  PrayerTime? existing,
}) async {
  // The sheet pops with `true` when it just saved the user's first reminder and
  // we should nudge for exact-alarm permission. We show that prompt here — after
  // the sheet has closed — so the dialog lands on the reminders screen rather
  // than stacking over the closing sheet.
  final promptExactAlarms = await showModalBottomSheet<bool>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: context.palette.surface,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
    ),
    builder: (_) => _ReminderEditorSheet(existing: existing),
  );
  if (promptExactAlarms == true && context.mounted) {
    await showExactAlarmPermissionPrompt(context);
  }
}

class _ReminderEditorSheet extends StatelessWidget {
  const _ReminderEditorSheet({this.existing});

  final PrayerTime? existing;

  Future<void> _onSaved(BuildContext context, PrayerTime next) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    // Capture before adding: is this the user's very first reminder?
    final wasFirstReminder = existing == null && app.prayerTimes.value.isEmpty;
    final granted = await ensureNotificationPermission();
    if (existing == null) {
      await app.prayerTimes.add(next);
    } else {
      await app.prayerTimes.update(next);
    }
    if (!context.mounted) return;
    if (!granted) {
      messenger.showSnackBar(
        SnackBar(content: HyphenatedText(l.notificationsDisabledStatus)),
      );
    }
    final promptExactAlarms = await shouldPromptExactAlarms(
      wasFirstReminder: wasFirstReminder,
      notificationsGranted: granted,
    );
    if (!context.mounted) return;
    Navigator.of(context).pop(promptExactAlarms);
  }

  Future<void> _onDelete(BuildContext context) async {
    final r = existing;
    if (r == null) return;
    await app.prayerTimes.remove(r.id);
    if (context.mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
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
        child: ReminderForm(
          initial: existing,
          onSaved: (r) => _onSaved(context, r),
          onDelete: existing == null ? null : () => _onDelete(context),
        ),
      ),
    );
  }
}
