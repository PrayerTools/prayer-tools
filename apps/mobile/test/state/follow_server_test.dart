import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart' show OutboxKind;
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/reminder_schedule.dart';
import 'package:mobile_prayer_tools/state/prayer_times.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

import 'harness.dart';

const _key = 'pray-paris~2027';

Map<String, dynamic> _me(
  String status, {
  bool paused = false,
  bool email = false,
}) => {
  'subscriptions': [
    {
      'site': {'slug': 'pray-paris', 'status': 'published'},
      'subscription': {
        'id': 'sub-7',
        'status': status,
        'email': email,
        'email_confirmed': email,
      },
      'campaigns': [
        {
          'id': 'c-1',
          'slug': '2027',
          'name': 'Pray for Paris',
          'status': 'active',
          'start_mode': 'date',
          'commitments': [
            {
              'id': 'server-0',
              'kind': 'recurring',
              'frequency': 'daily',
              'time': '07:00',
              'timezone': 'Europe/Paris',
              'starts_on': '2026-12-07',
              'paused': paused,
            },
          ],
        },
      ],
    },
  ],
};

/// Following a campaign with one prayer time, all sent.
Future<Harness> _following() async {
  final h = await Harness.create();
  await h.campaigns.follow(campaign());
  await h.prayerTimes.add(
    PrayerTime(
      id: PrayerTimesArea.newId(),
      campaignKey: _key,
      time: '07:00',
      timezone: 'Europe/Paris',
    ),
  );
  await h.send();
  return h;
}

List<Object?> _puts(Harness h) => [
  for (final c in h.account.callsOf('putSubscription')) c.body,
];

int _reminders(Harness h) => upcomingReminders(
  h.prayerTimes.value,
  isOpen: (k) => h.campaigns.value.bySlug(k)?.isOpen ?? false,
  now: DateTime.utc(2026, 12, 17),
).length;

void main() {
  setUpAll(tz_data.initializeTimeZones);

  test('an unsubscribe on the web stops the reminders and stays', () async {
    final h = await _following();
    addTearDown(h.close);
    expect(_reminders(h), greaterThan(0));
    h.account.me = _me('unsubscribed');
    await h.sync.pull();
    expect(h.campaigns.value.bySlug(_key)!.isUnsubscribed, isTrue);
    expect(_reminders(h), 0);

    // A change of language is not a wish to start again.
    h.account.calls.clear();
    await h.language.set('fr');
    await h.send();
    expect(_puts(h), isNotEmpty);
    expect(_puts(h).toString(), isNot(contains('resubscribe')));
  });

  test('only the person\'s own tap starts it again', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.me = _me('unsubscribed');
    await h.sync.pull();
    h.account.calls.clear();
    await h.campaigns.rejoin('pray-paris');
    expect(h.campaigns.value.bySlug(_key)!.isOpen, isTrue);
    // A pull that answers before the server has heard changes nothing.
    await h.sync.pull();
    expect(h.campaigns.value.bySlug(_key)!.isOpen, isTrue);
    await h.send();
    expect(_puts(h).last, containsPair('resubscribe', true));
  });

  test('starting again on the web opens it here too', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.me = _me('unsubscribed');
    await h.sync.pull();
    h.account.me = _me('active');
    await h.sync.pull();
    expect(h.campaigns.value.bySlug(_key)!.isOpen, isTrue);
  });

  test('a prayer time refused because they unsubscribed says so', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.fail('postCommitment', 409, 'Unsubscribed');
    await h.prayerTimes.add(
      PrayerTime(
        id: PrayerTimesArea.newId(),
        campaignKey: _key,
        time: '09:00',
        timezone: 'Europe/Paris',
      ),
    );
    await h.send();
    expect(h.campaigns.value.bySlug(_key)!.isUnsubscribed, isTrue);
  });

  test('a time paused on the web is off until resumed here', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.me = _me('active', paused: true);
    await h.sync.pull();
    final t = h.prayerTimes.value.single;
    expect((t.paused, t.reminds), (true, false));
    expect(_reminders(h), 0);

    await h.prayerTimes.setPaused(t.id, false);
    expect(h.prayerTimes.value.single.reminds, isTrue);
    await h.send();
    expect(h.account.callsOf('patchCommitment').single.body, {
      'id': 'server-0',
      'paused': false,
    });
  });

  test('a refused resume leaves the time paused, its rule untouched', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.me = _me('active', paused: true);
    await h.sync.pull();
    h.account.fail('patchCommitment', 400);
    await h.prayerTimes.setPaused(h.prayerTimes.value.single.id, false);
    await h.send();
    final t = h.prayerTimes.value.single;
    expect((t.paused, t.frequency, t.time), (true, 'daily', '07:00'));
  });

  test("the site's email setting follows the server", () async {
    final h = await _following();
    addTearDown(h.close);
    expect(h.campaigns.value.emailOn('pray-paris'), isFalse);
    h.account.me = _me('active', email: true);
    await h.sync.pull();
    expect(h.campaigns.value.emailOn('pray-paris'), isTrue);
  });

  test('switching email on sends it, and a refusal switches it back', () async {
    final h = await _following();
    addTearDown(h.close);
    await h.campaigns.setEmail('pray-paris', true);
    expect(h.campaigns.value.emailOn('pray-paris'), isTrue);
    await h.send();
    expect(_puts(h).last, {'email': true});

    await h.campaigns.setEmail('pray-paris', false);
    await h.send();
    h.account.fail('putSubscription', 409, 'no_email');
    await h.campaigns.setEmail('pray-paris', true);
    await h.send();
    expect(h.campaigns.value.emailOn('pray-paris'), isFalse);
  });

  test('all emails skips a site the person stopped', () async {
    final h = await _following();
    addTearDown(h.close);
    h.account.me = _me('unsubscribed');
    await h.sync.pull();
    await h.campaigns.setAllEmails(true);
    await h.send();
    expect(h.campaigns.value.emailOn('pray-paris'), isFalse);
    expect(_puts(h).where((b) => (b as Map).containsKey('email')), isEmpty);
  });

  test('sign-up details go after the sign-up itself', () async {
    final h = await Harness.create();
    addTearDown(h.close);
    await h.campaigns.follow(campaign());
    await h.outbox.add('pray-paris', OutboxKind.signupDetails, {
      'body': {
        'answers': {'church': 'Grace'},
      },
    });
    await h.send();
    final site = [
      for (final c in h.account.calls)
        if (c.site == 'pray-paris') c.method,
    ];
    expect(site, ['putSubscription', 'sendSignupDetails']);
  });
}
