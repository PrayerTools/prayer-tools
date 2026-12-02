import 'dart:developer' as developer;

/// Records a caught error. DOXA sent these to Crashlytics; until crash
/// reporting is set up for Prayer.Tools they go to the debug log.
void reportError(Object error, StackTrace? stackTrace, {String? reason}) {
  developer.log(
    reason ?? 'error',
    name: 'app',
    error: error,
    stackTrace: stackTrace,
  );
}
