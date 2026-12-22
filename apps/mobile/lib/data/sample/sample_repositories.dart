import 'dart:convert';
import 'dart:developer' as developer;

import 'package:flutter/services.dart' show rootBundle;

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../../models/campaign_form.dart';
import '../../models/campaign_stats.dart';
import '../../models/coverage.dart';
import '../../models/platform_links.dart';
import '../../models/prayer_content.dart';
import '../api/api_client.dart';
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
      sites[site]?['/v1/sites/$site/pages/$campaign'] as Map<String, dynamic>?;

  Map<String, dynamic>? about(String site, String campaign) =>
      sites[site]?['/v1/sites/$site/pages/$campaign/about']
          as Map<String, dynamic>?;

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
            Campaign.fromView(view, api: c),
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

  @override
  Future<({String? current, List<String> slugs})> siteCampaigns(
    String site, {
    required String language,
  }) async {
    final rec = await _Recording.load();
    if (!rec.sites.containsKey(site)) throw Exception('No sample site "$site"');
    final body = rec.site(site);
    return (
      current:
          (body['current_campaign'] as Map<String, dynamic>?)?['slug']
              as String?,
      slugs: [
        for (final c in body['campaigns'] as List<dynamic>)
          (c as Map<String, dynamic>)['slug'] as String,
      ],
    );
  }

  /// The stats page when it was recorded, else what the campaign's own page
  /// says of its progress.
  @override
  Future<CampaignStats> stats(String slug, {required String language}) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    final (site, campaign) = parseCampaignKey(slug)!;
    final recorded =
        rec.sites[site]?['/v1/sites/$site/pages/$campaign/stats']
            as Map<String, dynamic>?;
    final page =
        (recorded ?? rec.landing(site, campaign))?['page']
            as Map<String, dynamic>?;
    return CampaignStats.fromJson(page?['stats']) ??
        CampaignStats.fromJson({'progress': page?['progress']})!;
  }

  /// Live coverage has no sample: the picker shows its own error.
  @override
  Future<Coverage> coverage(String slug) async =>
      throw const ApiException(null, 'No server');

  @override
  Future<List<FormQuestion>> contactQuestions(
    String site, {
    required String language,
  }) async => const [];

  /// The production links: the sample has no server to ask. No donation
  /// page is set up yet, so no Give link shows.
  @override
  Future<PlatformLinks> platform() async => const PlatformLinks(
    donateUrl: null,
    privacyUrl: 'https://prayer.tools/privacy',
    termsUrl: 'https://prayer.tools/terms',
  );
}

/// Prayer content from the recorded content days.
class SamplePrayerContentRepository implements PrayerContentRepository {
  @override
  Future<String> dayBody({
    required String slug,
    required int day,
    required String language,
    bool refresh = false,
  }) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    final key = parseCampaignKey(slug);
    final body = key == null ? null : rec.content(key.$1, key.$2, day);
    if (body == null) throw PrayerContentNotFound(slug, day);
    return jsonEncode(body);
  }

  @override
  Future<int?> prayingNow(String siteSlug) async {
    final rec = await _Recording.load();
    await Future<void>.delayed(sampleLatency);
    if (!rec.sites.containsKey(siteSlug)) return null;
    return (rec.site(siteSlug)['praying_now'] as num?)?.toInt();
  }
}

/// Accepts everything the app sends and keeps nothing, so the app runs on
/// sample data with no server. Each call is logged.
class SampleAccountRepository implements AccountRepository {
  int _nextCommitment = 0;

  void _log(String what) =>
      developer.log('sample data: $what not sent', name: 'sample_repositories');

  @override
  Future<DeviceRegistration> registerDevice(Map<String, dynamic> body) async {
    _log('device registration');
    return const DeviceRegistration(
      deviceId: 'sample-device',
      accountId: 'sample-account',
      credential: 'sample-credential',
    );
  }

  @override
  Future<void> patchDevice(Map<String, dynamic> body) async =>
      _log('device update');

  @override
  Future<void> forgetDevice() async => _log('sign-out');

  @override
  Future<Map<String, dynamic>> exportMyData() async {
    _log('data download');
    return {'email': null, 'name': null, 'sites': <dynamic>[]};
  }

