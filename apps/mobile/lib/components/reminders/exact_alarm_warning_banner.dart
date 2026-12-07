import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../services/reminders_notifications.dart';
import '../misc/warning_banner.dart';

/// Warning shown on the reminders screen when notifications are allowed but the
/// app can't schedule *exact* alarms (Android 12+ without SCHEDULE_EXACT_ALARM).
/// Reminders still fire in this state, just up to several minutes late, so this
/// explains the consequence and offers a button that opens the system
/// "Alarms & reminders" screen to grant precise timing.
///
/// Self-hiding: renders nothing while exact alarms are permitted (including on
/// iOS and Android < 12, where the permission doesn't apply), so callers can
/// drop it in unconditionally.
class ExactAlarmWarningBanner extends StatelessWidget {
  const ExactAlarmWarningBanner({super.key});

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: exactAlarmsBlocked,
      builder: (context, blocked, _) =>
          blocked ? const _Banner() : const SizedBox.shrink(),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return WarningBanner(
      icon: Icons.alarm_off,
      message: l.exactAlarmsDisabledStatus,
      actionLabel: l.allowExactAlarms,
      onAction: promptEnableExactAlarms,
    );
  }
}
