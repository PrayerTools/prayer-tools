import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/repositories.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/state/prayer.dart';

import 'harness.dart';

/// Answers each site's praying-now count from [counts].
class _Counts implements PrayerContentRepository {
  final Map<String, int?> counts = {};

  @override
  Future<int?> prayingNow(String siteSlug) async => counts[siteSlug];

  @override
  Future<String> dayBody({
    required String slug,
    required int day,
    required String language,
    bool refresh = false,
  }) => throw UnimplementedError();
}

void main() {
  late Harness h;
  late _Counts content;
  late PrayerArea prayer;
  var now = DateTime.utc(2027, 1, 1, 8);

  const paris = Campaign(
    siteSlug: 'pray-paris',
    campaignSlug: '2027',
    campaignId: '00000000-0000-4000-8000-000000000001',
    name: 'Paris',
    siteName: 'Paris',
    state: CampaignState.active,
    template: CampaignTemplate.other,
    side: false,
    startMode: 'date',
    cadence: 'daily',
  );

  setUp(() async {
    h = await Harness.create();
    content = _Counts();
    prayer = PrayerArea(
      db: h.db,
      outbox: h.outbox,
      identity: h.identity,
      account: h.account,
      content: content,
      campaignOf: (key) => key == paris.slug ? paris : null,
      clock: () => now,
    );
    await h.identity.ensureRegistered();
  });
  tearDown(() => h.close());

  test('a site that hides praying now clears the count', () async {
    content.counts['pray-paris'] = 4;
    await prayer.refreshPrayingNow('pray-paris');
    expect(prayer.prayingNow.value, 4);

    h.account.answer('ping', (_) => null);
    await prayer.ping(
      campaignKey: paris.slug,
      sessionId: prayer.newSessionId(),
      day: 1,
      language: 'en',
    );
    expect(prayer.prayingNow.value, isNull);
  });

  test(
    'moving to another site drops the last count and fetches at once',
    () async {
      content.counts['pray-paris'] = 4;
      content.counts['hidden'] = null;
      await prayer.refreshPrayingNow('pray-paris');
      now = now.add(const Duration(seconds: 30));
      await prayer.refreshPrayingNow('hidden');
      expect(prayer.prayingNow.value, isNull);

      content.counts['pray-paris'] = 6;
      await prayer.refreshPrayingNow('pray-paris');
      expect(prayer.prayingNow.value, 6);
    },
  );
}
