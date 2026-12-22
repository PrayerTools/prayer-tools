import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/data/sample/sample_repositories.dart';
import 'package:mobile_prayer_tools/state/prayer.dart';

import 'harness.dart';

void main() {
  late Harness h;
  late PrayerArea prayer;

  setUp(() async {
    h = await Harness.create();
    prayer = PrayerArea(
      db: h.db,
      outbox: h.outbox,
      identity: h.identity,
      account: h.account,
      content: SamplePrayerContentRepository(),
      campaignOf: (_) => null,
    );
    await h.identity.ensureRegistered();
  });
  tearDown(() => h.close());

  Future<List<PrayerRecord>> records() => (h.db.select(
    h.db.prayerRecords,
  )..orderBy([(r) => OrderingTerm(expression: r.id)])).get();

  test(
    'history merges by id: the server wins, the phone keeps its own',
    () async {
      await h.db
          .into(h.db.prayerRecords)
          .insert(
            PrayerRecordsCompanion.insert(
              id: 'a',
              campaignKey: 'pray-paris~2027',
              seconds: 60,
              openedAt: DateTime.utc(2027, 1, 1, 8),
              prayedAt: DateTime.utc(2027, 1, 1, 8, 1),
            ),
          );
      await h.db
          .into(h.db.prayerRecords)
          .insert(
            PrayerRecordsCompanion.insert(
              id: 'phone-only',
              campaignKey: 'pray-paris~2027',
              seconds: 30,
              openedAt: DateTime.utc(2026, 1, 1),
              prayedAt: DateTime.utc(2026, 1, 1),
            ),
          );
      h.account.history = {
        'sessions': [
          {
            'id': 'a',
            'site': 'pray-paris',
            'campaign': '2027',
            'day': 3,
            'started_at': '2027-01-01T08:00:00Z',
            'ended_at': '2027-01-01T08:05:00Z',
            'seconds': 300,
          },
          {
            'id': 'b',
            'site': 'pray-tokyo',
            'campaign': 'lent',
            'day': null,
            'started_at': '2027-01-02T08:00:00Z',
            'ended_at': '2027-01-02T08:02:00Z',
            'seconds': 120,
          },
        ],
      };
      await prayer.restoreHistory();
      final all = await records();
      expect(all.map((r) => (r.id, r.campaignKey, r.seconds)), [
        ('a', 'pray-paris~2027', 300),
        ('b', 'pray-tokyo~lent', 120),
        ('phone-only', 'pray-paris~2027', 30),
      ]);
    },
  );
}
