import 'dart:convert';

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../../models/campaign_form.dart';
import '../../models/campaign_stats.dart';
import '../../models/coverage.dart';
import '../../models/platform_links.dart';
import '../../models/prayer_content.dart';
import '../../services/app_log.dart';
import '../repositories.dart';
import 'api_client.dart';

/// Campaigns from the server: the directory's sites, each site's campaigns
/// from `/v1/sites/<slug>`, and each campaign's landing and about pages from
/// `/v1/sites/<slug>/pages/<campaign>` in the language asked for (decision
/// D7).
class ApiCampaignRepository implements CampaignRepository {
  ApiCampaignRepository(this._client);

  final ApiClient _client;

  /// The directory's largest page.
  static const int _pageSize = 50;

  @override
  Future<List<Campaign>> list({required String language}) async {
    final sites = await _directorySlugs();
    final perSite = await Future.wait(
      sites.map((site) => _siteCampaigns(site, language)),
    );
    return [for (final campaigns in perSite) ...campaigns];
  }

  Future<List<String>> _directorySlugs() async {
    final slugs = <String>[];
    for (var page = 1; ; page++) {
      final body = asJsonObject(
        await _client.get(
          _client.config.api('/v1/directory', {
            'per_page': '$_pageSize',
            'page': '$page',
          }),
        ),
        'directory',
      );
      final sites = body['sites'] as List<dynamic>? ?? const [];
      for (final s in sites) {
        slugs.add((s as Map<String, dynamic>)['slug'] as String);
      }
      final total = (body['total'] as num?)?.toInt() ?? 0;
      if (sites.isEmpty || slugs.length >= total) return slugs;
    }
  }

  Future<Map<String, dynamic>> _site(String site, String language) async =>
      asJsonObject(
        await _client.get(
          _client.config.api('/v1/sites/$site', {'language': language}),
        ),
        'site',
      );

  @override
  Future<({String? current, List<String> slugs})> siteCampaigns(
    String site, {
    required String language,
  }) async {
    final body = await _site(site, language);
    return (
      current:
          (body['current_campaign'] as Map<String, dynamic>?)?['slug']
              as String?,
      slugs: [
        for (final c in body['campaigns'] as List<dynamic>? ?? const [])
          (c as Map<String, dynamic>)['slug'] as String,
      ],
    );
  }

  /// Every campaign of [site] that has a landing page. A site or campaign
  /// that fails to load is left out, so one broken site (a custom domain
  /// whose certificate has lapsed, say) doesn't empty the whole list.
  Future<List<Campaign>> _siteCampaigns(String site, String language) async {
    try {
      final body = await _site(site, language);
      final campaigns = [
        for (final c in body['campaigns'] as List<dynamic>? ?? const [])
          c as Map<String, dynamic>,
      ];
      final loaded = await Future.wait(
        campaigns.map(
          (c) => _page(
            site,
            c['slug'] as String,
            language,
          ).then((view) => Campaign.fromView(view, api: c)),
        ),
      );
      return loaded;
    } on ApiException catch (e, s) {
      reportError(e, s, reason: 'campaigns of $site failed to load');
      return const [];
    }
  }

  /// A campaign's landing page, or its [page] (`/about`, `/stats`), as the site's own
  /// `/api/view` would give it, in [language] when the site offers it.
  Future<Map<String, dynamic>> _page(
    String site,
    String campaign,
    String language, {
    String page = '',
  }) async => asJsonObject(
    await _client.get(
      _client.config.api(
        '/v1/sites/$site/pages/${Uri.encodeComponent(campaign)}'
        '$page',
        {'language': language},
      ),
    ),
    'campaign page$page',
  );

  @override
  Future<CampaignDetail> detail(String slug, {required String language}) async {
    final key = parseCampaignKey(slug);
    if (key == null) throw ArgumentError.value(slug, 'slug');
    final (site, campaign) = key;
    final landing = await _page(site, campaign, language);
    Map<String, dynamic>? about;
    try {
      about = await _page(site, campaign, language, page: '/about');
    } on ApiException catch (e) {
      if (e.statusCode != 404) rethrow;
    }
    return CampaignDetail.fromViews(landing, about);
  }

