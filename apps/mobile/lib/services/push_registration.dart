import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:onesignal_flutter/onesignal_flutter.dart';

import '../build_env.dart';
import '../state/app_state.dart';
import 'app_log.dart';
import '../models/campaign.dart' show campaignKey;
import 'reminders_notifications.dart'
    show campaignPayloadPrefix, openHomePayload, reminderTapPayload;

/// This machine's OneSignal app ids, one per environment: git-ignored, like
/// the Google sign-in config (see the README's Push notifications section).
const _configAsset = 'assets/config/push.json';

bool _started = false;

Future<String> _appId() async {
  try {
    final json = jsonDecode(
      await rootBundle.loadString(_configAsset),
    ) as Map<String, dynamic>;
    final key = isProductionBuild ? 'production' : 'testing';
    return (json[key] as String? ?? '').trim();
  } catch (_) {
    return '';
  }
}

/// Starts OneSignal, which delivers the server's push notifications (a
/// campaign's thank-you when it ends, the notice that it runs again, a
/// champion's announcements); prayer
/// reminders stay local notifications. The phone's push subscription id goes
/// to the server ([AppState.setPushId]) now and whenever it changes. A tap on
/// one of these pushes opens Home, the campaign that runs again, or the
/// prayer of one the person has gone quiet in. Nothing happens in a build without an app
/// id.
Future<void> startPushNotifications() async {
  if (_started) return;
  final appId = await _appId();
  if (appId.isEmpty) return;
  _started = true;
  try {
    final started = OneSignal.initialize(appId);
    OneSignal.User.pushSubscription.addObserver(
      (state) => app.setPushId(state.current.id),
    );
    OneSignal.Notifications.addClickListener(
      (event) => reminderTapPayload.value = pushTapPayload(
        event.notification.additionalData,
      ),
    );
    // The subscription id is null until this finishes, even on a phone that
    // subscribed on an earlier launch.
    await started;
    await app.setPushId(OneSignal.User.pushSubscription.id);
  } catch (e, s) {
    reportError(e, s, reason: 'push notifications failed to start');
  }
}

/// What a tap on a push with this [data] opens.
String pushTapPayload(Map<String, dynamic>? data) {
  if (data case {
    'kind': 'runs_again',
    'site_slug': final String site,
    'campaign_slug': final String campaign,
  }) {
    return '$campaignPayloadPrefix${campaignKey(site, campaign)}';
  }
  // "Are you still praying?" opens the campaign's prayer, as a reminder does.
  if (data case {
    'kind': 'checkin',
    'site_slug': final String site,
    'campaign_slug': final String campaign,
  }) {
    return campaignKey(site, campaign);
  }
  return openHomePayload;
}

/// After the phone was reset (sign-out): its new anonymous account is told
/// the push id again.
Future<void> resendPushId() async {
  if (!_started) return;
  await app.setPushId(OneSignal.User.pushSubscription.id);
}

/// The person allowed notifications (for their prayer reminders): lets
/// OneSignal register this phone too. No second prompt: the system has
/// already answered.
Future<void> pushPermissionGranted() async {
  if (!_started) return;
  try {
    await OneSignal.Notifications.requestPermission(false);
    await OneSignal.User.pushSubscription.optIn();
  } catch (e, s) {
    reportError(e, s, reason: 'push registration failed');
  }
}
