import 'dart:developer' as developer;

import 'package:app_settings/app_settings.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import 'app_log.dart';
import 'locale_controller.dart';
import '../models/prayer_time.dart';
import 'campaign_names.dart';
import 'campaign_renewal.dart';
import 'push_registration.dart' show pushPermissionGranted;
import 'reminder_schedule.dart';
import '../state/app_state.dart';

const String _androidChannelId = 'prayer_reminders';
const String _androidChannelName = 'Prayer Reminders';
const String _androidChannelDescription = 'Scheduled reminders to pray.';

/// How every reminder notification looks and sounds, on both platforms.
const NotificationDetails _reminderDetails = NotificationDetails(
  android: AndroidNotificationDetails(
    _androidChannelId,
    _androidChannelName,
    channelDescription: _androidChannelDescription,
    importance: Importance.high,
    priority: Priority.high,
  ),
  iOS: DarwinNotificationDetails(
    presentAlert: true,
    presentBadge: true,
    presentSound: true,
    // iOS only puts a badge on the app icon when a notification carries a
    // badge number — presentBadge alone does nothing without it. Local
    // notifications can't increment, so every reminder sets the badge to 1
    // ("something's waiting"); it's cleared when the app next opens
    // (see clearNotificationBadge, called from AppShell).
    badgeNumber: 1,
  ),
);

/// Exact alarms when the app may use them, so reminders fire at the chosen
/// minute; inexact otherwise, since asking for exact without the permission
/// throws and schedules nothing.
AndroidScheduleMode _scheduleMode({required bool canExact}) => canExact
    ? AndroidScheduleMode.exactAllowWhileIdle
    : AndroidScheduleMode.inexactAllowWhileIdle;

/// The prayer timer's end, on its own channels: one with sound and one
/// without, since an Android channel's sound can't change once made.
const String _timerChannelId = 'prayer_timer';
const String _timerSilentChannelId = 'prayer_timer_silent';
const String _timerChannelName = 'Prayer timer';
const String _timerChannelDescription = 'When the prayer timer ends.';

NotificationDetails _timerDetails({required bool sound}) => NotificationDetails(
  android: AndroidNotificationDetails(
    sound ? _timerChannelId : _timerSilentChannelId,
    _timerChannelName,
    channelDescription: _timerChannelDescription,
    importance: Importance.high,
    priority: Priority.high,
    playSound: sound,
  ),
  iOS: DarwinNotificationDetails(
    presentAlert: true,
    presentBanner: true,
    presentSound: sound,
  ),
);

final FlutterLocalNotificationsPlugin _plugin =
    FlutterLocalNotificationsPlugin();

/// Native bridge for clearing the iOS app-icon badge. flutter_local_notifications
/// can only *set* a badge (via [DarwinNotificationDetails.badgeNumber]); it has
/// no API to reset it, so the AppDelegate hosts a tiny `clearBadge` handler.
const MethodChannel _badgeChannel = MethodChannel('tools.prayer.app/badge');

/// Native → Dart channel over which the iOS AppDelegate forwards reminder
/// notification taps (see ios/Runner/AppDelegate.swift). Needed because, under
/// this app's UIScene / implicit-engine setup, flutter_local_notifications'
/// own tap callback never fires on iOS — the plugin isn't on the app-lifecycle
/// list FlutterAppDelegate forwards UNUserNotificationCenter events to.
const MethodChannel _notificationTapChannel = MethodChannel(
  'tools.prayer.app/notifications',
);

bool _initialized = false;

/// Notifier that publishes the payload of a tapped reminder notification.
/// The app shell listens to this and routes accordingly. Set to null after
/// the route has been consumed.
final ValueNotifier<String?> reminderTapPayload = ValueNotifier<String?>(null);

/// true when OS notification permission is denied — drives "needs attention"
/// badges on the Reminders tab and the Settings row.
final ValueNotifier<bool> notificationsBlocked = ValueNotifier<bool>(false);

