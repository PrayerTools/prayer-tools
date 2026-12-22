import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/entry_progress.dart';
import 'package:mobile_prayer_tools/state/sync.dart';

import 'harness.dart';

Map<String, dynamic> _site({
  String slug = 'pray-paris',
  String status = 'published',
  String subscription = 'active',
  List<Map<String, dynamic>> campaigns = const [],
}) => {
  'site': {'slug': slug, 'name': 'Pray for Paris', 'status': status},
  'subscription': {'id': 'sub-7', 'status': subscription},
  'reminders': true,
  'campaigns': campaigns,
};

Map<String, dynamic> _campaign({
  String status = 'active',
  List<Map<String, dynamic>> commitments = const [],
}) => {
  'id': 'c-1',
  'slug': '2027',
  'status': status,
  'commitments': commitments,
};

Map<String, dynamic> _commitment(String id, {String time = '08:00'}) => {
  'id': id,
  'campaign_id': 'c-1',
  'kind': 'recurring',
  'frequency': 'daily',
  'days_of_week': <int>[],
  'day_of_month': null,
  'time': time,
  'timezone': 'Europe/Paris',
  'duration_min': null,
  'dates': <String>[],
  'starts_on': '2026-12-07',
  'ends_on': null,
  'paused': false,
  'current_entry': 1,
};