  @override
  Future<Map<String, dynamic>> deletionPreview() async => {
    'keeps': null,
    'champion_of': <dynamic>[],
  };

  @override
  Future<Map<String, dynamic>> deleteAccount() async {
    _log('account deletion');
    return {'ok': true, 'account_deleted': true};
  }

  @override
  Future<Map<String, dynamic>> signIn(Map<String, dynamic> body) async {
    _log('sign-in with ${body['provider']}');
    return {
      'intercessor_id': 'sample-account',
      'name': 'Sample',
      'email': 'sample@example.com',
    };
  }

  @override
  Future<void> requestEmailCode(Map<String, dynamic> body) async =>
      _log('email code (any six digits work)');

  @override
  Future<Map<String, dynamic>> confirmEmailCode(
    Map<String, dynamic> body,
  ) async {
    _log('email sign-in');
    return {
      'intercessor_id': 'sample-account',
      'name': body['name'],
      'email': body['email'],
      'can_edit': true,
    };
  }

  @override
  Future<Map<String, dynamic>> notify(
    String site,
    Map<String, dynamic> body,
  ) async {
    _log('notify request on $site');
    return {'ok': true, 'already': false, 'email': body['email']};
  }

  @override
  Future<Map<String, dynamic>> putSubscription(
    String site,
    Map<String, dynamic> body,
  ) async {
    _log('subscription to $site');
    return {'id': 'sample-subscription', 'status': 'active', ...body};
  }

  @override
  Future<void> deleteSubscription(String site) async =>
      _log('unsubscribe from $site');

  @override
  Future<Map<String, dynamic>> postCommitment(
    String site,
    Map<String, dynamic> body,
  ) async {
    _log('prayer time on $site');
    return {'id': 'sample-${_nextCommitment++}', ...body};
  }

  @override
  Future<Map<String, dynamic>> patchCommitment(
    String site,
    String id,
    Map<String, dynamic> body,
  ) async {
    _log('prayer time change on $site');
    return {'id': id, ...body};
  }

  @override
  Future<void> deleteCommitment(String site, String id) async =>
      _log('prayer time removal on $site');

  @override
  Future<void> leaveCampaign(String site, Map<String, dynamic> body) async =>
      _log('campaign left on $site: ${jsonEncode(body)}');

  @override
  Future<void> amen(String site, Map<String, dynamic> body) async =>
      _log('amen on $site: ${jsonEncode(body)}');

  @override
  Future<int?> ping(String site, Map<String, dynamic> body) async {
    _log('ping on $site');
    return null;
  }

  @override
  Future<void> collect(Map<String, dynamic> body) async =>
      _log('analytics event ${body['event_type']}');

  /// The sample account knows nothing the device doesn't.
  @override
  Future<Map<String, dynamic>> myHistory() async =>
      throw UnsupportedError('No server');

  /// The sample account knows nothing the device doesn't, so the pull has
  /// nothing to merge.
  @override
  Future<Map<String, dynamic>> mySubscriptions({
    Map<String, String> held = const {},
  }) async => throw UnsupportedError('No server');

  @override
  Future<void> report(String site, Map<String, dynamic> body) async =>
      _log('report of $site: ${body['reason']}');

  @override
  Future<void> sendContact(String site, Map<String, dynamic> body) async =>
      _log('message to $site');

  @override
  Future<void> sendStory(String site, Map<String, dynamic> body) async =>
      _log('story for $site');

  @override
  Future<void> sendSignupDetails(
    String site,
    Map<String, dynamic> body,
  ) async => _log('sign-up details for $site');

  @override
  Future<Map<String, dynamic>> myAccount() async =>
      throw UnsupportedError('No server');

  @override
  Future<Map<String, dynamic>> updateAccount(Map<String, dynamic> body) async {
    _log('name change');
    return {
      'name': body['name'],
      'email': 'sample@example.com',
      'can_edit': true,
    };
  }

  @override
  Future<void> requestEmailChange(Map<String, dynamic> body) async =>
      _log('email change (any six digits work)');

  @override
  Future<Map<String, dynamic>> confirmEmailChange(
    Map<String, dynamic> body,
  ) async => {'name': 'Sample', 'email': body['email'], 'can_edit': true};

  @override
  Future<String> webLink() async => throw UnsupportedError('No server');
}
