import 'package:flutter/foundation.dart' show kDebugMode;

/// Set by `--dart-define=APP_ENV=production` for Play / App Store production
/// releases (fastlane's `deploy track:production` passes it).
const bool isProductionBuild =
    String.fromEnvironment('APP_ENV') == 'production';

/// Whether the Gallery and Debug screens exist in this build: always in debug,
/// and in release builds for internal testing, but never in production. A
/// compile-time constant, so production builds drop the screens entirely.
const bool showDevTools = kDebugMode || !isProductionBuild;