void main() {
  late Harness h;

  setUp(() async {
    h = await Harness.create();
    await h.campaigns.follow(campaign());
    await h.prayerTimes.add(
      const PrayerTime(
        id: 't1',
        campaignKey: 'pray-paris~2027',
        time: '08:00',
        timezone: 'Europe/Paris',
      ),
    );
    await h.send();
  });
  tearDown(() => h.close());

  String serverId() => h.prayerTimes.value.single.serverId!;

  test('a pull says whether it reached the server', () async {
    expect(await h.sync.pull(), PullOutcome.done);
    h.account.fail('mySubscriptions', null, 'No connection');
    expect(await h.sync.pull(), PullOutcome.offline);
    expect(h.prayerTimes.value, hasLength(1));
  });

  test('an edit made on the server wins (A2)', () async {
    h.account.me = {
      'subscriptions': [
        _site(
          campaigns: [
            _campaign(commitments: [_commitment(serverId(), time: '19:00')]),
          ],
        ),
      ],
    };
    await h.sync.pull();
    expect(h.prayerTimes.value.single.time, '19:00');
  });

  test('a prayer time removed on the server goes (A2)', () async {
    h.account.me = {
      'subscriptions': [_site(campaigns: const [])],
    };
    await h.sync.pull();
    expect(h.prayerTimes.value, isEmpty);
  });

  test('a change still on its way is not overwritten by the pull', () async {
    h.onboarded = false;
    await h.prayerTimes.update(
      h.prayerTimes.value.single.copyWith(time: '06:00'),
    );
    h.account.me = {
      'subscriptions': [
        _site(
          campaigns: [
            _campaign(commitments: [_commitment(serverId())]),
          ],
        ),
      ],
    };
    await h.sync.pull();
    expect(h.prayerTimes.value.single.time, '06:00');
  });

  test('an ended campaign and a completed subscription show on the campaign '
      '(D19)', () async {
    h.account.me = {
      'subscriptions': [
        _site(
          campaigns: [
            _campaign(status: 'ended', commitments: [_commitment(serverId())]),
          ],
        ),
      ],
    };
    await h.sync.pull();
    expect(
      h.campaigns.value.list.single.serverState,
      CampaignServerState.ended,
    );

    h.account.me = {
      'subscriptions': [_site(subscription: 'completed')],
    };
    await h.sync.pull();
    expect(
      h.campaigns.value.list.single.serverState,
      CampaignServerState.finished,
    );
  });

  test('an unpublished site shows as unavailable', () async {
    h.account.me = {
      'subscriptions': [_site(status: 'archived')],
    };
    await h.sync.pull();
    expect(
      h.campaigns.value.list.single.serverState,
      CampaignServerState.unavailable,
    );
  });

  test('a site the server let go of is joined again and its prayer times '
      'sent again (A6)', () async {
    h.account.calls.clear();
    h.account.me = {'subscriptions': <dynamic>[]};
    await h.sync.pull();
    await h.send();
    expect(h.account.callsOf('putSubscription'), hasLength(1));
    expect(h.account.callsOf('postCommitment'), hasLength(1));
    expect(h.prayerTimes.value.single.serverId, isNotNull);
  });

  test('a site where the person deleted their data is forgotten, not sent '
      'again', () async {
    h.account.calls.clear();
    h.account.me = {
      'subscriptions': <dynamic>[],
      'deleted_sites': ['pray-paris'],
    };
    await h.sync.pull();
    expect(h.account.callsOf('mySubscriptions').single.body, {
      'pray-paris': 'sub-7',
    });
    await h.send();
    expect(h.account.callsOf('putSubscription'), isEmpty);
    expect(h.account.callsOf('postCommitment'), isEmpty);
    expect(h.campaigns.value.list, isEmpty);
    expect(h.prayerTimes.value, isEmpty);
  });

  test(
    '"Account deleted" clears the phone instead of registering again',
    () async {
      var cleared = 0;
      h.sync.onAccountDeleted = () async => cleared++;
      h.account.fail('mySubscriptions', 401, 'Account deleted');
      expect(await h.sync.pull(), PullOutcome.accountDeleted);
      expect(cleared, 1);
      expect(h.account.registrations, 1);
    },
  );

  test('nothing is pulled before the device is registered', () async {
    final fresh = await Harness.create();
    await fresh.sync.pull();
    expect(fresh.account.callsOf('mySubscriptions'), isEmpty);
    await fresh.close();
  });

  test('a personal-start campaign takes the further of the device\'s day '
      'and the server\'s', () async {
    await h.campaigns.follow(
      campaign(slug: 'walk', id: 'c-2', startMode: 'join'),
    );
    await h.campaigns.recordPrayed(
      'pray-paris~walk',
      1,
      cadence: 'daily',
      entries: 40,
    );
    Map<String, dynamic> server(int currentEntry) => {
      'subscriptions': [
        _site(
          campaigns: [
            {
              'id': 'c-2',
              'slug': 'walk',
              'status': 'active',
              'commitments': [
                {
                  ..._commitment('server-walk'),
                  'campaign_id': 'c-2',
                  'current_entry': currentEntry,
                  'advanced_on': '2026-12-05',
                },
              ],
            },
          ],
        ),
      ],
    };
    EntryProgress progress() =>
        h.campaigns.value.bySlug('pray-paris~walk')!.progress;
    expect(progress().done, 1);

    // Prayed further on the web: the server's day wins.
    h.account.me = server(4);
    await h.sync.pull();
    expect(progress(), const EntryProgress(done: 3, advancedOn: '2026-12-05'));

    // Behind the device: the device's day stays.
    h.account.me = server(2);
    await h.sync.pull();
    expect(progress().done, 3);
  });

  test(
    'the past campaigns are the ones the pull lists, kept on the phone',
    () async {
      h.account.me = {
        'subscriptions': [
          {
            ..._site(),
            'past': [
              {
                'id': 'c-0',
                'slug': '2026',
                'name': 'Ramadan 2026',
                'status': 'ended',
                'prayers': 12,
                'minutes': 200,
              },
            ],
          },
        ],
      };
      await h.sync.pull();
      final past = h.past.byKey('pray-paris~2026')!;
      expect(past.name, 'Ramadan 2026');
      expect(past.siteName, 'Pray for Paris');
      expect(past.ended, isTrue);
      expect((past.prayers, past.minutes), (12, 200));

      // Read back from the phone, as at the next launch.
      await h.past.load();
      expect(h.past.value.single.key, 'pray-paris~2026');

      // A pull that lists none clears them.
      h.account.me = {
        'subscriptions': [_site()],
      };
      await h.sync.pull();
      expect(h.past.value, isEmpty);
    },
  );

  test(
    'clearing an ended campaign leaves it rather than deleting its times',
    () async {
      await h.campaigns.setServerState(
        'pray-paris~2027',
        CampaignServerState.ended,
      );
      await h.prayerTimes.forgetForCampaign('pray-paris~2027');
      expect(
        await h.campaigns.unfollow('pray-paris~2027', keepHistory: true),
        isTrue,
      );
      await h.send();

      expect(h.prayerTimes.value, isEmpty);
      expect(h.campaigns.value.isEmpty, isTrue);
      expect(h.account.callsOf('deleteCommitment'), isEmpty);
      expect(h.account.callsOf('leaveCampaign').single.body, {
        'campaign': 'c-1',
      });
      // The site's last campaign: the site is left too, after the campaign.
      final methods = [for (final c in h.account.calls) c.method];
      expect(
        methods.indexOf('leaveCampaign'),
        lessThan(methods.indexOf('deleteSubscription')),
      );
    },
  );

  test(
    'a campaign followed on another phone of the account comes onto this one',
    () async {
      h.account.me = {
        'subscriptions': [
          _site(
            campaigns: [
              _campaign(commitments: [_commitment(serverId())]),
              {
                'id': 'c-2',
                'slug': 'lent',
                'name': 'Lent 2027',
                'status': 'active',
                'start_mode': 'date',
                'commitments': [
                  {
                    ..._commitment('server-lent', time: '06:30'),
                    'campaign_id': 'c-2',
                  },
                ],
              },
              {
                'id': 'c-3',
                'slug': 'advent',
                'name': 'Advent 2026',
                'status': 'ended',
                'commitments': [
                  {..._commitment('server-advent'), 'campaign_id': 'c-3'},
                ],
              },
            ],
          ),
        ],
      };
      await h.sync.pull();
      final lent = h.campaigns.value.bySlug('pray-paris~lent')!;
      expect((lent.name, lent.campaignId), ('Lent 2027', 'c-2'));
      expect(h.prayerTimes.forCampaign('pray-paris~lent').single.time, '06:30');
      // Ended: nothing left to pray in.
      expect(h.campaigns.value.contains('pray-paris~advent'), isFalse);
      // Already on the server: nothing is sent for it.
      expect(await h.pending(), 0);
    },
  );
}
