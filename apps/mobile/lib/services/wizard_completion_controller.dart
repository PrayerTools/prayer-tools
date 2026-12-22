import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _storageKey = 'wizard_completed';

final ValueNotifier<bool> wizardCompletedController = ValueNotifier<bool>(
  false,
);

/// The campaign signed up to in the wizard that just ended, until Home has
/// said so. The wizard can't: ending it takes its screen away.
String? signedUpInWizard;

Future<void> loadWizardCompleted() async {
  final prefs = SharedPreferencesAsync();
  wizardCompletedController.value = await prefs.getBool(_storageKey) ?? false;
}

Future<void> markWizardCompleted() async {
  wizardCompletedController.value = true;
  final prefs = SharedPreferencesAsync();
  await prefs.setBool(_storageKey, true);
}

Future<void> clearWizardCompleted() async {
  wizardCompletedController.value = false;
  final prefs = SharedPreferencesAsync();
  await prefs.remove(_storageKey);
}
