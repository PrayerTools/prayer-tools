import 'package:timezone/timezone.dart' as tz;

import '../models/prayer_time.dart';

/// The most notifications iOS keeps waiting for one app; past it, the
/// soonest 64 are kept and the rest silently dropped. Android allows more,
/// but one budget for both keeps them the same.
const int maxPendingNotifications = 64;

/// How far ahead reminders are worked out. The budget runs out sooner for
/// someone with many prayer times a day; reminders are worked out again on
/// every launch, resume and change.
const Duration reminderHorizon = Duration(days: 62);

/// One reminder to schedule: campaign [slug]'s prayer time at instant [at].
typedef UpcomingReminder = ({String slug, DateTime at});

/// The next reminders across every prayer time that reminds, soonest first,
/// at most [limit]: one notification each, at the moment the person prays
/// (decision on the 64-notification card). A prayer time's days, its start
/// and end dates and its zone follow the server's rules
/// (`packages/shared/src/schedule.ts`): daily, weekly, monthly on a day of
/// the month or on the first of a weekday, and lists of dates. Two prayer
/// times of one campaign at the same moment make one reminder.
List<UpcomingReminder> upcomingReminders(
  List<PrayerTime> all, {
  required bool Function(String campaignKey) isOpen,
  required DateTime now,
  int limit = maxPendingNotifications,
  Duration horizon = reminderHorizon,
}) {
  final until = now.add(horizon);
  final seen = <String>{};
  final out = <UpcomingReminder>[];
  for (final t in all) {
    if (!t.remind || t.paused || !isOpen(t.campaignKey)) continue;
    for (final at in _occurrences(t, now, until)) {
      if (seen.add('${t.campaignKey} ${at.millisecondsSinceEpoch}')) {
        out.add((slug: t.campaignKey, at: at));
      }
    }
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out.length > limit ? out.sublist(0, limit) : out;
}

/// [t]'s moments after [from] and before [until], as UTC instants.
Iterable<DateTime> _occurrences(
  PrayerTime t,
  DateTime from,
  DateTime until,
) sync* {
  if (t.kind == 'dates') {
    for (final d in t.dates) {
      final at = DateTime.tryParse(d)?.toUtc();
      if (at != null && at.isAfter(from) && at.isBefore(until)) yield at;
    }
    return;
  }
  final zone = timeZoneNamed(t.timezone);
  if (zone == null) return;
  final start = tz.TZDateTime.from(from, zone);
  final days = until.difference(from).inDays + 1;
  for (var i = 0; i <= days; i++) {
    // Noon, so adding days never lands on the wrong date across a clock
    // change.
    final day = tz.TZDateTime(zone, start.year, start.month, start.day + i, 12);
    final date = _isoDate(day);
    if (t.startsOn case final s? when date.compareTo(s) < 0) continue;
    if (t.endsOn case final e? when date.compareTo(e) > 0) return;
    if (!_fallsOn(t, day)) continue;
    final at = tz.TZDateTime(
      zone,
      day.year,
      day.month,
      day.day,
      t.hour,
      t.minute,
    ).toUtc();
    if (at.isAfter(from) && at.isBefore(until)) yield at;
  }
}

/// [t]'s first moment after [from], or null when it has none within a year.
DateTime? nextOccurrence(PrayerTime t, DateTime from) =>
    _occurrences(t, from, from.add(const Duration(days: 366))).firstOrNull;

/// [t]'s last moment, or null when it never ends (a recurring prayer time
/// without an end date) or has no moments at all.
DateTime? lastOccurrence(PrayerTime t) {
  if (t.kind == 'dates') {
    DateTime? last;
    for (final d in t.dates) {
      final at = DateTime.tryParse(d)?.toUtc();
      if (at != null && (last == null || at.isAfter(last))) last = at;
    }
    return last;
  }
  final end = t.endsOn == null ? null : DateTime.tryParse(t.endsOn!);
  if (end == null) return null;
  final zone = timeZoneNamed(t.timezone);
  if (zone == null) return null;
  // Back from the end date: five weeks hold every monthly pattern.
  for (var i = 0; i < 37; i++) {
    final day = tz.TZDateTime(zone, end.year, end.month, end.day - i, 12);
    if (t.startsOn case final s? when _isoDate(day).compareTo(s) < 0) {
      return null;
    }
    if (!_fallsOn(t, day)) continue;
    return tz.TZDateTime(
      zone,
      day.year,
      day.month,
      day.day,
      t.hour,
      t.minute,
    ).toUtc();
  }
  return null;
}

/// The time zone named [name], or null when the database doesn't know it.
/// `UTC`, the app's fallback when the phone can't say, isn't in it by that
/// name.
tz.Location? timeZoneNamed(String name) {
  if (name == 'UTC') return tz.UTC;
  try {
    return tz.getLocation(name);
  } catch (_) {
    return null;
  }
}

/// [at] on the clock of [zone] (an IANA name), or in UTC when it isn't known.
tz.TZDateTime timeIn(String zone, DateTime at) =>
    tz.TZDateTime.from(at, timeZoneNamed(zone) ?? tz.UTC);

/// Whether recurring prayer time [t] falls on [day] (in its own zone).
bool _fallsOn(PrayerTime t, DateTime day) => switch (t.frequency) {
  'daily' => true,
  'weekly' => t.weekdays?.contains(day.weekday) ?? false,
  'monthly' => switch (t.dayOfMonth) {
    final dom? => day.day == dom,
    null =>
      day.day <= 7 && t.daysOfWeek.map(dartWeekdayOf).contains(day.weekday),
  },
  _ => false,
};

String _isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';
