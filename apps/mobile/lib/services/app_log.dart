import 'dart:developer' as developer;

import 'crash_reporting.dart';

/// Records a caught error: to the debug log, and to the crash reporter in
/// release builds that have one ([runWithCrashReporting]).
void reportError(Object error, StackTrace? stackTrace, {String? reason}) {
  developer.log(
    reason ?? 'error',
    name: 'app',
    error: error,
    stackTrace: stackTrace,
  );
  captureError(error, stackTrace, reason: reason);
}
