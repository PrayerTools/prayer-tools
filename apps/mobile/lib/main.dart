import 'dart:async';
import 'dart:ui' show PlatformDispatcher;

import 'package:material_ui/material_ui.dart';

import 'components/misc/screen_capture.dart';
import 'components/misc/splash_transition.dart';
import 'config/server_config.dart';
import 'router.dart';
import 'services/prayer_time_sort.dart';
import 'services/push_registration.dart';
import 'services/campaigns_service.dart';
import 'services/crash_reporting.dart';
import 'services/device_reset.dart';
import 'services/locale_controller.dart';
import 'services/pray_override_controller.dart';
import 'services/referral_controller.dart';
import 'services/reminders_notifications.dart';
import 'state/app_state.dart';
import 'screens/renew_campaign_screen.dart' show loadRenewPrompted;
import 'services/home_layout.dart';
import 'services/theme_mode_controller.dart';
import 'services/wizard_completion_controller.dart';
import 'strings/app_strings.dart';
import 'theme/app_theme.dart';

Future<void> main() => runWithCrashReporting(_start);

Future<void> _start() async {
  WidgetsFlutterBinding.ensureInitialized();
  await loadWizardCompleted();
  app = await AppState.create(
    config: await loadServerConfig(),
    onboarded: () => wizardCompletedController.value,
    deviceLanguage: PlatformDispatcher.instance.locale.languageCode,
  );
  // The person deleted their account on the web or on another phone: this
  // one becomes a fresh install too, rather than sending everything back.
  app.sync.onAccountDeleted = resetDevice;
  await initRemindersNotifications();
  await Future.wait([
    loadLocale(app.language.code.value),
    loadThemeMode(),
    loadReferredCampaign(),
    loadPrayerTimeSort(),
    homeLayout.load(),
    loadRenewPrompted(),
  ]);
  // Names and brand colours for every campaign, so the Pray tab and home
  // cards are themed from their first frame.
  await warmCampaignCaches(lang: app.language.code.value);
  // The app's text follows the one language setting.
  app.language.code.addListener(() => loadLocale(app.language.code.value));
  await rescheduleAllReminders(app.prayerTimes.value);
  // Revert the Pray tab to the user's own selection once they leave it after a
  // `/<slug>/prayer` deep link.
  attachPrayOverrideAutoClear();
  // Crash reports say which site the person was praying for.
  void tagSite() => setCrashReportSite(app.campaigns.value.active?.siteSlug);
  tagSite();
  app.campaigns.state.addListener(tagSite);
  runApp(const PrayerToolsApp());
  unawaited(startPushNotifications());
  // Send what's waiting, pull the server's view and store the week ahead,
  // after the first frame rather than before it.
  unawaited(app.track('app_open'));
  unawaited(app.resumed());
}

class PrayerToolsApp extends StatelessWidget {
  const PrayerToolsApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Listenable.merge([themeModeController, localeController]),
      builder: (context, _) =>
          _app(themeModeController.value, localeController.value),
    );
  }

  Widget _app(ThemeMode mode, Locale locale) {
    return MaterialApp.router(
      onGenerateTitle: (context) => AppStrings.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: mode,
      routerConfig: appRouter,
      localizationsDelegates: appLocalizationsDelegates,
      supportedLocales: appLocales,
      locale: locale,
      // The splash sits over everything, as the launch screen it continues
      // did.
      // The capture boundary sits under it, so a feedback screenshot shows
      // the app, not the splash.
      builder: (context, child) => SplashTransition(
        child: ScreenCaptureBoundary(child: child ?? const SizedBox.shrink()),
      ),
    );
  }
}
