import 'dart:convert';
import 'dart:developer' as developer;

import '../data/memory_cache.dart';
import '../models/prayer_content.dart';
import '../state/app_state.dart';
import 'campaign_days.dart';

/// Cache key for one day's prayer content. Exposed so the Pray screen can peek
/// the in-memory cache before its first frame (see `CachedDataBuilder`); must
/// match what [fetchPrayerContent] stores under.
String prayerContentCacheKey({required String slug, required DateTime date}) =>
    'prayer-$slug-${isoDate(date)}-${app.content.languageFor(slug)}';

/// One day's prayer content for campaign [slug], in the language the person
/// prays it in. Read from the device when stored there (decision D8).
Future<PrayerContentResponse> fetchPrayerContent({
  required String slug,
  required DateTime date,
  bool forceRefresh = false,
}) {
  return cachedValue(prayerContentCacheKey(slug: slug, date: date), () async {
    try {
      final body = await app.content.dayBody(slug, date, refresh: forceRefresh);
      return PrayerContentResponse.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
      );
    } on PrayerContentNotFound {
      return const PrayerContentResponse.empty();
    }
  }, forceRefresh: forceRefresh);
}

/// Loads [slug]'s prayer for [date] ahead of time, so stepping to it paints
/// at once. Best effort: failures are only logged.
Future<void> prefetchPrayer({
  required String slug,
  required DateTime date,
}) async {
  try {
    await fetchPrayerContent(slug: slug, date: date);
  } catch (e) {
    developer.log(
      'prayer prefetch failed for $slug',
      name: 'prayer_content_service',
      error: e,
    );
  }
}
