import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/state/prayer_times.dart';

import 'harness.dart';

PrayerTime _time(
  String id, {
  String key = 'pray-paris~2027',
  String at = '08:00',
}) => PrayerTime(id: id, campaignKey: key, time: at, timezone: 'Europe/Paris');

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());
  tearDown(() => h.close());

  test('a date campaign keeps several prayer times', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.add(_time('t2', at: '20:00'));
    expect(h.prayerTimes.forCampaign('pray-paris~2027'), hasLength(2));
  });

  test('a personal-start campaign has one prayer time: a second changes it '
      '(D24)', () async {
    await h.campaigns.follow(campaign(startMode: 'join'));
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.add(_time('t2', at: '20:00'));
    final times = h.prayerTimes.forCampaign('pray-paris~2027');
    expect(times, hasLength(1));
    expect(times.single.id, 't1');
    expect(times.single.time, '20:00');
  });

  test('a change before the first send replaces the queued POST', () async {
    h.onboarded = false;
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.update(
      h.prayerTimes.value.single.copyWith(time: '06:15'),
    );
    h.onboarded = true;
    await h.send();
    final post = h.account.callsOf('postCommitment').single;
    expect((post.body as Map)['time'], '06:15');
    expect(h.account.callsOf('patchCommitment'), isEmpty);
  });

  test('a paused time not sent yet stays paused when it is changed', () async {
    h.onboarded = false;
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.setPaused('t1', true);
    await h.prayerTimes.update(
      h.prayerTimes.value.single.copyWith(time: '06:15'),
    );
    h.onboarded = true;
    await h.send();
    expect(h.account.callsOf('postCommitment'), hasLength(1));
    expect(
      (h.account.callsOf('patchCommitment').single.body as Map)['paused'],
      isTrue,
    );
    expect(h.prayerTimes.value.single.paused, isTrue);
  });

  test('a paused time sent again to a new account stays paused', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    await h.prayerTimes.setPaused('t1', true);
    await h.send();
    h.account.calls.clear();
    await h.prayerTimes.resend();
    await h.send();
    expect(h.account.callsOf('postCommitment'), hasLength(1));
    expect(
      (h.account.callsOf('patchCommitment').single.body as Map)['paused'],
      isTrue,
    );
  });

  test(
    'a prayer time past the limit is dropped, and the campaign stays open',
    () async {
      await h.campaigns.follow(campaign());
      h.account.fail('postCommitment', 409, commitmentLimitMessage);
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      expect(h.prayerTimes.value, isEmpty);
      expect(
        h.campaigns.value.list.single.serverState,
        CampaignServerState.open,
      );
      expect(h.outbox.notice.value?.message, commitmentLimitMessage);
    },
  );

  test('a prayer time for a campaign that ended marks it ended', () async {
    await h.campaigns.follow(campaign());
    h.account.fail('postCommitment', 409, campaignNotOpenMessage);
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    expect(
      h.campaigns.value.list.single.serverState,
      CampaignServerState.ended,
    );
  });

  test('a start-now campaign with its one time takes no new one', () async {
    await h.campaigns.follow(campaign(startMode: 'join'));
    await h.campaigns.follow(campaign(site: 'pray-lyon', id: 'c-2'));
    expect(h.prayerTimes.campaignsTakingNewTimes(), hasLength(2));
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.add(_time('t2', key: 'pray-lyon~2027'));
    expect(
      [for (final g in h.prayerTimes.campaignsTakingNewTimes()) g.slug],
      ['pray-lyon~2027'],
    );
  });

  test('pausing sends the pause, and the time stops reminding', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    await h.prayerTimes.setPaused('t1', true);
    expect(h.prayerTimes.value.single.reminds, isFalse);
    await h.send();
    expect(
      (h.account.callsOf('patchCommitment').single.body as Map)['paused'],
      isTrue,
    );
  });

  test('a change sends the rule and its time zone, never a pause', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    await h.prayerTimes.update(
      h.prayerTimes.value.single.copyWith(
        time: '06:15',
        timezone: 'America/New_York',
      ),
    );
    await h.send();
    final body = h.account.callsOf('patchCommitment').single.body as Map;
    expect(body['time'], '06:15');
    expect(body['timezone'], 'America/New_York');
    expect(body.containsKey('paused'), isFalse);
  });

  test(
    'a time whose reminder was switched off on the phone is paused once',
    () async {
      await h.campaigns.follow(campaign());
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      await (h.db.update(h.db.commitments)..where((c) => c.id.equals('t1')))
          .write(const CommitmentsCompanion(remind: Value(false)));
      await h.prayerTimes.pauseSwitchedOff();
      await h.prayerTimes.pauseSwitchedOff();
      await h.send();
      expect(h.prayerTimes.value.single.paused, isTrue);
      expect(h.account.callsOf('patchCommitment'), hasLength(1));
    },
  );

  test('leaving a campaign removes its prayer times, and leaving the last '
      'campaign of a site leaves the site', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    await h.prayerTimes.removeForCampaign('pray-paris~2027');
    await h.campaigns.unfollow('pray-paris~2027');
    await h.send();
    expect(h.account.callsOf('deleteCommitment'), hasLength(1));
    expect(h.account.callsOf('deleteSubscription').single.site, 'pray-paris');
  });

  test('leaving one of two campaigns on a site keeps the site', () async {
    await h.campaigns.follow(campaign());
    await h.campaigns.follow(campaign(slug: 'lent', id: 'c-3'));
    await h.send();
    await h.campaigns.unfollow('pray-paris~lent');
    await h.send();
    expect(h.account.callsOf('deleteSubscription'), isEmpty);
  });

  test('weekdays convert between the server and Dart', () {
    final weekly = _time('t')
        .copyWith(frequency: 'weekly', daysOfWeek: const [0, 1, 6]);
    expect(weekly.weekdays, [1, 6, 7]);
    expect(_time('t').weekdays, [1, 2, 3, 4, 5, 6, 7]);
    expect(
      _time('t').copyWith(frequency: 'monthly', dayOfMonth: 15).weekdays,
      isNull,
    );
  });
}
