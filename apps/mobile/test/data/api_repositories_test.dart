import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:mobile_prayer_tools/config/server_config.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/data/api/api_repositories.dart';
import 'package:mobile_prayer_tools/data/sample/sample_repositories.dart';
import 'package:mobile_prayer_tools/models/prayer_content.dart';
import 'package:mobile_prayer_tools/models/platform_links.dart';

/// The real `/v1` responses recorded in
/// `assets/sample/api/`, served by request: the API's contract as the app
/// last saw it (decision D18).
class _RecordedServer {
  _RecordedServer() {
    const root = 'assets/sample/api';
    directory = jsonDecode(
      File('$root/directory.json').readAsStringSync(),
    ) as Map<String, dynamic>;
    for (final s in directory['sites'] as List<dynamic>) {
      final slug = (s as Map<String, dynamic>)['slug'] as String;
      final file = jsonDecode(
        File('$root/sites/$slug.json').readAsStringSync(),
      ) as Map<String, dynamic>;
      sites[slug] = file['responses'] as Map<String, dynamic>;
    }
  }

  late final Map<String, dynamic> directory;
  final Map<String, Map<String, dynamic>> sites = {};
  final List<Uri> requests = [];
  bool offline = false;

  http.Response _json(Object? body, [int status = 200]) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );

  Future<http.Response> handle(http.Request request) async {
    requests.add(request.url);
    if (offline) throw const SocketException('offline');
    final url = request.url;
    final host = url.host;
    if (host == 'api.localhost') {
      if (url.path == '/v1/directory') return _json(directory);
      final site = RegExp(r'^/v1/sites/([^/]+)').firstMatch(url.path)?[1];
      final responses = sites[site];
      if (responses == null) {
        return _json({'statusMessage': 'Site not found'}, 404);
      }
      final key = url.path.contains('/content/')
          ? '${url.path}?campaign=${url.queryParameters['campaign']}'
          : url.path;
      final body = responses[key];
      return body == null
          ? _json({'statusMessage': 'Not found'}, 404)
          : _json(body);
    }
    return _json({'statusMessage': 'Not found'}, 404);
  }
}

class _MemoryCache implements ResponseCache {
  final Map<String, String> stored = {};

  @override
  Future<String?> read(Uri uri) async => stored['$uri'];

  @override
  Future<void> write(Uri uri, String body) async => stored['$uri'] = body;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late _RecordedServer server;
  late _MemoryCache cache;
  late ApiClient client;

  setUp(() {
    server = _RecordedServer();
    cache = _MemoryCache();
    client = ApiClient(
      config: const ServerConfig('localhost:3031'),
      httpClient: MockClient(server.handle),
      cache: cache,
    );
  });

  test('hosts follow the base host', () {
    const local = ServerConfig('localhost:3031');
    expect(
      '${local.api('/v1/directory')}',
      'http://api.localhost:3031/v1/directory',
    );
    expect('${local.platform('/my')}', 'http://localhost:3031/my');
    const live = ServerConfig('prayer.tools');
    expect(
      '${live.api('/v1/me/subscriptions')}',
      'https://api.prayer.tools/v1/me/subscriptions',
    );
    expect('${live.platform('/my')}', 'https://prayer.tools/my');
  });

  test('the campaign list from the API matches the recorded sample', () async {
    final fromApi = await ApiCampaignRepository(client).list(language: 'en');
    final fromSample = await SampleCampaignRepository().list(language: 'en');
    expect(
      [for (final c in fromApi) c.slug]..sort(),
      [for (final c in fromSample) c.slug]..sort(),
    );
    expect(fromApi.every((c) => c.campaignId != null), isTrue);
  });

  test('details load the landing and about pages', () async {
    final first = (await SampleCampaignRepository().list(language: 'en')).first;
    final detail = await ApiCampaignRepository(client)
        .detail(first.slug, language: 'en');
    expect(detail.campaign.slug, first.slug);
  });

  test('pages are asked for in the language given', () async {
    final first = (await SampleCampaignRepository().list(language: 'en')).first;
    await ApiCampaignRepository(client).detail(first.slug, language: 'fr');
    final pages = [
      for (final u in server.requests)
        if (u.path.contains('/pages/')) u,
    ];
    expect(pages, isNotEmpty);
    expect(pages.every((u) => u.queryParameters['language'] == 'fr'), isTrue);
  });

  test('a day of prayer is stored and read from the device after', () async {
    final repo = ApiPrayerContentRepository(client);
    final first = (await SampleCampaignRepository().list(language: 'en'))
        .firstWhere((c) => c.startDate != null);
    final body = await repo.dayBody(slug: first.slug, day: 1, language: 'en');
    expect(PrayerContentResponse.fromJson(jsonDecode(body)).day, 1);

    server.offline = true;
    final offline = await repo.dayBody(
      slug: first.slug,
      day: 1,
      language: 'en',
    );
    expect(offline, body);
    await expectLater(
      repo.dayBody(slug: first.slug, day: 1, language: 'en', refresh: true),
      throwsA(isA<ApiException>().having((e) => e.isNetwork, 'network', true)),
    );
  });

  test('a day with no prayer is "not found"', () async {
    final first = (await SampleCampaignRepository().list(language: 'en')).first;
    await expectLater(
      ApiPrayerContentRepository(client)
          .dayBody(slug: first.slug, day: 9999, language: 'en'),
      throwsA(isA<PrayerContentNotFound>()),
    );
  });

  test('the platform links work with and without the admin page', () {
    final json = {
      'donate_url': null,
      'privacy_url': 'https://prayer.tools/privacy',
      'terms_url': 'https://prayer.tools/terms',
    };
    // A server, or a stored copy, from before the field.
    expect(PlatformLinks.fromJson(json).adminAccountUrl, isNull);
    const url = 'https://admin.example.org/account';
    expect(
      PlatformLinks.fromJson({...json, 'admin_account_url': url})
          .adminAccountUrl,
      url,
    );
  });

  test('a refusal carries how long to wait', () async {
    final limited = ApiClient(
      config: client.config,
      httpClient: MockClient(
        (_) async => http.Response('{}', 429, headers: {'retry-after': '90'}),
      ),
    );
    await expectLater(
      limited.get(limited.config.api('/v1/sites')),
      throwsA(
        isA<ApiException>().having(
          (e) => e.retryAfter,
          'retryAfter',
          const Duration(seconds: 90),
        ),
      ),
    );
  });

  test('an error carries the server\'s status message', () async {
    await expectLater(
      client.get(client.config.api('/v1/sites/nowhere')),
      throwsA(
        isA<ApiException>()
            .having((e) => e.statusCode, 'status', 404)
            .having((e) => e.message, 'message', 'Site not found'),
      ),
    );
  });

  test(
    'an authed request without a credential never leaves the device',
    () async {
      await expectLater(
        ApiAccountRepository(client).mySubscriptions(),
        throwsA(isA<ApiException>().having((e) => e.statusCode, 'status', 401)),
      );
      expect(server.requests, isEmpty);
    },
  );
}
