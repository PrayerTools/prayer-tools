import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/db/app_database.dart';
import 'outbox.dart';

/// The app's one notifications switch. Off, this phone schedules no prayer
/// reminders and the server sends it no pushes (`notifications` on
/// `PATCH /v1/devices/me`). Prayer times and emails are untouched: pausing a
/// time and each site's emails have their own settings.
class NotificationsSetting {
  NotificationsSetting({required this._outbox, SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final Outbox _outbox;
  final SharedPreferencesAsync _prefs;

  static const _key = 'notifications_on';

  /// Whether notifications are on. On until the person turns them off.
  final ValueNotifier<bool> on = ValueNotifier(true);

  Future<void> load() async {
    on.value = await _prefs.getBool(_key) ?? true;
  }

  Future<void> set(bool value) async {
    if (on.value == value) return;
    on.value = value;
    await _prefs.setBool(_key, value);
    await _outbox.add(deviceQueue, OutboxKind.patchDevice, {
      'body': {'notifications': value},
    });
  }
}
