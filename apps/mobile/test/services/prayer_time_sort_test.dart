import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/prayer_time_sort.dart';

PrayerTime _t(String id, String key, String at) =>
    PrayerTime(id: id, campaignKey: key, time: at, timezone: 'UTC');

void main() {
  final times = [
    _t('a', 'site~b', '20:00'),
    _t('b', 'site~a', '09:00'),
    _t('c', 'site~b', '06:30'),
  ];
  List<String> ids(List<PrayerTime> l) => [for (final t in l) t.id];

  test('earliest first goes by time of day', () {
    expect(
      ids(sortPrayerTimes(times, PrayerTimeSort.earliestFirst, const [])),
      ['c', 'b', 'a'],
    );
  });

  test('by campaign follows the followed order, then time of day', () {
    expect(
      ids(
        sortPrayerTimes(times, PrayerTimeSort.byCampaign, const [
          'site~b',
          'site~a',
        ]),
      ),
      ['c', 'a', 'b'],
    );
  });
}