/// true when the app can post notifications but cannot schedule *exact* alarms
/// (Android 12+ without the SCHEDULE_EXACT_ALARM permission). Reminders still
/// fire in this state, but via inexact scheduling so they may arrive several
/// minutes late — the reminders screen surfaces a warning offering to grant it.
/// Always false on iOS and Android < 12, where exact scheduling isn't gated.
final ValueNotifier<bool> exactAlarmsBlocked = ValueNotifier<bool>(false);

/// Refreshes [notificationsBlocked] from the current OS permission state.
Future<void> refreshNotificationsBlocked() async {
  notificationsBlocked.value = !(await notificationsAuthorized());
}

/// Refreshes [exactAlarmsBlocked] from the current OS permission state.
Future<void> refreshExactAlarmsBlocked() async {
  exactAlarmsBlocked.value = !(await exactAlarmsAuthorized());
}

/// Attempts to enable notifications. Tries a real permission request first: on a
/// device that hasn't been asked yet this shows the system popup (iOS and
/// Android 13+). If the user previously chose "Don't allow", the OS returns
/// without a dialog and we fall back to opening the app's notification settings
/// so they can flip it on manually. Returns whether permission is now granted,
/// and keeps [notificationsBlocked] in sync on the success path.
Future<bool> promptEnableNotifications() async {
  final granted = await ensureNotificationPermission();
  if (granted) {
    notificationsBlocked.value = false;
    return true;
  }
  await AppSettings.openAppSettings(type: AppSettingsType.notification);
  return false;
}

/// Clears the iOS app-icon badge left by a delivered reminder. Call when the
/// app comes to the foreground: opening the app means the user has "seen" the
/// waiting reminder. No-op on Android (launcher notification dots clear on their
/// own when the notification is tapped or dismissed) and on web.
Future<void> clearNotificationBadge() async {
  if (kIsWeb || defaultTargetPlatform != TargetPlatform.iOS) return;
  try {
    await _badgeChannel.invokeMethod<void>('clearBadge');
  } catch (e) {
    debugPrint('reminders_notifications: clearBadge failed: $e');
  }
}

@pragma('vm:entry-point')
void notificationTapBackground(NotificationResponse response) {
  // Top-level handler required by flutter_local_notifications. The app may not
  // be alive yet; routing is handled by the foreground listener once the app
  // is up. We seed the payload notifier so the foreground side picks it up.
  developer.log(
    'notificationTapBackground (bg isolate) fired: '
    'payload=${response.payload}, actionId=${response.actionId}',
    name: 'REMINDER_TAP',
  );
  reminderTapPayload.value = response.payload;
}

void _onTap(NotificationResponse response) {
  developer.log(
    '_onTap (foreground/warm-resume) fired: '
    'payload=${response.payload}, actionId=${response.actionId}, '
    'notifierBefore=${reminderTapPayload.value}',
    name: 'REMINDER_TAP',
  );
  reminderTapPayload.value = response.payload;
}

