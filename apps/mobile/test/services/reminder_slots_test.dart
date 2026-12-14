import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/reminders_notifications.dart';
import 'package:timezone/data/latest.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

PrayerTime _time({
  String zone = 'Europe/Paris',
  bool remind = true,
  bool paused = false,
}) => PrayerTime(
  id: 't',
  campaignKey: 'pray-paris~2027',
  time: '08:00',
  timezone: zone,
  frequency: 'weekly',
  daysOfWeek: const [1],
  remind: remind,
  paused: paused,
);

void main() {
  setUpAll(tz_data.initializeTimeZones);

  Map<int, ReminderSlot> slots(List<PrayerTime> all) =>
      reminderNotificationSlots(
        all,
        isOpen: (_) => true,
        local: tz.getLocation('Europe/Paris'),
        now: DateTime.utc(2027, 1, 6),
      );

  test('a prayer time with its reminder off gets no notification', () {
    expect(slots([_time(remind: false)]), isEmpty);
    expect(slots([_time(paused: true)]), isEmpty);
    expect(slots([_time()]), hasLength(1));
  });

  test('a prayer time in another time zone fires at the local time', () {
    // Monday 08:00 in New York is Monday 14:00 in Paris in January.
    final slot = slots([_time(zone: 'America/New_York')]).values.single;
    expect(slot.weekday, DateTime.monday);
    expect((slot.hour, slot.minute), (14, 0));
  });

  test('moving across midnight moves the weekday too', () {
    // Monday 08:00 in Tokyo is Monday 00:00 in Paris in January.
    final tokyo = slots([_time(zone: 'Asia/Tokyo')]).values.single;
    expect((tokyo.weekday, tokyo.hour), (DateTime.monday, 0));
    // Monday 08:00 in Honolulu is Monday 19:00 in Paris.
    final honolulu = slots([_time(zone: 'Pacific/Honolulu')]).values.single;
    expect((honolulu.weekday, honolulu.hour), (DateTime.monday, 19));
  });

  test('a prayer time set in the phone\'s own zone has no second time', () {
    final paris = tz.getLocation('Europe/Paris');
    final now = DateTime.utc(2027, 1, 6);
    expect(timeInDeviceZone(_time(), local: paris, now: now), isNull);
    final here = timeInDeviceZone(
      _time(zone: 'America/New_York'),
      local: paris,
      now: now,
    );
    expect((here?.hour, here?.minute), (14, 0));
  });
}
