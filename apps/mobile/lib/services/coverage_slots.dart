import 'package:timezone/timezone.dart' as tz;

import '../models/coverage.dart';
import 'campaign_days.dart';

/// Part of the day a slot starts in: overnight (from midnight), morning,
/// afternoon and evening, six hours each.
enum DayPart { overnight, morning, afternoon, evening }

/// One choice in the 24/7 picker, as the website's sign-up form makes them:
/// a single slot on a date ([key] is its instant), or a time of day across
/// every coming day ([key] is `HH:MM`).
class SlotChoice {
  const SlotChoice({
    required this.key,
    required this.hour,
    required this.minute,
    required this.minPeople,
    required this.maxPeople,
    required this.covered,
    this.date,
  });

  final String key;

  /// The wall-clock time in the person's zone.
  final int hour;
  final int minute;

  /// How many people have it: the same number for one slot, a range for a
  /// time of day.
  final int minPeople;
  final int maxPeople;
  final bool covered;

  /// The date it falls on in the person's zone (`YYYY-MM-DD`), for a slot
  /// of one date.
  final String? date;

  DayPart get part => DayPart.values[hour ~/ 6];
}

/// The days that still have a slot to come after [now].
List<CoverageDay> openCoverageDays(Coverage c, DateTime now) => [
  for (final d in c.days)
    if (d.to > d.from && !c.at(d.to - 1).isBefore(now.toUtc())) d,
];

/// The slots of [day] still to come, in [zone].
List<SlotChoice> slotsOfDay(
  Coverage c,
  CoverageDay day,
  tz.Location zone,
  DateTime now,
) {
  final out = <SlotChoice>[];
  for (var i = day.from; i < day.to && i < c.slots.length; i++) {
    final at = c.at(i);
    if (at.isBefore(now.toUtc())) continue;
    final local = tz.TZDateTime.from(at, zone);
    out.add(
      SlotChoice(
        key: at.toIso8601String(),
        hour: local.hour,
        minute: local.minute,
        minPeople: c.slots[i],
        maxPeople: c.slots[i],
        covered: c.slots[i] > 0,
        date: isoDate(local),
      ),
    );
  }
  return out;
}

/// Each time of day in [zone] and how covered it is from [now] to the
/// campaign's end, as a prayer time every day at that time would meet it.
List<SlotChoice> slotsByTimeOfDay(Coverage c, tz.Location zone, DateTime now) {
  final rows = <int, List<int>>{};
  for (var i = 0; i < c.slots.length; i++) {
    final at = c.at(i);
    if (at.isBefore(now.toUtc())) continue;
    final local = tz.TZDateTime.from(at, zone);
    rows.putIfAbsent(local.hour * 60 + local.minute, () => []).add(c.slots[i]);
  }
  final minutes = rows.keys.toList()..sort();
  return [
    for (final m in minutes)
      SlotChoice(
        key:
            '${(m ~/ 60).toString().padLeft(2, '0')}:'
            '${(m % 60).toString().padLeft(2, '0')}',
        hour: m ~/ 60,
        minute: m % 60,
        minPeople: rows[m]!.reduce((a, b) => a < b ? a : b),
        maxPeople: rows[m]!.reduce((a, b) => a > b ? a : b),
        covered: rows[m]!.every((n) => n > 0),
      ),
  ];
}

/// Whether the slot starting at [slot] falls inside a prayer of [minutes]
/// starting at one of [picks]: every slot a long prayer fills is shown as
/// chosen.
bool inPickedPrayer(String slot, Iterable<String> picks, int minutes) {
  final at = DateTime.parse(slot);
  return picks.any((p) {
    final offset = at.difference(DateTime.parse(p)).inMinutes;
    return offset >= 0 && offset < minutes;
  });
}

/// [inPickedPrayer] for a time of day (`HH:MM`), across midnight.
bool inDailyPrayer(String slot, String? pick, int minutes) {
  if (pick == null) return false;
  int of(String t) =>
      int.parse(t.substring(0, 2)) * 60 + int.parse(t.substring(3, 5));
  return (of(slot) - of(pick) + 1440) % 1440 < minutes;
}
