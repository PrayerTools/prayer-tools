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

import '../components/inputs/prayer_language_field.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/platform_link.dart';
import '../models/campaign.dart';
import '../services/campaign_names.dart';
import '../services/locale_controller.dart' show appLanguages;
import '../state/app_state.dart';
import '../state/identity.dart';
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
                const _PrayerLanguageSetting(),
                const SizedBox(height: AppSpacing.xl),
                const Divider(height: 1),
                ValueListenableBuilder<SignedInAccount?>(
                  valueListenable: app.identity.account,
                  builder: (context, account, _) => _SettingsLink(
                    title: l.accountSection,
                    subtitle: account?.email,
                    onTap: () => context.push('/settings/account'),
                  ),
                ),
                // Reminders moved here from the tab bar. Flagged the way
                // its tab used to be when reminders can't fire as set.
                ListenableBuilder(
                  listenable: Listenable.merge([
                    notificationsBlocked,
                    exactAlarmsBlocked,
                  ]),
                  builder: (context, _) => _SettingsLink(
                    title: l.prayerTimes,
                    warn:
                        notificationsBlocked.value || exactAlarmsBlocked.value,
                    onTap: () => context.push('/prayer-times'),
                  ),
                ),
                ListenableBuilder(
                  listenable: Listenable.merge([
                    notificationsBlocked,
                    app.notifications.on,
                  ]),
                  builder: (context, _) => _SettingsLink(
                    title: l.notifications,
                    warn:
                        notificationsBlocked.value ||
                        !app.notifications.on.value,
                    onTap: () => context.push('/settings/notifications'),
                  ),
                ),
                _SettingsLink(
                  title: l.pastCampaigns,
                  onTap: () => context.push('/settings/past-campaigns'),
                ),
                const Divider(height: 1),
                IfCanGive(
                  child: _SettingsLink(
                    title: l.giveToPrayerTools,
                    external: true,
                    onTap: () => openPlatformLink(context, (p) => p.donateUrl),
                  ),
                ),
                _SettingsLink(
                  title: l.privacyPolicy,
                  external: true,
                  onTap: () => openPlatformLink(context, (p) => p.privacyUrl),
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

/// A row that opens another settings page, flagged with a warning icon when
/// something there needs the user's attention, or, when [external], a page
/// in the browser.
class _SettingsLink extends StatelessWidget {
  const _SettingsLink({
    required this.title,
    required this.onTap,
    this.subtitle,
    this.warn = false,
    this.external = false,
  });

  final String title;
  final String? subtitle;
  final bool warn;
  final bool external;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: HyphenatedText(title),
      subtitle: subtitle == null ? null : Text(subtitle!),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (warn) ...[
            Icon(Icons.error, color: context.palette.warning, size: 20),
            const SizedBox(width: AppSpacing.xs),
          ],
          Icon(external ? Icons.open_in_new : Icons.chevron_right),
        ],
      ),
      onTap: onTap,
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

/// The app-wide language, chosen from every language the app is translated
/// into and every language the campaigns offer.
class _PrayerLanguageSetting extends StatelessWidget {
  const _PrayerLanguageSetting();

  /// Every language the app is translated into or any listed campaign
  /// offers, by name, and the current choice even if none of them has it.
  List<CampaignLanguage> _languages(String current) {
    final byCode = <String, CampaignLanguage>{
      for (final language in appLanguages) language.code: language,
      for (final c in knownCampaigns())
        for (final language in c.languages) language.code: language,
    };
    byCode.putIfAbsent(
      current,
      () => CampaignLanguage(code: current, name: current),
    );
    return byCode.values.toList()
      ..sort((a, b) => a.name.toLowerCase().compareTo(b.name.toLowerCase()));
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ValueListenableBuilder<String>(
      valueListenable: app.language.code,
      builder: (context, code, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.sm,
        children: [
          PrayerLanguageField(
            languages: _languages(code),
            value: code,
            onChanged: (value) async {
              if (value == null || value == code) return;
              await app.language.set(value);
              await app.track('language_switched');
            },
          ),
          HyphenatedText(l.prayerLanguageHint, style: AppTypography.caption),
        ],
      ),
    );
  }
}
