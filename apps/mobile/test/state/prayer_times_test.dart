import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';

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

  test('pausing sends a PATCH with the pause', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    await h.prayerTimes.setPaused('t1', true);
    await h.send();
    final patch = h.account.callsOf('patchCommitment').single;
    expect((patch.body as Map)['paused'], true);
    expect((patch.body as Map)['id'], 'server-0');
  });

  test(
    'moving a prayer time to another campaign removes it and adds a new one',
    () async {
      await h.campaigns.follow(campaign());
      await h.campaigns.follow(campaign(site: 'pray-lyon', id: 'c-2'));
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      await h.prayerTimes.update(
        h.prayerTimes.value.single.copyWith(campaignKey: 'pray-lyon~2027'),
      );
      await h.send();
      expect(h.account.callsOf('deleteCommitment').single.site, 'pray-paris');
      expect(h.account.callsOf('postCommitment').last.site, 'pray-lyon');
      expect(h.prayerTimes.value.single.campaignKey, 'pray-lyon~2027');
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