  @override
  Future<CampaignStats> stats(String slug, {required String language}) async {
    final (site, campaign) = parseCampaignKey(slug)!;
    final view = await _page(site, campaign, language, page: '/stats');
    final stats = CampaignStats.fromJson(
      (view['page'] as Map<String, dynamic>)['stats'],
    );
    if (stats == null) throw const ApiException(404, 'No stats');
    return stats;
  }

  @override
  Future<Coverage> coverage(String slug) async {
    final (site, campaign) = parseCampaignKey(slug)!;
    return Coverage.fromJson(
      asJsonObject(
        await _client.get(
          _client.config.api('/v1/sites/$site/coverage', {
            'campaign': campaign,
          }),
          policy: CachePolicy.refresh,
        ),
        'coverage',
      ),
    );
  }

  @override
  Future<List<FormQuestion>> contactQuestions(
    String site, {
    required String language,
  }) async => FormQuestion.listFromJson(
    asJsonObject(
      await _client.get(
        _client.config.api('/v1/sites/$site/contact', {'language': language}),
      ),
      'contact form',
    )['fields'],
  );

  @override
  Future<PlatformLinks> platform() async => PlatformLinks.fromJson(
    asJsonObject(
      await _client.get(_client.config.api('/v1/platform')),
      'platform',
    ),
  );
}

/// Prayer content from `/v1/sites/<slug>/content/<day>`.
class ApiPrayerContentRepository implements PrayerContentRepository {
  ApiPrayerContentRepository(this._client);

  final ApiClient _client;

  @override
  Future<String> dayBody({
    required String slug,
    required int day,
    required String language,
    bool refresh = false,
  }) async {
    final key = parseCampaignKey(slug);
    if (key == null) throw PrayerContentNotFound(slug, day);
    try {
      final body = await _client.get(
        _client.config.api('/v1/sites/${key.$1}/content/$day', {
          'campaign': key.$2,
          'language': language,
        }),
        policy: refresh ? CachePolicy.refresh : CachePolicy.cacheFirst,
      );
      return jsonEncode(body);
    } on ApiException catch (e) {
      if (e.statusCode == 404) throw PrayerContentNotFound(slug, day);
      rethrow;
    }
  }

  @override
  Future<int?> prayingNow(String siteSlug) async {
    // A count from the past means nothing: never the stored copy.
    final body = asJsonObject(
      await _client.get(
        _client.config.api('/v1/sites/$siteSlug'),
        policy: CachePolicy.refresh,
      ),
      'site',
    );
    return (body['praying_now'] as num?)?.toInt();
  }
}

/// The device's own requests to `/v1`, authed with its credential.
class ApiAccountRepository implements AccountRepository {
  ApiAccountRepository(this._client);

  final ApiClient _client;

  Uri _api(String path) => _client.config.api(path);

  @override
  Future<DeviceRegistration> registerDevice(Map<String, dynamic> body) async {
    final json = asJsonObject(
      await _client.send(
        'POST',
        _api('/v1/devices'),
        body: body,
        authed: false,
      ),
      'device registration',
    );
    return DeviceRegistration(
      deviceId: json['device_id'] as String,
      accountId: json['intercessor_id'] as String,
      credential: json['credential'] as String,
    );
  }

  @override
  Future<void> patchDevice(Map<String, dynamic> body) =>
      _client.send('PATCH', _api('/v1/devices/me'), body: body);

  @override
  Future<void> forgetDevice() => _client.send('DELETE', _api('/v1/devices/me'));

  @override
  Future<Map<String, dynamic>> signIn(Map<String, dynamic> body) async =>
      asJsonObject(
        await _client.send('POST', _api('/v1/devices/me/identity'), body: body),
        'sign-in',
      );

  @override
  Future<void> requestEmailCode(Map<String, dynamic> body) =>
      _client.send('POST', _api('/v1/devices/me/email'), body: body);

  @override
  Future<Map<String, dynamic>> confirmEmailCode(
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send(
      'POST',
      _api('/v1/devices/me/email/confirm'),
      body: body,
    ),
    'sign-in',
  );

  @override
  Future<Map<String, dynamic>> notify(
    String site,
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send('POST', _api('/v1/sites/$site/notify'), body: body),
    'notify',
  );

  @override
  Future<Map<String, dynamic>> putSubscription(
    String site,
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send('PUT', _api('/v1/sites/$site/subscription'), body: body),
    'subscription',
  );

