import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';
import 'package:mobile_prayer_tools/services/campaign_renewal.dart';
import 'package:mobile_prayer_tools/state/subscribed_campaigns.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;

SubscribedCampaign _group(String slug, {bool personalStart = false}) =>
    SubscribedCampaign(
      slug: slug,
      siteSlug: slug.split('~').first,
      campaignSlug: slug.split('~').last,
      name: slug,
      followedAt: DateTime.utc(2026, 1, 1),
      personalStart: personalStart,
    );

Campaign _campaign({DateTime? endDate}) => Campaign(
  siteSlug: 's',
  campaignSlug: 'c',
  name: 'c',
  siteName: 's',
  state: CampaignState.active,
  template: CampaignTemplate.ongoing,
  side: false,
  startMode: 'shared',
  cadence: 'daily',
  endDate: endDate,
);

PrayerTime _time(String slug, {String? endsOn, String id = 't'}) => PrayerTime(
  id: id,
  campaignKey: slug,
  time: '08:00',
  timezone: 'UTC',
  frequency: 'daily',
  endsOn: endsOn,
);

void main() {
  setUpAll(tz_data.initializeTimeZones);
  final now = DateTime.utc(2027, 1, 10, 12);

  List<RanOutCampaign> renew(
    List<SubscribedCampaign> groups,
    List<PrayerTime> times, {
    Campaign? campaign,
  }) => campaignsToRenew(
    SubscribedCampaigns(list: groups),
    times,
    campaignOf: (_) => campaign ?? _campaign(),
    now: now,
  );

  test('an ongoing campaign whose prayer times have all passed asks', () {
    final r = renew([_group('a~1')], [_time('a~1', endsOn: '2027-01-05')]);
    expect(r.single.at, DateTime.utc(2027, 1, 5, 8));
  });

  test('nothing to ask while any prayer time is still to come', () {
    expect(
      renew(
        [_group('a~1')],
        [
          _time('a~1', endsOn: '2027-01-05'),
          _time('a~1', id: 'u', endsOn: '2027-02-01'),
        ],
      ),
      isEmpty,
    );
    expect(renew([_group('a~1')], [_time('a~1')]), isEmpty);
    expect(renew([_group('a~1')], const []), isEmpty);
  });

  test('a campaign with an end date, or personal-start, never asks', () {
    final past = [_time('a~1', endsOn: '2027-01-05')];
    expect(
      renew(
        [_group('a~1')],
        past,
        campaign: _campaign(endDate: DateTime.utc(2027, 3, 1)),
      ),
      isEmpty,
    );
    expect(renew([_group('a~1', personalStart: true)], past), isEmpty);
  });

  test('the one that ran out longest ago comes first on Home', () {
    final groups = [_group('a~1'), _group('b~1'), _group('c~1')];
    final r = renew(groups, [
      _time('b~1', endsOn: '2027-01-08'),
      _time('c~1', id: 'c', endsOn: '2027-01-02'),
    ]);
    expect(r.map((x) => x.group.slug), ['c~1', 'b~1']);
    expect(renewalsFirst(groups, r).map((g) => g.slug), ['c~1', 'b~1', 'a~1']);
  });
}