Future<void> initRemindersNotifications() async {
  if (_initialized) return;
  tz.initializeTimeZones();
  // tz.initializeTimeZones() leaves tz.local set to UTC; set it to the
  // device's actual zone so scheduled times match what the user picked.
  await _setLocalZone();

  const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
  // Don't request iOS permission here — we ask lazily on first reminder save.
  const iosInit = DarwinInitializationSettings(
    requestAlertPermission: false,
    requestBadgePermission: false,
    requestSoundPermission: false,
  );
  await _plugin.initialize(
    settings: const InitializationSettings(android: androidInit, iOS: iosInit),
    onDidReceiveNotificationResponse: _onTap,
    onDidReceiveBackgroundNotificationResponse: notificationTapBackground,
  );

  // Create the Android notification channel up-front. On Android 8+, posting
  // to a non-existent channel silently drops the notification.
  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  await android?.createNotificationChannel(
    const AndroidNotificationChannel(
      _androidChannelId,
      _androidChannelName,
      description: _androidChannelDescription,
      importance: Importance.high,
    ),
  );
  for (final (id, sound) in [
    (_timerChannelId, true),
    (_timerSilentChannelId, false),
  ]) {
    await android?.createNotificationChannel(
      AndroidNotificationChannel(
        id,
        _timerChannelName,
        description: _timerChannelDescription,
        importance: Importance.high,
        playSound: sound,
      ),
    );
  }

  // iOS bridge: the AppDelegate forwards notification taps here (see the doc on
  // [_notificationTapChannel]). Seed the same notifier the shell listens to, so
  // routing is identical to the plugin's own (Android) tap path.
  _notificationTapChannel.setMethodCallHandler((call) async {
    if (call.method == 'reminderTapped') {
      final payload = call.arguments as String?;
      developer.log(
        'native bridge reminderTapped: payload=$payload',
        name: 'REMINDER_TAP',
      );
      reminderTapPayload.value = payload;
    }
    return null;
  });

  // Cold-start: if the app was launched by tapping a notification, seed the
  // payload notifier so the shell can route once it's mounted.
  final launch = await _plugin.getNotificationAppLaunchDetails();
  developer.log(
    'getNotificationAppLaunchDetails: '
    'didLaunchApp=${launch?.didNotificationLaunchApp}, '
    'payload=${launch?.notificationResponse?.payload}',
    name: 'REMINDER_TAP',
  );
  if (launch?.didNotificationLaunchApp ?? false) {
    reminderTapPayload.value = launch?.notificationResponse?.payload;
  }

  // Reschedule when the user changes locale so notification copy follows,
  // and whenever prayer times or followed campaigns change.
  localeController.addListener(_rescheduleFromState);
  app.prayerTimes.state.addListener(_rescheduleFromState);
  app.campaigns.state.addListener(_rescheduleFromState);
  app.notifications.on.addListener(_rescheduleFromState);

  _initialized = true;
}

/// Points tz.local at the device's zone. Returns whether it changed.
Future<bool> _setLocalZone() async {
  try {
    final zone = await FlutterTimezone.getLocalTimezone();
    if (zone.identifier == tz.local.name) return false;
    tz.setLocalLocation(tz.getLocation(zone.identifier));
    return true;
  } catch (e) {
    debugPrint('reminders_notifications: failed to resolve local zone: $e');
    return false;
  }
}

/// The app came back to the foreground: when the phone has changed time
/// zone (travel), reminders move to the matching local times, since each
/// prayer time keeps the zone it was set in.
Future<void> refreshLocalTimezone() async {
  if (!_initialized) return;
  if (await _setLocalZone()) _rescheduleFromState();
}

/// Reschedules from the app's prayer times. Fire-and-forget: listeners are
/// sync, scheduling is async.
void _rescheduleFromState() {
  rescheduleAllReminders(app.prayerTimes.value);
}

/// Asks the OS for permission to post notifications. Returns whether the
/// permission is currently granted (after the prompt, if shown).
Future<bool> ensureNotificationPermission() async {
  if (!_initialized) await initRemindersNotifications();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    final granted = await android.requestNotificationsPermission();
    if (granted ?? false) await pushPermissionGranted();
    return granted ?? false;
  }

  final ios = _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  if (ios != null) {
    final granted = await ios.requestPermissions(
      alert: true,
      badge: true,
      sound: true,
    );
    if (granted ?? false) await pushPermissionGranted();
    return granted ?? false;
  }

  return true;
}

/// Returns whether notifications are currently authorised, WITHOUT prompting.
/// Used by the settings screen to show permission status; unlike
/// [ensureNotificationPermission] it never triggers a system dialog.
Future<bool> notificationsAuthorized() async {
  if (!_initialized) await initRemindersNotifications();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    return (await android.areNotificationsEnabled()) ?? false;
  }

  final ios = _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();
  if (ios != null) {
    return (await ios.checkPermissions())?.isEnabled ?? false;
  }

  return true;
}

/// Returns whether the app may schedule *exact* alarms, WITHOUT prompting.
/// Only Android 12+ gates this; the plugin reports true on older Android and on
/// platforms (iOS) where exact scheduling isn't permission-controlled, so a
/// false result specifically means "Android that needs SCHEDULE_EXACT_ALARM but
/// hasn't been granted it".
Future<bool> exactAlarmsAuthorized() async {
  if (!_initialized) await initRemindersNotifications();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    return (await android.canScheduleExactNotifications()) ?? true;
  }

  // iOS and other platforms deliver scheduled notifications at the set time
  // without an exact-alarm permission, so there is nothing to be blocked on.
  return true;
}

