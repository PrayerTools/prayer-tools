import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/reminder_schedule.dart';
import 'package:mobile_prayer_tools/services/reminders_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

PrayerTime _time({
  String id = 't',
  String campaign = 'pray-paris~2027',
  String zone = 'Europe/Paris',
  String time = '08:00',
  String kind = 'recurring',
  String? frequency = 'weekly',
  List<int> days = const [1],
  int? dayOfMonth,
  List<String> dates = const [],
  String? startsOn,
  String? endsOn,
  bool paused = false,
}) => PrayerTime(
  id: id,
  campaignKey: campaign,
  time: time,
  timezone: zone,
  kind: kind,
  frequency: frequency,
  daysOfWeek: days,
  dayOfMonth: dayOfMonth,
  dates: dates,
  startsOn: startsOn,
  endsOn: endsOn,
  paused: paused,
);

void main() {
  setUpAll(tz_data.initializeTimeZones);

  // Wednesday 6 January 2027, midnight UTC.
  final now = DateTime.utc(2027, 1, 6);

  List<UpcomingReminder> upcoming(
    List<PrayerTime> all, {
    int limit = maxPendingNotifications,
    DateTime? at,
  }) => upcomingReminders(
    all,
    isOpen: (key) => key != 'closed~1',
    now: at ?? now,
    limit: limit,
  );

  test(
    'zones the database keeps as links (Amsterdam, Accra) get reminders',
    () {
      for (final zone in [
        'Europe/Amsterdam',
        'Africa/Accra',
        'Asia/Kuala_Lumpur',
      ]) {
        expect(timeZoneNamed(zone), isNotNull, reason: zone);
        expect(upcoming([_time(zone: zone)]), isNotEmpty, reason: zone);
      }
    },
  );

  test('a paused or closed prayer time gets none', () {
    expect(upcoming([_time(paused: true)]), isEmpty);
    expect(upcoming([_time(campaign: 'closed~1')]), isEmpty);
    expect(upcoming([_time()]), isNotEmpty);
  });

  test('a weekly prayer time falls on its days, at its time in its zone', () {
    final first = upcoming([_time(zone: 'America/New_York')]).first.at;
    // Monday 11 January, 08:00 in New York, is 13:00 UTC.
    expect(first, DateTime.utc(2027, 1, 11, 13));
  });

  test('the soonest reminders are kept, within the limit', () {
    final all = [
      _time(id: 'a', frequency: 'daily', time: '07:00'),
      _time(id: 'b', campaign: 'b~1', frequency: 'daily', time: '19:00'),
    ];
    final list = upcoming(all, limit: 5);
    expect(list, hasLength(5));
    expect(list.map((r) => r.at.toUtc().hour), [6, 18, 6, 18, 6]);
    expect(list.map((r) => r.slug).toSet(), {'pray-paris~2027', 'b~1'});
  });

  test('two prayer times of one campaign at one moment make one reminder', () {
    final all = [
      _time(id: 'a', frequency: 'daily'),
      _time(id: 'b', frequency: 'weekly', days: const [1, 3]),
    ];
    final at = upcoming(all).map((r) => r.at).toList();
    expect(at.toSet(), hasLength(at.length));
  });

  test('a monthly prayer time on a day of the month', () {
    final list = upcoming([_time(frequency: 'monthly', dayOfMonth: 15)]);
    expect(list.map((r) => r.at.day), [15, 15]);
    expect(list.first.at.month, 1);
  });

  test('a monthly prayer time on the first of a weekday', () {
    // The first Monday of February 2027 is the 1st; of March, the 1st too.
    final list = upcoming([
      _time(frequency: 'monthly', days: const [1]),
    ]);
    expect(list.map((r) => (r.at.month, r.at.day)), [(2, 1), (3, 1)]);
  });

  test('a list of dates reminds on each date still to come', () {
    final list = upcoming([
      _time(
        kind: 'dates',
        frequency: null,
        dates: const ['2027-01-05T10:00:00Z', '2027-01-08T10:00:00Z'],
      ),
    ]);
    expect(list.map((r) => r.at), [DateTime.utc(2027, 1, 8, 10)]);
  });

  test('reminders stay between the prayer time\'s start and end', () {
    final list = upcoming([
      _time(frequency: 'daily', startsOn: '2027-01-08', endsOn: '2027-01-10'),
    ]);
    expect(list.map((r) => r.at.day), [8, 9, 10]);
  });

  test('a daily time keeps its clock time across a clock change', () {
    final list = upcoming([
      _time(frequency: 'daily', time: '07:00'),
    ], at: DateTime.utc(2027, 3, 26));
    final local = [
      for (final r in list.take(4))
        tz.TZDateTime.from(r.at, tz.getLocation('Europe/Paris')).hour,
    ];
    expect(local, [7, 7, 7, 7]);
  });

  test('a prayer time set in the phone\'s own zone has no second time', () {
    final paris = tz.getLocation('Europe/Paris');
    expect(timeInDeviceZone(_time(), local: paris, now: now), isNull);
    final here = timeInDeviceZone(
      _time(zone: 'America/New_York'),
      local: paris,
      now: now,
    );
    expect((here?.hour, here?.minute), (14, 0));
  });
}
