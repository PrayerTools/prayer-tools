import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/models/campaign_detail.dart';
import 'package:mobile_prayer_tools/services/campaign_format.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';

Campaign _campaign({
  String state = 'active',
  String cadence = 'daily',
  bool showPeopleCount = true,
  int people = 37,
}) => Campaign.fromView({
  'site': {
    'slug': 'site',
    'name': 'Site',
    'settings': {'showPeopleCount': showPeopleCount},
    'campaign': {'slug': 'c', 'state': state, 'cadence': cadence},
  },
  'page': {
    'kind': 'landing',
    'progress': {'goal': 'people', 'people': people, 'value': people},
  },
});

CampaignRun _run({int entry = 10, int? length = 12, String? end}) =>
    CampaignRun.fromJson(
      {'start': '2026-12-07', 'end': end, 'today': '2026-12-16'},
      {'todayEntry': entry, 'length': length},
    )!;

GoalProgress _progress(String goal, {num value = 37, num? target}) =>
    GoalProgress(goal: goal, people: 37, value: value, target: target);

void main() {
  final l = lookupAppStrings(const Locale('en'));
  setUpAll(initializeDateFormatting);

  group('where a campaign stands', () {
    test('a running one: its day, the days left and its dates', () {
      final s = campaignStanding(_campaign(), _run(end: '2026-12-18'), l);
      expect(s.headline, 'Day 10 of 12');
      expect(s.detail, '3 days left');
      expect(s.dates, 'December 7 – December 18, 2026');
    });

    test('the last day says so', () {
      final run = _run(entry: 12, end: '2026-12-18');
      expect(campaignStanding(_campaign(), run, l).detail, 'Final day');
    });

    test('a weekly one counts weeks', () {
      final run = _run(entry: 2, length: 8, end: '2027-01-31');
      final s = campaignStanding(_campaign(cadence: 'weekly'), run, l);
      expect(s.headline, 'Week 2 of 8');
      expect(s.detail, '7 weeks left');
      expect(s.dates, 'December 7, 2026 – January 31, 2027');
    });

    test('one with no end says since when', () {
      final s = campaignStanding(_campaign(), _run(length: null), l);
      expect(s.headline, 'Day 10');
      expect(s.detail, isNull);
      expect(s.dates, 'Since December 7, 2026');
    });

    test('one that has not started counts down', () {
      final run = CampaignRun(
        start: DateTime(2026, 12, 20),
        today: DateTime(2026, 12, 16),
        entry: 1,
      );
      final s = campaignStanding(_campaign(state: 'upcoming'), run, l);
      expect(s.headline, 'Starts in 4 days');
      expect(s.detail, isNull);
      expect(s.dates, 'December 20, 2026');
    });
  });

  test('progress is worded as on the website', () {
    String label(GoalProgress p, [CampaignState s = CampaignState.active]) =>
        goalProgressLabel(p, s, l);
    final people = _progress('people', target: 1500);
    expect(label(people), '37 of 1,500 people committed to pray');
    expect(
      label(people, CampaignState.upcoming),
      '37 of 1,500 people signed up',
    );
    expect(label(people, CampaignState.ended), '37 of 1,500 people prayed');
    expect(label(_progress('people')), '37 people committed to pray');
    expect(
      label(_progress('coverage', value: 42)),
      '42% of the time covered in prayer',
    );
    expect(
      label(_progress('prayer_time', value: 45, target: 120)),
      '45 min of 2 h of prayer each day',
    );
  });

  test('"signed up since" shows only when it says more than the count', () {
    CampaignDetail detail(int signedUp, {bool show = true}) => CampaignDetail(
      campaign: _campaign(showPeopleCount: show),
      sections: const ['goal'],
      aboutHtml: '',
      togetherHtml: '',
      run: _run(length: null),
      signedUp: signedUp,
    );
    expect(
      signedUpSinceLabel(detail(85), l),
      '85 people have signed up since December 2026',
    );
    expect(signedUpSinceLabel(detail(37), l), isNull);
    expect(signedUpSinceLabel(detail(85, show: false), l), isNull);
  });

  test('every language words the standing and the progress', () {
    for (final locale in AppStrings.supportedLocales) {
      final l = lookupAppStrings(locale);
      for (final cadence in ['daily', 'weekly', 'monthly']) {
        for (final entry in [1, 11, 12]) {
          final s = campaignStanding(
            _campaign(cadence: cadence),
            _run(entry: entry, end: '2026-12-18'),
            l,
          );
          for (final text in [s.headline, s.detail!, s.dates]) {
            expect(text, isNotEmpty, reason: '$locale');
            expect(text, isNot(contains('{')), reason: '$locale: $text');
          }
        }
      }
      for (final state in CampaignState.values) {
        for (final n in [0, 1, 2, 21]) {
          expect(peopleProgressLabel(n, state, l), isNot(contains('{')));
        }
        final text = goalProgressLabel(
          _progress('people', target: 100),
          state,
          l,
        );
        expect(text, allOf(contains('37'), contains('100')), reason: '$locale');
      }
    }
  });
}
