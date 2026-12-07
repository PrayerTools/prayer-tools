import '../data/repositories.dart';
import '../models/campaign.dart';
import '../models/prayer_content.dart';
import '../services/app_log.dart';
import '../services/campaign_days.dart';
import 'prayer_language.dart';
import 'prayer_times.dart';
import 'subscribed_campaigns.dart';

/// Each campaign's prayer for a date, in the language the person prays it
/// in, kept on the device for offline use (decisions D8, D26).
class PrayerContentArea {
  PrayerContentArea({
    required this._repository,
    required this._campaigns,
    required this._prayerTimes,
    required this._language,
    required this._campaignOf,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final PrayerContentRepository _repository;
  final SubscribedCampaignsArea _campaigns;
  final PrayerTimesArea _prayerTimes;
  final PrayerLanguage _language;

  /// The campaign behind a key, as the campaign list last loaded it.
  final Campaign? Function(String key) _campaignOf;
  final DateTime Function() _clock;

  /// How many days ahead are stored for each followed campaign.
  static const int daysAhead = 7;

  /// The language [key] is prayed in: the campaign's own choice, else the
  /// app's prayer language, else the site's default when the site doesn't
  /// offer it.
  String languageFor(String key) {
    final followed = _campaigns.value.bySlug(key);
    final wanted = followed == null
        ? _language.code.value
        : _campaigns.languageOf(followed);
    return _campaignOf(key)?.languageOrDefault(wanted) ?? wanted;
  }

  /// The API's day number for [key]'s prayer on [date], or null when the
  /// campaign isn't known yet or hasn't started. A personal-start campaign
  /// counts from the prayer time's start, else from the day it was followed,
  /// else from today.
  int? dayNumber(String key, DateTime date) {
    final campaign = _campaignOf(key);
    if (campaign == null) return null;
    return dayNumberFor(campaign, date, _personalStart(key));
  }

  DateTime _personalStart(String key) {
    for (final t in _prayerTimes.forCampaign(key)) {
      final start = DateTime.tryParse(t.startsOn ?? '');
      if (start != null) return start;
    }
    return _campaigns.value.bySlug(key)?.followedAt ?? _clock();
  }

  /// [key]'s prayer on [date] as the raw JSON body, read from the device
  /// when stored there. Throws [PrayerContentNotFound] when there is none.
  Future<String> dayBody(String key, DateTime date, {bool refresh = false}) {
    final day = dayNumber(key, date);
    if (day == null) throw PrayerContentNotFound(key, 0);
    return _repository.dayBody(
      slug: key,
      day: day,
      language: languageFor(key),
      refresh: refresh,
    );
  }

  /// Fetches today and the next [daysAhead] days of every open followed
  /// campaign again, so the week ahead is on the device and a champion's
  /// edits come through. Runs while the app is open: on launch, on resume
  /// and after following a campaign (decision D26).
  Future<void> storeAhead() async {
    final today = dateOnly(_clock());
    for (final g in _campaigns.value.list) {
      if (!g.isOpen) continue;
      for (var i = 0; i <= daysAhead; i++) {
        try {
          await dayBody(g.slug, today.add(Duration(days: i)), refresh: true);
        } on PrayerContentNotFound {
          // No prayer that day: before the start or after the last entry.
        } catch (e, s) {
          // Offline, most likely: try again next time.
          reportError(e, s, reason: 'storing prayer ahead failed');
          return;
        }
      }
    }
  }
}