/// Sends the user to the system "Alarms & reminders" screen to grant the
/// SCHEDULE_EXACT_ALARM permission (no-op on iOS / Android < 12). Reschedules
/// afterwards so already-set reminders upgrade from inexact to exact timing,
/// and keeps [exactAlarmsBlocked] in sync. Returns whether exact alarms are now
/// permitted.
Future<bool> promptEnableExactAlarms() async {
  if (!_initialized) await initRemindersNotifications();

  final android = _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();
  if (android != null) {
    await android.requestExactAlarmsPermission();
  }

  final granted = await exactAlarmsAuthorized();
  exactAlarmsBlocked.value = !granted;
  if (granted) await rescheduleAllReminders(app.prayerTimes.value);
  return granted;
}

/// Cancels every scheduled notification and schedules the next reminders
/// across every prayer time that reminds and belongs to a campaign still
/// open: one notification per moment, soonest first, within the
/// [maxPendingNotifications] iOS keeps (see [upcomingReminders]). Daily,
/// weekly, monthly and date-list prayer times all get them, and each stops
/// at its prayer time's end. A prayer time set in another time zone fires
/// at the matching moment in the device's own.
///
/// Two campaigns at the same moment each get their own notification: each
/// names its campaign and opens its prayer.
///
/// Reminders are worked out again on every launch, resume and change, so
/// someone who doesn't open the app for longer than the soonest
/// [maxPendingNotifications] reminders cover stops getting them until they
/// do.
///
/// Runs one at a time: each call waits for the one before it, and a call that
/// a newer one has overtaken by the time its turn comes does nothing, since
/// the newer list supersedes it. Without this two runs interleave across their
/// awaits and an older run can schedule its stale reminders after a newer
/// run's cancelAll, so a reminder just turned off keeps firing.
Future<void> rescheduleAllReminders(List<PrayerTime> all) {
  final generation = ++_rescheduleGeneration;
  final run = _rescheduleQueue.then((_) async {
    if (generation != _rescheduleGeneration) return;
    await _rescheduleAllReminders(all);
  });
  // Keep the queue going after a failed run; the caller still sees the error.
  _rescheduleQueue = run.catchError((Object _) {});
  return run;
}

Future<void> _rescheduleQueue = Future<void>.value();
int _rescheduleGeneration = 0;

/// Reminder notifications take ids from here up, one per reminder; the
/// debug test notification has its own id far above.
const int _firstReminderId = 1;

/// The notifications the last run scheduled, by id, so [pendingReminders]
/// can say when each fires (the OS's pending list doesn't).
Map<int, DateTime> _scheduled = const {};

/// A notification waiting on the phone, for the Debug screen.
typedef PendingReminder = ({
  int id,
  String? title,
  String? body,
  String? payload,

  /// When it fires, if this run of the app scheduled it.
  DateTime? at,
});

/// The notifications the phone holds right now, soonest first. iOS keeps at
/// most [maxPendingNotifications].
Future<List<PendingReminder>> pendingReminders() async {
  if (!_initialized) await initRemindersNotifications();
  final pending = await _plugin.pendingNotificationRequests();
  final list = [
    for (final r in pending)
      (
        id: r.id,
        title: r.title,
        body: r.body,
        payload: r.payload,
        at: _scheduled[r.id],
      ),
  ];
  list.sort((a, b) {
    final x = a.at, y = b.at;
    if (x == null || y == null) return x == null ? (y == null ? 0 : 1) : -1;
    return x.compareTo(y);
  });
  return list;
}

