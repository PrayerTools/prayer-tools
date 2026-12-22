import 'dart:convert';

import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/widgets.dart' show WidgetsFlutterBinding;
import 'package:flutter/services.dart' show rootBundle;
import 'package:sentry_flutter/sentry_flutter.dart';

import '../build_env.dart';

/// Where this machine's crash-reporting DSN lives: git-ignored, like the
/// Google sign-in config (see the README's Crash reports section).
const _configAsset = 'assets/config/crash_reporting.json';

Future<String> _loadDsn() async {
  try {
    final json = jsonDecode(
      await rootBundle.loadString(_configAsset),
    ) as Map<String, dynamic>;
    return (json['dsn'] as String? ?? '').trim();
  } catch (_) {
    return '';
  }
}

/// Runs the app, with crashes and [reportError]s sent to the crash
/// reporter (GlitchTip, through the Sentry SDK) in release builds that have
/// a DSN. Debug builds send nothing. Events carry the app version (the
/// SDK's release) and the site being prayed for ([setCrashReportSite]),
/// never the device credential, a push id or prayer content.
Future<void> runWithCrashReporting(Future<void> Function() appRunner) async {
  // The DSN is an asset, and assets can't be read before the binding is up:
  // without this the read fails, quietly, and nothing is ever reported.
  WidgetsFlutterBinding.ensureInitialized();
  final dsn = kDebugMode ? '' : await _loadDsn();
  if (dsn.isEmpty) return appRunner();
  await SentryFlutter.init((options) {
    options
      ..dsn = dsn
      ..environment = isProductionBuild ? 'production' : 'testing'
      // Crashes and errors only, no performance tracing.
      ..tracesSampleRate = null
      // GlitchTip doesn't support sessions.
      ..enableAutoSessionTracking = false
      ..sendDefaultPii = false
      ..attachScreenshot = false
      ..attachViewHierarchy = false
      ..beforeBreadcrumb = _withoutRequests;
  }, appRunner: appRunner);
}

/// Requests can carry the credential or prayer text, so they never become
/// breadcrumbs.
Breadcrumb? _withoutRequests(Breadcrumb? crumb, Hint hint) =>
    crumb?.category == 'http' ? null : crumb;

/// Tags later events with the site of the campaign being prayed for.
void setCrashReportSite(String? siteSlug) {
  if (!Sentry.isEnabled) return;
  Sentry.configureScope((scope) => scope.setTag('site', siteSlug ?? 'none'));
}

/// Sends a caught error to the crash reporter, when it is on.
void captureError(Object error, StackTrace? stackTrace, {String? reason}) {
  if (!Sentry.isEnabled) return;
  Sentry.captureException(
    error,
    stackTrace: stackTrace,
    withScope: (scope) {
      if (reason != null) scope.setTag('reason', reason);
    },
  );
}
