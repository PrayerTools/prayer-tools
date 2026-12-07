import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/titles.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart';
import '../components/notifications/watches_notification_permission.dart';
import '../strings/app_strings.dart';
import '../layouts/page_scaffold.dart';
import '../services/reminders_notifications.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';

/// Settings subpage that reports whether OS notification permission is granted
/// and, when it isn't, explains why reminders won't fire and offers a shortcut
/// to the system settings to turn them on.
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
            child: notificationsGranted == null
                ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Padding(
                        padding: EdgeInsets.all(AppSpacing.xxl),
                        child: CircularProgressIndicator(),
                      ),
                    ],
                  )
                : (notificationsGranted! ? _buildGranted(l) : _buildDenied(l)),
          ),
        ),
      ),
    );
  }

  Widget _buildGranted(AppStrings l) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _StatusHeading(
          icon: Icons.check_circle,
          color: context.palette.secondary,
          text: l.notificationsEnabled,
        ),
        const SizedBox(height: AppSpacing.lg),
        HyphenatedText(
          l.notificationsEnabledStatus,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildDenied(AppStrings l) {
    return Column(
      mainAxisAlignment: MainAxisAlignment.center,
      crossAxisAlignment: CrossAxisAlignment.center,
      children: [
        _StatusHeading(
          icon: Icons.notifications_off,
          color: context.palette.warning,
          text: l.notificationsDisabled,
        ),
        const SizedBox(height: AppSpacing.lg),
        HyphenatedText(
          l.notificationsDisabledStatus,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.md),
        HyphenatedText(
          l.notificationsHowToEnable,
          style: AppTypography.bodySmall,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xxl),
        ActionButton.fullWidth(
          label: l.openSettings,
          color: ActionButtonColor.secondary,
          onPressed: _onEnable,
        ),
      ],
    );
  }
}

/// The permission's state as a heading, with an icon in [color] before it.
class _StatusHeading extends StatelessWidget {
  const _StatusHeading({
    required this.icon,
    required this.color,
    required this.text,
  });

  final IconData icon;
  final Color color;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        Icon(icon, color: color, size: 28),
        const SizedBox(width: AppSpacing.sm),
        Flexible(child: H2(text, textAlign: TextAlign.center)),
      ],
    );
  }
}
