import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/sample/sample_repositories.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/models/prayer_content.dart';

/// The bundled sample data is recorded from a real server
/// (`scripts/record-mobile-sample.ts`), so these check the app reads those
/// responses, not any particular campaign's details.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  final campaigns = SampleCampaignRepository();
  final content = SamplePrayerContentRepository();

  test(
    'every recorded campaign becomes a card, with a key per campaign',
    () async {
      final list = await campaigns.list(language: 'en');
      expect(list, isNotEmpty);
      final keys = list.map((c) => c.slug).toSet();
      expect(keys.length, list.length, reason: 'campaign keys are unique');
      for (final c in list) {
        expect(parseCampaignKey(c.slug), (c.siteSlug, c.campaignSlug));
      }
    },
  );

  test(
    'details open for every campaign, ended ones on the between page',
    () async {
      for (final c in await campaigns.list(language: 'en')) {
        final detail = await campaigns.detail(c.slug, language: 'en');
        expect(detail.slug, c.slug);
        expect(
          detail.between != null,
          c.state == CampaignState.ended,
          reason: c.slug,
        );
        if (detail.between == null) expect(detail.sections, isNotEmpty);
      }
    },
  );

  test('dates map to the same day number the server shows as today', () async {
    // Each landing view carries the server's day number (`todayEntry`) on
    // the day it was recorded (`page.run.today`).
    for (final c in await campaigns.list(language: 'en')) {
      if (c.state != CampaignState.active || c.startMode == 'join') continue;
      final file = jsonDecode(
        await rootBundle.loadString(
          'assets/sample/api/sites/${c.siteSlug}.json',
        ),
      ) as Map<String, dynamic>;
      final view =
          (file['responses']
                  as Map<String, dynamic>)['/api/view?path=/${c.campaignSlug}']
              as Map<String, dynamic>;
      final page = view['page'] as Map<String, dynamic>;
      final recordedOn = DateTime.parse(
        (page['run'] as Map<String, dynamic>)['today'] as String,
      );
      final todayEntry =
          ((view['site'] as Map<String, dynamic>)['campaign']
                  as Map<String, dynamic>)['todayEntry']
              as int;
      expect(
        dayNumberFor(c, recordedOn, recordedOn),
        todayEntry,
        reason: c.slug,
      );
    }
  });

  test('a day with content returns the API body; one without throws', () async {
    final list = await campaigns.list(language: 'en');
    final c = list.firstWhere(
      (c) => c.state == CampaignState.active && c.startDate != null,
    );
    final body = await content.dayBody(
      slug: c.slug,
      date: c.startDate!,
      language: 'en',
    );
    final parsed = PrayerContentResponse.fromJson(
      jsonDecode(body) as Map<String, dynamic>,
    );
    expect(parsed.day, 1);
    expect(parsed.hasContent, isTrue);
    await expectLater(
      content.dayBody(
        slug: c.slug,
        date: c.startDate!.subtract(const Duration(days: 1)),
        language: 'en',
      ),
      throwsA(isA<PrayerContentNotFound>()),
    );
  });

  test('day numbers follow the cadence', () {
    Campaign withCadence(String cadence) => Campaign(
      siteSlug: 's',
      campaignSlug: 'c',
      name: 'n',
      siteName: 'n',
      state: CampaignState.active,
      template: CampaignTemplate.other,
      side: false,
      startMode: 'date',
      cadence: cadence,
      startDate: DateTime(2026, 1, 31),
    );
    final today = DateTime(2026, 12, 4);
    expect(dayNumberFor(withCadence('daily'), DateTime(2026, 2, 2), today), 3);
    expect(dayNumberFor(withCadence('weekly'), DateTime(2026, 2, 7), today), 2);
    expect(
      dayNumberFor(withCadence('monthly'), DateTime(2026, 2, 28), today),
      1,
    );
    expect(
      dayNumberFor(withCadence('monthly'), DateTime(2026, 3, 31), today),
      3,
    );
    expect(
      dayNumberFor(withCadence('daily'), DateTime(2026, 1, 30), today),
      null,
    );
  });
}
