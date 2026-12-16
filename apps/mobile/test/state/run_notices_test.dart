import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/services/push_registration.dart';

import 'harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());
  tearDown(() => h.close());

  test('asking registers the phone and is kept for the next launch', () async {
    await h.runNotices.ask(campaign(), language: 'fr', email: false);
    expect(h.account.registrations, 1);
    final call = h.account.callsOf('notify').single;
    expect(call.site, 'pray-paris');
    expect(call.body, {'campaign': '2027', 'language': 'fr', 'email': false});
    await h.runNotices.load();
    expect(h.runNotices.state.value, {'pray-paris~2027': false});
    await h.runNotices.ask(campaign(), language: 'fr', email: true);
    expect(h.runNotices.state.value, {'pray-paris~2027': true});
  });

  test('a request that fails leaves the page asking', () async {
    h.account.fail('notify', null, 'offline');
    await expectLater(
      h.runNotices.ask(campaign(), language: 'en', email: false),
      throwsA(isA<ApiException>()),
    );
    expect(h.runNotices.state.value, isEmpty);
  });

  test('the pull brings the server\'s list', () async {
    await h.runNotices.ask(campaign(), language: 'en', email: false);
    // An older server says nothing about it.
    await h.sync.pull();
    expect(h.runNotices.state.value, {'pray-paris~2027': false});
    h.account.me = {
      'subscriptions': <dynamic>[],
      'waiting_to_hear': [
        {'site': 'pray-lyon', 'campaign': 'advent', 'email': true},
      ],
    };
    await h.sync.pull();
    expect(h.runNotices.state.value, {'pray-lyon~advent': true});
  });

  test('the push that says it runs again opens the new run', () {
    expect(
      pushTapPayload({
        'kind': 'runs_again',
        'site_slug': 'pray-paris',
        'campaign_slug': '2028',
      }),
      'campaign:pray-paris~2028',
    );
    expect(pushTapPayload({'kind': 'thank_you'}), 'home');
    expect(pushTapPayload(null), 'home');
  });
}
