import 'dart:convert';
import 'dart:developer' as developer;

import '../data/memory_cache.dart';
import '../data/repositories.dart';
import '../models/prayer_content.dart';
import 'saved_prayers_service.dart';

String _formatDate(DateTime date) {
  final y = date.year.toString().padLeft(4, '0');
  final m = date.month.toString().padLeft(2, '0');
  final d = date.day.toString().padLeft(2, '0');
  return '$y-$m-$d';
}

/// Cache key for one day's prayer content. Exposed so the Pray screen can peek
/// the in-memory cache before its first frame (see `CachedDataBuilder`); must
/// match what [fetchPrayerContent] stores under.
String prayerContentCacheKey({
  required String slug,
  required DateTime date,
  required String language,
}) => 'prayer-$slug-${_formatDate(date)}-$language';

/// The raw body for one day, cached in memory so a saved prayer can keep an
/// exact copy without asking again.
Future<String> fetchPrayerContentBody({
  required String slug,
  required DateTime date,
  required String language,
  bool forceRefresh = false,
}) => cachedValue(
  '${prayerContentCacheKey(slug: slug, date: date, language: language)}-body',
  () => prayerContentRepository.dayBody(
    slug: slug,
    date: date,
    language: language,
  ),
  forceRefresh: forceRefresh,
);

/// One day's prayer content for [slug] in [language].
///
/// A prayer the user has starred or downloaded is read from its saved copy
/// first, so it opens however long ago the day was.
Future<PrayerContentResponse> fetchPrayerContent({
  required String slug,
  required DateTime date,
  required String language,
  bool forceRefresh = false,
}) {
  return cachedValue(
    prayerContentCacheKey(slug: slug, date: date, language: language),
    () async {
      if (!forceRefresh) {
        final saved = await readSavedPrayerBody(
          slug: slug,
          date: date,
          language: language,
        );
        if (saved != null) {
          try {
            return _decode(saved);
          } catch (e) {
            developer.log(
              'saved prayer unreadable; loading instead',
              name: 'prayer_content_service',
              error: e,
            );
          }
        }
      }
      try {
        final body = await fetchPrayerContentBody(
          slug: slug,
          date: date,
          language: language,
          forceRefresh: forceRefresh,
        );
        return _decode(body);
      } on PrayerContentNotFound {
        return const PrayerContentResponse.empty();
      }
    },
    forceRefresh: forceRefresh,
  );
}

PrayerContentResponse _decode(String body) =>
    PrayerContentResponse.fromJson(jsonDecode(body) as Map<String, dynamic>);

class PrayerSessionReport {
  const PrayerSessionReport({
    required this.sessionId,
    required this.trackingId,
    required this.duration,
    required this.timestamp,
    this.trackEvent,
  });

  final String sessionId;
  final String trackingId;
  final int duration;
  final String timestamp;

  /// Marks the explicit Amen, as opposed to the pings a running session makes.
  final String? trackEvent;

  Map<String, dynamic> toJson() => {
    'session_id': sessionId,
    'tracking_id': trackingId,
    'duration': duration,
    'timestamp': timestamp,
    if (trackEvent != null) 'track_event': trackEvent,
  };
}

Future<void> postPrayerSession({
  required String slug,
  required DateTime date,
  required PrayerSessionReport report,
}) => prayerContentRepository.reportSession(
  slug: slug,
  date: date,
  report: report.toJson(),
);

/// Loads [slug]'s prayer for [date] ahead of time, so stepping to it paints
/// at once. Best effort: failures are only logged.
Future<void> prefetchPrayer({
  required String slug,
  required DateTime date,
  required String language,
}) async {
  try {
    await fetchPrayerContent(slug: slug, date: date, language: language);
  } catch (e) {
    developer.log(
      'prayer prefetch failed for $slug',
      name: 'prayer_content_service',
      error: e,
    );
  }
}
