import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart' show OutboxKind;

import 'harness.dart';

void main() {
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
