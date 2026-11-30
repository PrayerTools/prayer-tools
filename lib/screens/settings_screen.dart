import 'package:mobile_prayer_tools/components/inputs/theme_mode_selector.dart';
import 'package:mobile_prayer_tools/components/nav/details_nav_bar.dart';
import 'package:mobile_prayer_tools/components/nav/root_pop_scope.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:mobile_prayer_tools/services/reminders_notifications.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';

import '../components/misc/hyphenated_text.dart';
import '../theme/app_typography.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: l.settings,
        onBack: () => safeBack(context),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: PageContainer(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                HyphenatedText(l.appearance, style: AppTypography.titleMedium),
                const SizedBox(height: AppSpacing.md),
                const ThemeModeSelector(),
                const SizedBox(height: AppSpacing.xl),
                const Divider(height: 1),
                // Reminders moved here from the tab bar. Flagged the way
                // its tab used to be when reminders can't fire as set.
                ListenableBuilder(
                  listenable: Listenable.merge([
                    notificationsBlocked,
                    exactAlarmsBlocked,
                  ]),
                  builder: (context, _) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: HyphenatedText(l.reminders),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (notificationsBlocked.value ||
                            exactAlarmsBlocked.value) ...[
                          Icon(
                            Icons.error,
                            color: context.palette.warning,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => context.push('/reminders'),
                  ),
                ),
                ValueListenableBuilder<bool>(
                  valueListenable: notificationsBlocked,
                  builder: (context, blocked, _) => ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: HyphenatedText(l.notifications),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (blocked) ...[
                          Icon(
                            Icons.error,
                            color: context.palette.warning,
                            size: 20,
                          ),
                          const SizedBox(width: AppSpacing.xs),
                        ],
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                    onTap: () => context.push('/settings/notifications'),
                  ),
                ),
                const _VersionLabel(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// The app's version and build number, as the last line of the settings —
/// "Version 2.2.3 (37)" — so a tester can say exactly which build they have.
class _VersionLabel extends StatefulWidget {
  const _VersionLabel();

  @override
  State<_VersionLabel> createState() => _VersionLabelState();
}

class _VersionLabelState extends State<_VersionLabel> {
  final Future<PackageInfo> _info = PackageInfo.fromPlatform();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return FutureBuilder<PackageInfo>(
      future: _info,
      builder: (context, snapshot) {
        final info = snapshot.data;
        if (info == null) return const SizedBox.shrink();
        final build = info.buildNumber;
        return Padding(
          padding: const EdgeInsets.only(top: AppSpacing.md),
          child: Text(
            l.appVersion(
              build.isEmpty ? info.version : '${info.version} ($build)',
            ),
            textAlign: TextAlign.center,
            style: AppTypography.caption.copyWith(
              color: context.palette.text.withValues(alpha: 0.5),
            ),
          ),
        );
      },
    );
  }
}
