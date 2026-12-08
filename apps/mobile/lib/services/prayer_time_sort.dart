import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/prayer_time.dart';

/// How the Prayer times screen orders its list.
enum PrayerTimeSort {
  /// By time of day, whatever the days.
  earliestFirst,

  /// Campaign by campaign, in the order they were followed (as on Home), and
  /// by time of day within each.
  byCampaign,
}

const String _prefsKey = 'prayer_time_sort';

/// The sort last chosen, kept between visits.
final ValueNotifier<PrayerTimeSort> prayerTimeSort = ValueNotifier(
  PrayerTimeSort.earliestFirst,
);

Future<void> loadPrayerTimeSort() async {
  final stored = (await SharedPreferences.getInstance()).getString(_prefsKey);
  prayerTimeSort.value = PrayerTimeSort.values.firstWhere(
    (s) => s.name == stored,
    orElse: () => PrayerTimeSort.earliestFirst,
  );
}

Future<void> setPrayerTimeSort(PrayerTimeSort sort) async {
  prayerTimeSort.value = sort;
  await (await SharedPreferences.getInstance()).setString(_prefsKey, sort.name);
}

/// [times] in [sort]'s order. [campaignOrder] lists the campaign keys in the
/// order they were followed.
List<PrayerTime> sortPrayerTimes(
  List<PrayerTime> times,
  PrayerTimeSort sort,
  List<String> campaignOrder,
) {
  int byTime(PrayerTime a, PrayerTime b) => a.time.compareTo(b.time);
  int rank(PrayerTime t) {
    final i = campaignOrder.indexOf(t.campaignKey);
    return i < 0 ? campaignOrder.length : i;
  }

  return [...times]..sort(
    switch (sort) {
      PrayerTimeSort.earliestFirst => byTime,
      PrayerTimeSort.byCampaign => (a, b) {
        final c = rank(a).compareTo(rank(b));
        return c != 0 ? c : byTime(a, b);
      },
    },
  );
}