  @override
  Future<void> deleteSubscription(String site) =>
      _client.send('DELETE', _api('/v1/sites/$site/subscription'));

  @override
  Future<Map<String, dynamic>> postCommitment(
    String site,
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send('POST', _api('/v1/sites/$site/commitments'), body: body),
    'commitment',
  );

  @override
  Future<Map<String, dynamic>> patchCommitment(
    String site,
    String id,
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send(
      'PATCH',
      _api('/v1/sites/$site/commitments/$id'),
      body: body,
    ),
    'commitment',
  );

  @override
  Future<void> deleteCommitment(String site, String id) =>
      _client.send('DELETE', _api('/v1/sites/$site/commitments/$id'));

  @override
  Future<void> leaveCampaign(String site, Map<String, dynamic> body) =>
      _client.send('POST', _api('/v1/sites/$site/leave'), body: body);

  @override
  Future<void> amen(String site, Map<String, dynamic> body) =>
      _client.send('POST', _api('/v1/sites/$site/amen'), body: body);

  @override
  Future<int?> ping(String site, Map<String, dynamic> body) async {
    final json = await _client.send(
      'POST',
      _api('/v1/sites/$site/pings'),
      body: body,
    );
    return json is Map<String, dynamic>
        ? (json['praying_now'] as num?)?.toInt()
        : null;
  }

  @override
  Future<void> collect(Map<String, dynamic> body) =>
      _client.send('POST', _api('/v1/collect'), body: body);

  @override
  Future<Map<String, dynamic>> myHistory() async => asJsonObject(
    await _client.get(_api('/v1/me/history'), authed: true),
    'history',
  );

  @override
  Future<Map<String, dynamic>> mySubscriptions({
    Map<String, String> held = const {},
  }) async {
    var uri = _api('/v1/me/subscriptions');
    if (held.isNotEmpty) {
      uri = uri.replace(
        queryParameters: {
          ...uri.queryParameters,
          'held': [for (final e in held.entries) '${e.key}:${e.value}']
              .join(','),
        },
      );
    }
    return asJsonObject(await _client.get(uri, authed: true), 'subscriptions');
  }

  @override
  Future<Map<String, dynamic>> exportMyData() async => asJsonObject(
    await _client.get(_api('/v1/me/export'), authed: true),
    'export',
  );

  @override
  Future<Map<String, dynamic>> deletionPreview() async => asJsonObject(
    await _client.get(_api('/v1/me/deletion'), authed: true),
    'deletion',
  );

  @override
  Future<Map<String, dynamic>> deleteAccount() async =>
      asJsonObject(await _client.send('POST', _api('/v1/me/delete')), 'delete');

  Future<void> _post(String path, Map<String, dynamic> body) =>
      _client.send('POST', _api(path), body: body);

  @override
  Future<void> report(String site, Map<String, dynamic> body) =>
      _post('/v1/sites/$site/report', body);

  @override
  Future<void> sendContact(String site, Map<String, dynamic> body) =>
      _post('/v1/sites/$site/contact', body);

  @override
  Future<void> sendStory(String site, Map<String, dynamic> body) =>
      _post('/v1/sites/$site/story', body);

  @override
  Future<void> sendSignupDetails(String site, Map<String, dynamic> body) =>
      _post('/v1/sites/$site/details', body);

  @override
  Future<Map<String, dynamic>> myAccount() async => asJsonObject(
    await _client.get(_api('/v1/me/account'), authed: true),
    'account',
  );

  @override
  Future<Map<String, dynamic>> updateAccount(Map<String, dynamic> body) async =>
      asJsonObject(
        await _client.send('PATCH', _api('/v1/me/account'), body: body),
        'account',
      );

  @override
  Future<void> requestEmailChange(Map<String, dynamic> body) =>
      _post('/v1/me/account/email', body);

  @override
  Future<Map<String, dynamic>> confirmEmailChange(
    Map<String, dynamic> body,
  ) async => asJsonObject(
    await _client.send(
      'POST',
      _api('/v1/me/account/email/confirm'),
      body: body,
    ),
    'account',
  );

  @override
  Future<String> webLink() async {
    final json = asJsonObject(
      await _client.send('POST', _api('/v1/me/account/web-link')),
      'web link',
    );
    return json['url'] as String;
  }
}
