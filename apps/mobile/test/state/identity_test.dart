import 'package:flutter_test/flutter_test.dart';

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

  test('a credential the server no longer knows signs the phone out', () async {
    await h.identity.signIn('google', 'token');
    await h.identity.forget();
    expect(h.identity.account.value, isNull);
    await h.identity.load();
    expect(h.identity.account.value, isNull);
  });
}
