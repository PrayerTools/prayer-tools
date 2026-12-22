import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/device_calendar.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

PrayerTime _time({
  String kind = 'recurring',
  String? frequency = 'daily',
  List<int> days = const [],
  int? dayOfMonth,
  String? endsOn,
}) => PrayerTime(
  id: 't',
  campaignKey: 'a~b',
  time: '07:30',
  timezone: 'America/New_York',
  kind: kind,
  frequency: frequency,
  daysOfWeek: days,
  dayOfMonth: dayOfMonth,
  endsOn: endsOn,
);

void main() {
  setUpAll(tz_data.initializeTimeZones);

  test('a calendar event repeats as the prayer time does', () {
    expect(recurrenceRuleOf(_time()), 'FREQ=DAILY');
    expect(
      recurrenceRuleOf(_time(frequency: 'weekly', days: [1, 5])),
      'FREQ=WEEKLY;BYDAY=MO,FR',
    );
    expect(
      recurrenceRuleOf(_time(frequency: 'monthly', dayOfMonth: 15)),
      'FREQ=MONTHLY;BYMONTHDAY=15',
    );
    expect(
      recurrenceRuleOf(_time(frequency: 'monthly', days: [0])),
      'FREQ=MONTHLY;BYDAY=1SU',
    );
  });

  test(
    'a monthly prayer time repeats on the first of every weekday it lists',
    () {
      expect(
        recurrenceRuleOf(_time(frequency: 'monthly', days: [1, 3])),
        'FREQ=MONTHLY;BYDAY=1MO,1WE',
      );
    },
  );

  test('a prayer time with no day to fall on doesn\'t repeat', () {
    expect(recurrenceRuleOf(_time(frequency: 'weekly')), isNull);
    expect(recurrenceRuleOf(_time(frequency: 'monthly')), isNull);
    expect(recurrenceRuleOf(_time(frequency: null)), isNull);
    expect(recurrenceRuleOf(_time(frequency: 'yearly')), isNull);
  });

  test('it ends with the prayer time\'s last moment', () {
    expect(
      recurrenceRuleOf(_time(endsOn: '2026-12-31')),
      'FREQ=DAILY;UNTIL=20261231T123000Z',
    );
  });

  test('a chosen date doesn\'t repeat', () {
    expect(recurrenceRuleOf(_time(kind: 'dates', frequency: null)), isNull);
  });
}
