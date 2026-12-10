import '../data/repositories.dart';
import '../models/campaign.dart';
import '../models/prayer_content.dart';
import '../services/app_log.dart';
import '../services/campaign_days.dart';
import 'prayer_language.dart';
import 'subscribed_campaigns.dart';

/// Each campaign's prayer by day number, in the language the person prays
/// it in, kept on the device for offline use (decisions D8, D26).
///
/// A campaign that starts on a date has one prayer per calendar day (week,
/// month); a personal-start one is prayed a day at a time from wherever the
/// person has got to ([SubscribedCampaign.progress]).
class PrayerContentArea {
  PrayerContentArea({
    required this._repository,
    required this._campaigns,
    required this._language,
    required this._campaignOf,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final PrayerContentRepository _repository;
  final SubscribedCampaignsArea _campaigns;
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

  /// Whether [key] is prayed a day at a time from the person's own start,
  /// rather than by the calendar.
  bool isPersonal(String key) =>
      _campaignOf(key)?.personalStart ??
      _campaigns.value.bySlug(key)?.personalStart ??
      false;

  /// The API's day number for a date campaign's prayer on [date], or null
  /// when the campaign isn't known yet or hasn't started.
  int? dayNumber(String key, DateTime date) {
    final campaign = _campaignOf(key);
    return campaign == null ? null : dayNumberFor(campaign, date);
  }

  /// The furthest day of a personal-start campaign the person may open now:
  /// the one they are on, or the one prayed today while the next waits for
  /// tomorrow. Day 1 for a campaign they don't follow.
  int latestEntry(String key) {
    final g = _campaigns.value.bySlug(key);
    if (g == null) return 1;
    final campaign = _campaignOf(key);
    return g.progress.latest(
      campaign?.cadence ?? 'daily',
      _clock(),
      campaign?.entries,
    );
  }

  /// Whether the person has prayed every day of personal-start [key].
  bool finishedEntries(String key) =>
      _campaigns.value
          .bySlug(key)
          ?.progress
          .finished(_campaignOf(key)?.entries) ??
      false;

  /// The day number of [key]'s prayer for now: the person's own day of a
  /// personal-start campaign; of one that starts on a date, today's, or its
  /// last day's once it has ended.
  int? currentDay(String key) {
    if (isPersonal(key)) return latestEntry(key);
    final campaign = _campaignOf(key);
    if (campaign == null) return null;
    return dayNumberFor(campaign, lastPrayerDate(campaign, _clock()));
  }

  /// Records that the person prayed [day] of [key]: on a personal-start
  /// campaign it may move them forward.
  Future<void> prayed(String key, int? day) async {
    if (day == null || !isPersonal(key)) return;
    final campaign = _campaignOf(key);
    await _campaigns.recordPrayed(
      key,
      day,
      cadence: campaign?.cadence ?? 'daily',
      entries: campaign?.entries,
    );
  }

  /// [key]'s prayer for [day] as the raw JSON body, read from the device
  /// when stored there. Throws [PrayerContentNotFound] when there is none.
  Future<String> dayBody(String key, int? day, {bool refresh = false}) {
    if (day == null || day < 1) throw PrayerContentNotFound(key, 0);
    return _repository.dayBody(
      slug: key,
      day: day,
      language: languageFor(key),
      refresh: refresh,
    );
  }

  /// The day numbers to store ahead for [key]: the next [daysAhead] days'
  /// prayers of a date campaign, or the person's next days of a
  /// personal-start one.
  Iterable<int> _daysAhead(String key) sync* {
    if (isPersonal(key)) {
      final from = latestEntry(key);
      final last = _campaignOf(key)?.entries;
      for (var day = from; day <= from + daysAhead; day++) {
        if (last != null && day > last) return;
        yield day;
      }
      return;
    }
    final today = dateOnly(_clock());
    final seen = <int>{};
    for (var i = 0; i <= daysAhead; i++) {
      final day = dayNumber(key, today.add(Duration(days: i)));
      if (day != null && seen.add(day)) yield day;
    }
  }

  /// Fetches the next [daysAhead] days of every open followed campaign
  /// again, so the week ahead is on the device and a champion's edits come
  /// through. Runs while the app is open: on launch, on resume and after
  /// following a campaign (decision D26).
  Future<void> storeAhead() async {
    for (final g in _campaigns.value.list) {
      if (!g.isOpen) continue;
      for (final day in _daysAhead(g.slug)) {
        try {
          await dayBody(g.slug, day, refresh: true);
        } on PrayerContentNotFound {
          // No prayer that day: after the last entry.
        } catch (e, s) {
          // Offline, most likely: try again next time.
          reportError(e, s, reason: 'storing prayer ahead failed');
          return;
        }
      }
    }
  }
}
