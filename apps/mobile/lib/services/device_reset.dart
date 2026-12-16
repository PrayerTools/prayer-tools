import 'package:material_ui/material_ui.dart' show ThemeMode;

import '../data/memory_cache.dart';
import '../state/app_state.dart';
import 'image_cache_manager.dart';
import 'push_registration.dart';
import 'referral_controller.dart';
import 'social_sign_in.dart';
import 'theme_mode_controller.dart';
import 'wizard_completion_controller.dart';

/// Makes the phone a fresh install: forgets the account, campaigns, prayer
/// times (their reminders stop with them), settings and loaded data, and
/// sends the person back to onboarding. [signOut] asks the server to forget
/// the phone first (see [AppState.signOut]); otherwise the server isn't
/// told, as for the Debug screen's reset.
Future<void> resetDevice({bool signOut = false}) async {
  if (signOut) {
    await app.signOut();
  } else {
    await app.reset();
  }
  await _clearTheRest();
}

/// Deletes the account on the server (see [AppState.deleteAccount]), then
/// makes the phone a fresh install as [resetDevice] does. Returns why the
/// account stays, or null when it went. Changes nothing when the server
/// can't be reached.
Future<String?> deleteAccountAndReset() async {
  final kept = await app.deleteAccount();
  await _clearTheRest();
  return kept;
}

/// What the phone keeps outside the app's database and settings.
Future<void> _clearTheRest() async {
  await Future.wait([
    clearReferredCampaign(),
    setThemeMode(ThemeMode.system),
    AppImageCacheManager.clear(),
    signOutOfProviders(),
  ]);
  clearMemoryCache();
  await clearWizardCompleted();
  await resendPushId();
}