Future<void> _rescheduleAllReminders(List<PrayerTime> all) async {
  if (!_initialized) await initRemindersNotifications();
  await _plugin.cancelAll();
  final scheduled = <int, DateTime>{};
  _scheduled = scheduled;

  final now = DateTime.now();
  // cancelAll took the prayer timer's end too.
  final timer = _timerEnd;
  if (timer != null && timer.at.isAfter(now)) {
    await _scheduleTimerEnd(timer);
  } else {
    _timerEnd = null;
  }
  // The app's notifications switch is off: no reminders or renewal notices.
  // The prayer timer the person just started still ends with its sound.
  if (!app.notifications.on.value) return;
  final renewals = _renewalNotices(all, now);
  final upcoming = upcomingReminders(
    all,
    isOpen: (key) => app.campaigns.value.bySlug(key)?.isOpen ?? false,
    now: now,
    limit:
        maxPendingNotifications - renewals.length - (_timerEnd == null ? 0 : 1),
  );
  if (upcoming.isEmpty && renewals.isEmpty) return;

  // Also refreshes the notifier, so the warning banner reflects reality.
  final canExact = await exactAlarmsAuthorized();
  exactAlarmsBlocked.value = !canExact;
  final scheduleMode = _scheduleMode(canExact: canExact);

  final l = currentStrings();
  final title = l.reminderNotificationTitle;

  for (final (i, reminder) in upcoming.indexed) {
    final id = _firstReminderId + i;
    // Naming the campaign is what makes a stack of same-minute reminders
    // readable; a reminder whose campaign has since been removed falls back
    // to the generic copy rather than showing a blank name.
    final name = app.campaigns.value.bySlug(reminder.slug)?.name;
    final body = name == null
        ? l.reminderNotificationBody
        : l.reminderNotificationBodyForGroup(name);
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: title,
        body: body,
        scheduledDate: tz.TZDateTime.from(reminder.at, tz.local),
        notificationDetails: _reminderDetails,
        androidScheduleMode: scheduleMode,
        // The tapped notification routes to this campaign's prayer, so the
        // slug travels with it.
        payload: reminder.slug,
      );
      scheduled[id] = reminder.at;
    } catch (e, s) {
      debugPrint('reminders_notifications: schedule failed for $id: $e');
      reportError(e, s, reason: 'reminder schedule failed');
    }
  }

  for (final (i, notice) in renewals.indexed) {
    final id = _firstReminderId + upcoming.length + i;
    final name = app.campaigns.value.bySlug(notice.slug)?.name ?? '';
    try {
      await _plugin.zonedSchedule(
        id: id,
        title: l.renewTitle(name),
        body: l.renewNotificationBody,
        scheduledDate: tz.TZDateTime.from(notice.at, tz.local),
        notificationDetails: _reminderDetails,
        androidScheduleMode: scheduleMode,
        payload: '$renewPayloadPrefix${notice.slug}',
      );
      scheduled[id] = notice.at;
    } catch (e, s) {
      reportError(e, s, reason: 'renewal notice schedule failed');
    }
  }
}

/// The prayer timer's end, while it runs: [title] is the campaign's name.
typedef TimerEnd = ({DateTime at, String title, String body, bool sound});

/// The running prayer timer's notification, kept so a reminder reschedule,
/// which cancels every notification, can put it back.
TimerEnd? _timerEnd;

/// The prayer timer's notification id, apart from the reminders' (which
/// count up from [_firstReminderId]) and the debug test's.
const int _timerNotificationId = 0x7ffffffe;

/// Tells the person when the prayer timer ends, with or without [TimerEnd.sound],
/// even when the phone is locked. Tapping it opens the Pray tab. Replaces
/// any earlier timer's.
Future<void> scheduleTimerEnd(TimerEnd end) async {
  if (!_initialized) await initRemindersNotifications();
  _timerEnd = end;
  await _scheduleTimerEnd(end);
}

Future<void> _scheduleTimerEnd(TimerEnd end) async {
  try {
    final canExact = await exactAlarmsAuthorized();
    await _plugin.zonedSchedule(
      id: _timerNotificationId,
      title: end.title,
      body: end.body,
      scheduledDate: tz.TZDateTime.from(end.at, tz.local),
      notificationDetails: _timerDetails(sound: end.sound),
      androidScheduleMode: _scheduleMode(canExact: canExact),
      payload: 'pray',
    );
  } catch (e, s) {
    reportError(e, s, reason: 'prayer timer notification failed');
  }
}

