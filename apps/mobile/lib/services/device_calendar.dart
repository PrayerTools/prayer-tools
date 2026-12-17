import 'dart:io' show Platform;

import 'package:flutter/services.dart';

import '../models/prayer_time.dart';
import 'app_log.dart';
import 'reminder_schedule.dart';

const _channel = MethodChannel('tools.prayer.app/calendar');

/// The iCalendar rule [t] repeats by, or null for one that doesn't (chosen
/// dates). It ends with the prayer time, when that has an end.
String? recurrenceRuleOf(PrayerTime t) {
  if (t.kind == 'dates') return null;
  const days = ['SU', 'MO', 'TU', 'WE', 'TH', 'FR', 'SA'];
  final rule = switch (t.frequency) {
    'weekly' =>
      'FREQ=WEEKLY;BYDAY=${t.daysOfWeek.map((d) => days[d]).join(',')}',
    'monthly' when t.dayOfMonth != null =>
      'FREQ=MONTHLY;BYMONTHDAY=${t.dayOfMonth}',
    'monthly' => 'FREQ=MONTHLY;BYDAY=1${days[t.daysOfWeek.first]}',
    _ => 'FREQ=DAILY',
  };
  final last = lastOccurrence(t);
  if (last == null) return rule;
  final until = last.toUtc().toIso8601String().replaceAll(
    RegExp(r'[-:]|\.\d+'),
    '',
  );
  return '$rule;UNTIL=$until';
}

/// Opens the phone's own "new event" screen with [t] filled in, repeating as
/// it does, for the person to save in the calendar they choose. The app
/// never reads or writes the calendar itself, so a later change to the prayer
/// time doesn't change the event. [at] picks one of a prayer time's chosen
/// dates; otherwise the event starts at its next moment.
///
/// Returns false when the phone has no calendar to open.
Future<bool> addToCalendar(
  PrayerTime t, {
  required String title,
  String? url,
  DateTime? at,
}) async {
  final start = at ?? nextOccurrence(t, DateTime.now());
  if (start == null) return false;
  final end = start.add(Duration(minutes: t.durationMin ?? 15));
  try {
    return await _channel.invokeMethod<bool>('newEvent', {
          'title': title,
          'notes': ?url,
          'start': start.millisecondsSinceEpoch,
          'end': end.millisecondsSinceEpoch,
          'timezone': t.timezone,
          'rule': ?recurrenceRuleOf(t),
        }) ??
        false;
  } on PlatformException catch (e, s) {
    reportError(e, s, reason: 'calendar failed to open');
    return false;
  } on MissingPluginException {
    assert(!Platform.isIOS && !Platform.isAndroid, 'calendar channel missing');
    return false;
  }
}
