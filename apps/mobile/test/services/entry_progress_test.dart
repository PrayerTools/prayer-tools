import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/services/campaign_days.dart';
import 'package:mobile_prayer_tools/services/entry_progress.dart';

void main() {
  final mon = DateTime(2026, 3, 16);
  final tue = DateTime(2026, 3, 17);

  group('EntryProgress', () {
    test('a day prayed opens the next one the day after', () {
      const start = EntryProgress.start;
      expect(start.latest('daily', mon, 30), 1);
      final after = start.prayed(1, 'daily', mon, 30);
      expect(after, const EntryProgress(done: 1, advancedOn: '2026-03-16'));
      // Still day 1 today; day 2 tomorrow.
      expect(after.latest('daily', mon, 30), 1);
      expect(after.latest('daily', tue, 30), 2);
    });

    test(
      'skipped days wait: the next day is the one after the last prayed',
      () {
        const p = EntryProgress(done: 3, advancedOn: '2026-03-01');
        expect(p.latest('daily', tue, 30), 4);
      },
    );

    test('praying twice in a day, or an earlier day, moves nobody on', () {
      final p = EntryProgress.start.prayed(1, 'daily', mon, 30);
      expect(p.prayed(2, 'daily', mon, 30), p);
      final later = p.prayed(2, 'daily', tue, 30);
      expect(later.done, 2);
      expect(later.prayed(1, 'daily', DateTime(2026, 3, 18), 30), later);
    });

    test('weekly and monthly campaigns move on once a week or a month', () {
      const p = EntryProgress(done: 1, advancedOn: '2026-03-16');
      expect(p.latest('weekly', DateTime(2026, 3, 22), 10), 1);
      expect(p.latest('weekly', DateTime(2026, 3, 23), 10), 2);
      expect(p.latest('monthly', DateTime(2026, 3, 31), 12), 1);
      expect(p.latest('monthly', DateTime(2026, 4, 1), 12), 2);
    });

    test('finished stays on the last day and moves no further', () {
      const p = EntryProgress(done: 30, advancedOn: '2026-03-01');
      expect(p.finished(30), isTrue);
      expect(p.latest('daily', tue, 30), 30);
      expect(p.prayed(31, 'daily', tue, 30), p);
      // One that never ends never finishes.
      expect(p.finished(null), isFalse);
      expect(p.latest('daily', tue, null), 31);
    });

    test('the further of two counts wins', () {
      const device = EntryProgress(done: 2);
      const server = EntryProgress(done: 5, advancedOn: '2026-03-10');
      expect(device.furthest(server), server);
      expect(server.furthest(device), server);
    });
  });

  group('a date campaign\'s days', () {
    Campaign dated({
      DateTime? start,
      DateTime? end,
      String startMode = 'date',
    }) => Campaign(
      siteSlug: 's',
      campaignSlug: 'c',
      name: 'n',
      siteName: 'n',
      state: CampaignState.active,
      template: CampaignTemplate.other,
      side: false,
      startMode: startMode,
      cadence: 'daily',
      startDate: start,
      endDate: end,
    );

    test('before its start it hasn\'t started, and says in how long', () {
      final c = dated(start: DateTime(2026, 3, 21));
      expect(notStarted(c, mon), isTrue);
      expect(daysUntilStart(c, mon), 5);
      expect(daysUntilStart(c, DateTime(2026, 3, 20)), 1);
      expect(notStarted(c, DateTime(2026, 3, 21)), isFalse);
      expect(daysUntilStart(c, DateTime(2026, 3, 21)), isNull);
    });

    test('a personal-start campaign is never waiting to start', () {
      expect(notStarted(dated(startMode: 'join'), mon), isFalse);
    });

    test('once ended, its last prayer is on its end date', () {
      final c = dated(start: DateTime(2026, 3, 1), end: DateTime(2026, 3, 10));
      expect(hasEnded(c, mon), isTrue);
      expect(lastPrayerDate(c, mon), DateTime(2026, 3, 10));
      final running = dated(
        start: DateTime(2026, 3, 1),
        end: DateTime(2026, 3, 30),
      );
      expect(hasEnded(running, mon), isFalse);
      expect(lastPrayerDate(running, mon), mon);
    });
  });
}
