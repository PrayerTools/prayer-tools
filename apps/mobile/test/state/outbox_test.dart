import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/state/identity.dart';
import 'package:mobile_prayer_tools/state/outbox.dart';

import 'harness.dart';

PrayerTime _time(String id, {String key = 'pray-paris~2027'}) => PrayerTime(
  id: id,
  campaignKey: key,
  time: '08:00',
  timezone: 'Europe/Paris',
);

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());
  tearDown(() => h.close());

  group('what a server answer means', () {
    test('network failures, 5xx, 408 and 429 retry', () {
      for (final status in [null, 500, 503, 408, 429]) {
        expect(
          outcomeOf(ApiException(status, 'x'), OutboxKind.amen),
          isA<RetryLater>(),
          reason: '$status',
        );
      }
    });

    test('401 means the credential is gone', () {
      expect(
        outcomeOf(
          const ApiException(401, 'Unknown credential'),
          OutboxKind.amen,
        ),
        isA<CredentialRejected>(),
      );
    });

    test('401 "Account deleted" means the person deleted their account', () {
      expect(
        outcomeOf(
          const ApiException(401, accountDeletedMessage),
          OutboxKind.amen,
        ),
        isA<AccountDeleted>(),
      );
    });

    test('"Site not found" means the site is gone', () {
      expect(
        outcomeOf(const ApiException(404, 'Site not found'), OutboxKind.amen),
        isA<SiteGone>(),
      );
    });

    test('removing what the server no longer has is done', () {
      for (final kind in [
        OutboxKind.deleteCommitment,
        OutboxKind.deleteSubscription,
      ]) {
        expect(
          outcomeOf(const ApiException(404, 'Not found'), kind),
          isA<Delivered>(),
        );
      }
    });

    test('other 4xx are refused for good', () {
      expect(
        outcomeOf(
          const ApiException(400, 'commitment'),
          OutboxKind.postCommitment,
        ),
        isA<Rejected>(),
      );
      expect(
        outcomeOf(
          const ApiException(409, 'Campaign is not open'),
          OutboxKind.postCommitment,
        ),
        isA<Rejected>(),
      );
    });
  });

  test(
    'nothing is sent, and no account made, before onboarding ends',
    () async {
      h.onboarded = false;
      await h.campaigns.follow(campaign());
      await h.send();
      expect(h.account.calls, isEmpty);
      expect(h.identity.state.value, isA<Unregistered>());

      h.onboarded = true;
      await h.send();
      expect(h.account.registrations, 1);
      expect(h.account.callsOf('putSubscription'), hasLength(1));
      expect(await h.pending(), 0);
    },
  );

  test(
    'following joins the site, with the campaign language and time zone',
    () async {
      await h.campaigns.follow(campaign());
      await h.send();
      final put = h.account.callsOf('putSubscription').single;
      expect(put.site, 'pray-paris');
      expect(put.body, {
        'language': 'en',
        'timezone': 'Europe/Paris',
        'resubscribe': true,
      });
    },
  );

  test(
    'entries for one site go in order: subscription before prayer time',
    () async {
      h.onboarded = false;
      await h.campaigns.follow(campaign());
      await h.prayerTimes.add(_time('t1'));
      h.onboarded = true;
      await h.send();
      expect(
        [for (final c in h.account.calls) c.method],
        ['registerDevice', 'putSubscription', 'postCommitment'],
      );
      expect(h.prayerTimes.value.single.serverId, 'server-0');
    },
  );

  test('a network failure keeps the entry and stops only that site', () async {
    await h.campaigns.follow(campaign());
    await h.campaigns.follow(campaign(site: 'pray-lyon', id: 'c-2'));
    await h.send();
    h.account.calls.clear();
    h.account.fail('postCommitment', null, 'offline');
    await h.prayerTimes.add(_time('t1'));
    await h.prayerTimes.add(_time('t2', key: 'pray-lyon~2027'));
    await h.send();
    expect(
      h.prayerTimes.value.firstWhere((t) => t.id == 't2').serverId,
      isNotNull,
      reason: 'Lyon is sent even though Paris failed',
    );
    expect(await h.outbox.hasPending('t1'), isTrue);
    await h.send();
    expect(await h.outbox.hasPending('t1'), isFalse);
  });

  test('a refused prayer time is undone, with a notice', () async {
    await h.campaigns.follow(campaign());
    h.account.fail('postCommitment', 400, 'commitment');
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    expect(h.prayerTimes.value, isEmpty);
    expect(h.outbox.notice.value?.kind, OutboxKind.postCommitment);
    expect(h.outbox.notice.value?.statusCode, 400);
  });

  test(
    'a prayer time on a campaign that ended marks the campaign ended',
    () async {
      await h.campaigns.follow(campaign());
      h.account.fail('postCommitment', 409, 'Campaign is not open');
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      expect(h.prayerTimes.value, isEmpty);
      expect(
        h.campaigns.value.bySlug('pray-paris~2027')!.serverState,
        CampaignServerState.ended,
      );
    },
  );

  test('a refused edit puts the old prayer time back', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    h.account.fail('patchCommitment', 400, 'commitment');
    await h.prayerTimes.update(
      h.prayerTimes.value.single.copyWith(time: '21:30'),
    );
    expect(h.prayerTimes.value.single.time, '21:30');
    await h.send();
    expect(h.prayerTimes.value.single.time, '08:00');
  });

  test('a refused removal brings the prayer time back', () async {
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    h.account.fail('deleteCommitment', 400);
    await h.prayerTimes.remove('t1');
    expect(h.prayerTimes.value, isEmpty);
    await h.send();
    expect(h.prayerTimes.value.single.id, 't1');
  });

  test('a site that is gone is marked, and its queue emptied', () async {
    await h.campaigns.follow(campaign());
    h.account.fail('putSubscription', 404, 'Site not found');
    await h.prayerTimes.add(_time('t1'));
    await h.send();
    expect(
      h.campaigns.value.bySlug('pray-paris~2027')!.serverState,
      CampaignServerState.unavailable,
    );
    expect(await h.pending(), 0);
    expect(h.account.callsOf('postCommitment'), isEmpty);
  });

  test(
    'a 401 registers again and sends everything to the new account',
    () async {
      await h.campaigns.follow(campaign());
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      expect(h.account.registrations, 1);
      h.account.calls.clear();

      h.account.fail('amen', 401, 'Unknown credential');
      await h.outbox.add('pray-paris', OutboxKind.amen, {
        'body': {'id': 's1'},
      });
      await h.send();

      expect(h.account.registrations, 2);
      expect((h.identity.state.value as Registered).credential, 'credential-2');
      expect(h.account.callsOf('putSubscription'), hasLength(1));
      expect(h.account.callsOf('postCommitment'), hasLength(1));
      expect(
        h.account.callsOf('amen'),
        hasLength(2),
        reason: 'kept and resent',
      );
      expect(await h.pending(), 0);
    },
  );

  test(
    'removing a prayer time the server never heard of sends nothing',
    () async {
      h.onboarded = false;
      await h.campaigns.follow(campaign());
      await h.prayerTimes.add(_time('t1'));
      await h.prayerTimes.remove('t1');
      h.onboarded = true;
      await h.send();
      expect(h.account.callsOf('postCommitment'), isEmpty);
      expect(h.account.callsOf('deleteCommitment'), isEmpty);
    },
  );

  test(
    'a retried POST whose answer was lost creates a duplicate (D22)',
    () async {
      await h.campaigns.follow(campaign());
      await h.send();
      // The server saves it, but the answer never arrives.
      h.account.answer('postCommitment', (call) {
        throw const ApiException(null, 'connection reset');
      });
      await h.prayerTimes.add(_time('t1'));
      await h.send();
      await h.send();
      expect(h.account.callsOf('postCommitment'), hasLength(2));
    },
  );
}
