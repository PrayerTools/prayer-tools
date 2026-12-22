import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/coverage.dart';
import 'package:mobile_prayer_tools/services/coverage_slots.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// Two days of hour-long slots in New York (UTC-5), with one person at
/// midnight on both days and two at 01:00 on the first.
Coverage _coverage() => Coverage(
  start: DateTime.utc(2026, 12, 15, 5),
  slotMinutes: 60,
  days: const [
    CoverageDay(date: '2026-12-15', from: 0, to: 24),
    CoverageDay(date: '2026-12-16', from: 24, to: 48),
  ],
  slots: [
    for (var i = 0; i < 48; i++)
      if (i % 24 == 0) 1 else if (i == 1) 2 else 0,
  ],
);

void main() {
  setUpAll(tz_data.initializeTimeZones);
  final before = DateTime.utc(2026, 12, 14);

  test('a date offers its slots in the person\'s own time zone', () {
    final c = _coverage();
    final slots = slotsOfDay(
      c,
      c.days.first,
      tz.getLocation('Europe/London'),
      before,
    );
    expect(slots, hasLength(24));
    expect((slots.first.hour, slots.first.date), (5, '2026-12-15'));
    expect(slots.first.part, DayPart.overnight);
    // The campaign's evening is the next morning in London.
    expect((slots.last.hour, slots.last.date), (4, '2026-12-16'));
    expect(slots.first.covered, isTrue);
    expect(slots[1].minPeople, 2);
    expect(slots[2].covered, isFalse);
  });

  test('slots and days already gone are left out', () {
    final c = _coverage();
    final noonOfDayTwo = DateTime.utc(2026, 12, 16, 17);
    expect(openCoverageDays(c, noonOfDayTwo).map((d) => d.date), [
      '2026-12-16',
    ]);
    expect(
      slotsOfDay(
        c,
        c.days.last,
        tz.getLocation('America/New_York'),
        noonOfDayTwo,
      ).first.hour,
      12,
    );
    expect(openCoverageDays(c, DateTime.utc(2027)), isEmpty);
  });

  test('a time of day is covered only when every day has someone', () {
    final slots = slotsByTimeOfDay(
      _coverage(),
      tz.getLocation('America/New_York'),
      before,
    );
    expect(slots, hasLength(24));
    expect((slots[0].key, slots[0].covered), ('00:00', true));
    expect((slots[1].minPeople, slots[1].maxPeople), (0, 2));
    expect(slots[1].covered, isFalse);
  });

  test('a long prayer fills every slot it covers', () {
    const pick = '2026-12-15T05:00:00.000Z';
    expect(inPickedPrayer(pick, [pick], 30), isTrue);
    expect(inPickedPrayer('2026-12-15T05:15:00.000Z', [pick], 30), isTrue);
    expect(inPickedPrayer('2026-12-15T05:30:00.000Z', [pick], 30), isFalse);
    // Across midnight.
    expect(inDailyPrayer('00:15', '23:45', 60), isTrue);
    expect(inDailyPrayer('00:45', '23:45', 60), isFalse);
    expect(inDailyPrayer('00:45', null, 60), isFalse);
  });
}
