import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';

import 'harness.dart';

void main() {
  late Harness h;

  setUp(() async {
    h = await Harness.create();
    await h.campaigns.follow(campaign());
  });
  tearDown(() => h.close());

  CampaignServerState state() => h.campaigns.value.list.single.serverState;

  test('a campaign whose own page says it ended shows as ended', () async {
    await h.campaigns.noteEnded(campaign());
    expect(state(), CampaignServerState.open);
    await h.campaigns.noteEnded(
      campaign(slug: 'another', state: CampaignState.ended),
    );
    expect(state(), CampaignServerState.open);
    await h.campaigns.noteEnded(campaign(state: CampaignState.ended));
    expect(state(), CampaignServerState.ended);
  });

  test('one unsubscribed from stays unsubscribed', () async {
    await h.campaigns.setServerState(
      'pray-paris~2027',
      CampaignServerState.unsubscribed,
    );
    await h.campaigns.noteEnded(campaign(state: CampaignState.ended));
    expect(state(), CampaignServerState.unsubscribed);
  });
}
