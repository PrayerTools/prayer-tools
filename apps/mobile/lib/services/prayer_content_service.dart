import 'dart:convert';
import 'dart:developer' as developer;

import '../data/memory_cache.dart';
import '../models/prayer_content.dart';
import '../state/app_state.dart';

/// Cache key for one day's prayer content. Exposed so the Pray screen can peek
/// the in-memory cache before its first frame (see `CachedDataBuilder`); must
/// match what [fetchPrayerContent] stores under.
String prayerContentCacheKey({required String slug, required int? day}) =>
    'prayer-$slug-$day-${app.content.languageFor(slug)}';

/// Day [day]'s prayer content for campaign [slug], in the language the person
/// prays it in. Read from the device when stored there (decision D8). Empty
/// for a day with no prayer, and for none (null).
Future<PrayerContentResponse> fetchPrayerContent({
  required String slug,
  required int? day,
  bool forceRefresh = false,
}) {
  return cachedValue(prayerContentCacheKey(slug: slug, day: day), () async {
    try {
      final body = await app.content.dayBody(slug, day, refresh: forceRefresh);
      return PrayerContentResponse.fromJson(
        jsonDecode(body) as Map<String, dynamic>,
      );
    } on PrayerContentNotFound {
      return const PrayerContentResponse.empty();
    }
  }, forceRefresh: forceRefresh);
}

/// Loads [slug]'s prayer for [day] ahead of time, so stepping to it paints
/// at once. Best effort: failures are only logged.
Future<void> prefetchPrayer({required String slug, required int? day}) async {
  if (day == null) return;
  try {
    await fetchPrayerContent(slug: slug, day: day);
  } catch (e) {
    developer.log(
      'prayer prefetch failed for $slug',
      name: 'prayer_content_service',
      error: e,
    );
  }
}
