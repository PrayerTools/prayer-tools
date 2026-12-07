import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart' show rootBundle;

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../../models/prayer_content.dart';
import '../repositories.dart';

/// How long the sample repositories pretend a request takes, so loading
/// skeletons show for a moment as they would against a server.
const Duration sampleLatency = Duration(milliseconds: 350);

/// Real responses from a local public server, recorded by
/// `scripts/record-mobile-sample.ts`: `directory.json` is `/v1/directory`,
/// and each `sites/<slug>.json` holds that site's responses under their
/// request paths (`/v1/sites/<slug>`, its content days and its landing and
/// about page views). Only each site's default language was recorded, so
/// the language asked for is ignored.
const String _root = 'assets/sample/api';

class _Recording {
  _Recording(this.directory, this.sites);

  final Map<String, dynamic> directory;

  /// Each site's responses by request path.
  final Map<String, Map<String, dynamic>> sites;

  static Future<_Recording>? _loading;

  static Future<_Recording> load() => _loading ??= () async {
    final directory = jsonDecode(
      await rootBundle.loadString('$_root/directory.json'),
    ) as Map<String, dynamic>;
    final sites = <String, Map<String, dynamic>>{};
    for (final s in directory['sites'] as List<dynamic>) {
      final slug = (s as Map<String, dynamic>)['slug'] as String;
      final file = jsonDecode(
        await rootBundle.loadString('$_root/sites/$slug.json'),
      ) as Map<String, dynamic>;
      sites[slug] = file['responses'] as Map<String, dynamic>;
    }
    return _Recording(directory, sites);
  }();

  List<String> get siteSlugs => [
    for (final s in directory['sites'] as List<dynamic>)
      (s as Map<String, dynamic>)['slug'] as String,
  ];

  /// `/v1/sites/<slug>`.
  Map<String, dynamic> site(String slug) =>
      sites[slug]!['/v1/sites/$slug'] as Map<String, dynamic>;

  /// The landing (or between) page view of one campaign.
  Map<String, dynamic>? landing(String site, String campaign) =>
      sites[site]?['/api/view?path=/$campaign'] as Map<String, dynamic>?;

  Map<String, dynamic>? about(String site, String campaign) =>
      sites[site]?['/api/view?path=/$campaign/about'] as Map<String, dynamic>?;

  Map<String, dynamic>? content(String site, String campaign, int day) =>
      sites[site]?['/v1/sites/$site/content/$day?campaign=$campaign']
          as Map<String, dynamic>?;
}

/// Campaigns from the recorded directory: every campaign of every listed
/// site, past, current and side campaigns alike.
class SampleCampaignRepository implements CampaignRepository {
  @override
  Future<List<Campaign>> list({required String language}) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    return [
      for (final site in rec.siteSlugs)
        for (final c in rec.site(site)['campaigns'] as List<dynamic>)
          if (rec.landing(site, (c as Map<String, dynamic>)['slug'] as String)
              case final view?)
            Campaign.fromView(view),
    ];
  }

  @override
  Future<CampaignDetail> detail(String slug, {required String language}) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    final key = parseCampaignKey(slug);
    final landing = key == null ? null : rec.landing(key.$1, key.$2);
    if (key == null || landing == null) {
      throw Exception('No sample campaign "$slug"');
    }
    return CampaignDetail.fromViews(landing, rec.about(key.$1, key.$2));
  }
}

/// Prayer content from the recorded content days.
///
/// The API numbers a campaign's prayers by day; the app asks by date. A
/// campaign that starts on a date counts from that date, a day, week or
/// month per prayer as its cadence says. A start-anytime campaign starts
/// when the person joins, which the app doesn't record yet, so day 1 is
/// today.
class SamplePrayerContentRepository implements PrayerContentRepository {
  @override
  Future<String> dayBody({
    required String slug,
    required DateTime date,
    required String language,
  }) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    final key = parseCampaignKey(slug);
    final view = key == null ? null : rec.landing(key.$1, key.$2);
    if (key == null || view == null) throw PrayerContentNotFound(slug, date);
    final day = dayNumberFor(Campaign.fromView(view), date, DateTime.now());
    final body = day == null ? null : rec.content(key.$1, key.$2, day);
    if (body == null) throw PrayerContentNotFound(slug, date);
    return jsonEncode(body);
  }

  @override
  Future<int?> prayingNow() async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    var total = 0;
    for (final site in rec.siteSlugs) {
      total += (rec.site(site)['praying_now'] as num?)?.toInt() ?? 0;
    }
    return total;
  }

  @override
  Future<void> reportSession({
    required String slug,
    required DateTime date,
    required Map<String, dynamic> report,
  }) async {
    developer.log(
      'sample data: prayer session for $slug on $date '
      'not sent: ${jsonEncode(report)}',
      name: 'sample_repositories',
    );
  }
}

/// The API's day number for [campaign]'s prayer on [date], or null before
/// its first day. [today] anchors start-anytime campaigns.
int? dayNumberFor(Campaign campaign, DateTime date, DateTime today) {
  DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);
  final start = campaign.startMode == 'join'
      ? dateOnly(today)
      : campaign.startDate == null
      ? null
      : dateOnly(campaign.startDate!);
  if (start == null) return null;
  final on = dateOnly(date);
  if (on.isBefore(start)) return null;
  final days = on.difference(start).inDays;
  return switch (campaign.cadence) {
    'weekly' => days ~/ 7 + 1,
    'monthly' =>
      (on.year - start.year) * 12 +
          on.month -
          start.month -
          (on.day < start.day ? 1 : 0) +
          1,
    _ => days + 1,
  };
}
