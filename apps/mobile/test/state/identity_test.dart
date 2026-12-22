import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';

import 'harness.dart';

void main() {
  late Harness h;

  setUp(() async => h = await Harness.create());
  tearDown(() => h.close());

  test('signing in registers first, then names the account', () async {
    final account = await h.identity.signIn('apple', 'token', name: 'Ada');
    expect(h.account.registrations, 1);
    expect(h.account.callsOf('signIn').single.body, {
      'provider': 'apple',
      'id_token': 'token',
      'name': 'Ada',
    });
    expect((account.email, account.name), ('ada@example.com', 'Ada'));
    expect(h.identity.account.value?.email, 'ada@example.com');

    // Kept on the phone, as at the next launch.
    await h.identity.load();
    expect(h.identity.account.value?.name, 'Ada');
  });

  test('an emailed code signs in as a provider does', () async {
    await h.identity.requestEmailCode('Ada@example.com', language: 'fr');
    expect(h.account.registrations, 1);
    expect(h.account.callsOf('requestEmailCode').single.body, {
      'email': 'Ada@example.com',
      'language': 'fr',
    });
    h.account.fail('confirmEmailCode', 403, 'code');
    await expectLater(
      h.identity.signInWithEmail('Ada@example.com', '000000'),
      throwsA(isA<ApiException>()),
    );
    expect(h.identity.account.value, isNull);
    await h.identity.signInWithEmail('Ada@example.com', '123456');
    expect(h.identity.account.value?.email, 'ada@example.com');
    expect(h.account.registrations, 1);
  });

  test('a credential the server no longer knows signs the phone out', () async {
    await h.identity.signIn('google', 'token');
    await h.identity.forget();
    expect(h.identity.account.value, isNull);
    await h.identity.load();
    expect(h.identity.account.value, isNull);
  });

  test('says once which prayer times signing in kept', () async {
    h.account.answer(
      'signIn',
      (_) => {
        'intercessor_id': 'account-1',
        'name': 'Ada',
        'email': 'ada@example.com',
        'combined_times': [
          {'site': 'ramadan', 'campaign': 'c2027', 'time': '09:00'},
        ],
      },
    );
    await h.identity.signIn('google', 'token');
    final combined = h.identity.takeCombinedTimes();
    expect(
      [for (final c in combined) (c.campaignKey, c.time)],
      [(campaignKey('ramadan', 'c2027'), '09:00')],
    );
    expect(h.identity.takeCombinedTimes(), isEmpty);

    // A sign-in that kept nothing says nothing.
    await h.identity.signInWithEmail('Ada@example.com', '123456');
    expect(h.identity.takeCombinedTimes(), isEmpty);
  });
}