/// Takes back the prayer timer's notification: the timer was paused,
/// changed or left.
Future<void> cancelTimerEnd() async {
  if (_timerEnd == null) return;
  _timerEnd = null;
  if (!_initialized) return;
  await _plugin.cancel(id: _timerNotificationId);
}

/// A notification payload that opens Home, where the campaign after it
/// asks to sign up for more prayer times or leave.
const String renewPayloadPrefix = 'renew:';

/// A tap that opens Home: a push from the server (a thank-you, an
/// announcement).
const String openHomePayload = 'home';

/// A tap that opens a campaign's page, whose key follows: the push that says
/// a campaign runs again.
const String campaignPayloadPrefix = 'campaign:';

/// One notification for each ongoing campaign whose prayer times run out,
/// a day after the last one (see [campaignRunsOutAt]), while that is still
/// to come.
List<UpcomingReminder> _renewalNotices(List<PrayerTime> all, DateTime now) => [
  for (final g in app.campaigns.value.list)
    if (campaignRunsOutAt(g, all, campaign: knownCampaign(g.slug))
        case final last?)
      if (last.add(const Duration(days: 1)) case final at when at.isAfter(now))
        (slug: g.slug, at: at),
];

/// [t]'s time in the device's zone this week, or null when [t] is set in
/// the device's zone (or one that is the same time now).
({int weekday, int hour, int minute})? timeInDeviceZone(
  PrayerTime t, {
  tz.Location? local,
  DateTime? now,
}) {
  final weekday = t.weekdays?.firstOrNull ?? (now ?? DateTime.now()).weekday;
  final here = _inLocalZone(t, weekday, local: local, now: now);
  if (here.hour == t.hour && here.minute == t.minute) return null;
  return here;
}

/// [t]'s [weekday] and time, moved from [t]'s time zone into the device's.
/// Worked out for the coming week, so a time zone whose clocks change on a
/// different date than the device's is an hour out until the reminders are
/// next scheduled (on launch, on resume and on every change).
({int weekday, int hour, int minute}) _inLocalZone(
  PrayerTime t,
  int weekday, {
  tz.Location? local,
  DateTime? now,
}) {
  final same = (weekday: weekday, hour: t.hour, minute: t.minute);
  final to = local ?? tz.local;
  final from = timeZoneNamed(t.timezone);
  if (from == null || from.name == to.name) return same;
  final today = tz.TZDateTime.from(now ?? DateTime.now(), from);
  final offset = (weekday - today.weekday) % 7;
  final there = tz.TZDateTime(
    from,
    today.year,
    today.month,
    today.day + offset,
    t.hour,
    t.minute,
  );
  final here = tz.TZDateTime.from(there, to);
  return (weekday: here.weekday, hour: here.hour, minute: here.minute);
}

/// Fixed id for the debug test notification. Reminder ids count up from
/// [_firstReminderId], so the largest positive 32-bit id can never be one and
/// the test never replaces a real reminder. See
/// [scheduleTestReminderNotification].
const int _testNotificationId = 0x7fffffff;

/// DEBUG ONLY: schedules a one-off reminder-style notification [inSeconds] out
/// so the notification-tap → Pray-tab routing can be exercised without waiting
/// for a real scheduled reminder. Uses the exact same channel, details, and
/// `'pray'` payload as a genuine reminder, so the tap code path is identical.
/// Trigger it from the Debug screen, then background the app before it fires.
Future<void> scheduleTestReminderNotification({int inSeconds = 10}) async {
  if (!_initialized) await initRemindersNotifications();

  final l = currentStrings();

  final fireAt = tz.TZDateTime.now(tz.local).add(Duration(seconds: inSeconds));
  final canExact = await exactAlarmsAuthorized();
  await _plugin.zonedSchedule(
    id: _testNotificationId,
    title: l.reminderNotificationTitle,
    body: l.reminderNotificationBody,
    scheduledDate: fireAt,
    notificationDetails: _reminderDetails,
    androidScheduleMode: _scheduleMode(canExact: canExact),
    payload: 'pray',
  );
  developer.log(
    'scheduleTestReminderNotification: id=$_testNotificationId scheduled for '
    '$fireAt (in ${inSeconds}s), payload=pray',
    name: 'REMINDER_TAP',
  );
}
