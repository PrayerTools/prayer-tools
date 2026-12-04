import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _historyKey = 'prayer_history';

class PrayerRecord {
  const PrayerRecord({
    required this.slug,
    required this.durationSeconds,
    required this.timestamp,
    required this.openedAtTimestamp,
  });

  final String slug;
  final int durationSeconds;
  final String timestamp;
  final String openedAtTimestamp;

  Map<String, dynamic> toJson() => {
    'slug': slug,
    'durationSeconds': durationSeconds,
    'timestamp': timestamp,
    'openedAtTimestamp': openedAtTimestamp,
  };

  factory PrayerRecord.fromJson(Map<String, dynamic> json) => PrayerRecord(
    slug: json['slug'] as String,
    durationSeconds: json['durationSeconds'] as int,
    timestamp: json['timestamp'] as String,
    openedAtTimestamp: json['openedAtTimestamp'] as String,
  );
}

/// Slugs the user has prayed for on the current local day. Drives the
/// "Prayed today" indicator on the home page campaign card.
final ValueNotifier<Set<String>> prayedTodayController =
    ValueNotifier<Set<String>>(<String>{});

bool _isToday(String isoTimestamp) {
  final when = DateTime.tryParse(isoTimestamp)?.toLocal();
  if (when == null) return false;
  final now = DateTime.now();
  return when.year == now.year &&
      when.month == now.month &&
      when.day == now.day;
}

Set<String> _todaysSlugs(List<PrayerRecord> history) => {
  for (final r in history)
    if (_isToday(r.timestamp)) r.slug,
};

Future<void> refreshPrayedToday() async {
  final history = await loadPrayerHistory();
  prayedTodayController.value = _todaysSlugs(history);
}

Future<List<PrayerRecord>> loadPrayerHistory() async {
  final prefs = SharedPreferencesAsync();
  final raw = await prefs.getString(_historyKey);
  if (raw == null) return [];
  try {
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => PrayerRecord.fromJson(e as Map<String, dynamic>))
        .toList();
  } catch (e) {
    // Reached before runApp (through refreshPrayedToday), so a corrupt blob
    // must not wedge startup. Losing the local history is the lesser harm.
    developer.log(
      'failed to decode prayer history',
      name: 'prayer_history_service',
      error: e,
    );
    return [];
  }
}

Future<void> clearPrayerHistory() async {
  final prefs = SharedPreferencesAsync();
  await prefs.remove(_historyKey);
}

Future<void> recordPrayer(PrayerRecord record) async {
  if (!kReleaseMode) {
    developer.log(
      'Prayer Recorded: ${jsonEncode(record.toJson())}',
      name: 'prayer_history_service',
    );
  }
  final prefs = SharedPreferencesAsync();
  final history = await loadPrayerHistory();
  history.add(record);
  final encoded = jsonEncode(history.map((r) => r.toJson()).toList());
  await prefs.setString(_historyKey, encoded);
  prayedTodayController.value = _todaysSlugs(history);
}
