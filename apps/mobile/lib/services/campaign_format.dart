import 'package:intl/intl.dart' as intl;

import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../state/subscribed_campaigns.dart';
import '../strings/app_strings.dart';
import '../strings/composed_strings.dart';
import 'campaign_days.dart';
import 'campaign_names.dart';
import 'locale_controller.dart';

/// When [c] runs, in a few words: "Starts 6 Dec", "Live now · until 28 Dec",
/// "Start any day", "Ended 12 Dec".
String campaignWhenLabel(Campaign c, AppStrings l) => campaignRunLabel(
  c.state,
  c.startDate,
  c.endDate,
  l,
  startMode: c.startMode,
);

/// [campaignWhenLabel] from the fields alone, for campaigns known only by
/// state and dates, such as a landing page's side campaigns.
String campaignRunLabel(
  CampaignState state,
  DateTime? startDate,
  DateTime? endDate,
  AppStrings l, {
  String? startMode,
}) {
  String day(DateTime d) =>
      intl.DateFormat.MMMd(dateLocaleOf(l.localeName)).format(d);
  return switch (state) {
    CampaignState.upcoming when startDate != null => l.startsOn(day(startDate)),
    CampaignState.upcoming => l.stateUpcoming,
    CampaignState.active when startMode == 'join' => l.startAnyDay,
    CampaignState.active when endDate != null => l.liveUntil(day(endDate)),
    CampaignState.active => l.liveNow,
    CampaignState.ended when endDate != null => l.endedOn(day(endDate)),
    CampaignState.ended => l.stateEnded,
  };
}

String campaignTemplateLabel(CampaignTemplate t, AppStrings l) => switch (t) {
  CampaignTemplate.ramadan => l.templateRamadan,
  CampaignTemplate.crisis => l.templateCrisis,
  CampaignTemplate.ongoing => l.templateOngoing,
  CampaignTemplate.other => l.templateOther,
};

String campaignStateLabel(CampaignState s, AppStrings l) => switch (s) {
  CampaignState.upcoming => l.stateUpcoming,
  CampaignState.active => l.stateActive,
  CampaignState.ended => l.stateEnded,
};

/// Why a followed campaign no longer runs for this person, or null while it
/// does (decision D19).
String? campaignClosedLabel(AppStrings l, CampaignServerState state) =>
    switch (state) {
      CampaignServerState.open => null,
      CampaignServerState.ended => l.stateEnded,
      CampaignServerState.finished => l.campaignFinished,
      CampaignServerState.unavailable => l.campaignUnavailable,
      CampaignServerState.unsubscribed => l.campaignUnsubscribed,
    };

/// "Starts in 5 days" for a campaign that hasn't started on [now], or null
/// once it has (or while it isn't known).
String? campaignStartsLabel(AppStrings l, Campaign? c, DateTime now) {
  if (c == null || !notStarted(c, now)) return null;
  final days = daysUntilStart(c, now);
  return days == null ? l.stateUpcoming : l.startsIn(days);
}

/// What a followed campaign's card or tile says in place of Pray: why it no
/// longer runs for this person, or when it starts. Both null while it can be
/// prayed.
({String? closed, String? starts}) followedCampaignLabels(
  AppStrings l,
  SubscribedCampaign group,
  DateTime now,
) => (
  closed: campaignClosedLabel(l, group.serverState),
  starts: campaignStartsLabel(l, knownCampaign(group.slug), now),
);

/// [n] with the app language's digit grouping ("1,500"). Always in the
/// digits the app's other numbers use: Nepali's own would sit beside "Day 10".
String countLabel(num n, AppStrings l) {
  final name = l.localeName;
  final own = intl.NumberFormat.localeExists(name)
      ? intl.NumberFormat.decimalPattern(name)
      : null;
  return own != null && own.symbols.ZERO_DIGIT == '0'
      ? own.format(n)
      : intl.NumberFormat.decimalPattern('en').format(n);
}

/// How many people pray, in the website's words: signed up before the
/// campaign starts, committed while it runs, prayed once it has ended.
String peopleProgressLabel(int people, CampaignState state, AppStrings l) {
  final n = countLabel(people, l);
  return switch (state) {
    CampaignState.upcoming => l.progressPeopleUpcoming(people, n),
    CampaignState.active => l.progressPeople(people, n),
    CampaignState.ended => l.progressPeopleEnded(people, n),
  };
}

/// What a campaign has reached of its goal, in the website's words (its
/// `GoalProgress`): "37 of 100 people committed to pray".
String goalProgressLabel(GoalProgress p, CampaignState state, AppStrings l) {
  final target = p.target;
  if (p.goal == 'coverage') return l.progressCoverage(countLabel(p.value, l));
  if (p.goal == 'prayer_time' && target != null) {
    return l.progressPrayerTime(
      l.prayedTime(p.value.round()),
      l.prayedTime(target.round()),
    );
  }
  if (p.goal != 'people' || target == null) {
    return peopleProgressLabel(p.people, state, l);
  }
  final n = countLabel(p.people, l), of = countLabel(target, l);
  return switch (state) {
    CampaignState.upcoming => l.progressPeopleTargetUpcoming(n, of),
    CampaignState.active => l.progressPeopleTarget(n, of),
    CampaignState.ended => l.progressPeopleTargetEnded(n, of),
  };
}

/// Where a campaign with dates stands, as the website's "Our progress" says
/// it: "Day 10 of 12", "3 days left" (today counts as left) and "December 7
/// – December 18, 2026". Before it starts, the headline counts down to it.
({String headline, String? detail, String dates}) campaignStanding(
  Campaign c,
  CampaignRun run,
  AppStrings l,
) {
  final locale = dateLocaleOf(l.localeName);
  String date(DateTime d) => intl.DateFormat.yMMMMd(locale).format(d);
  final upcoming = c.state == CampaignState.upcoming;
  final dates = switch (run.end) {
    // The start drops the year it shares with the end.
    final end? =>
      '${run.start.year == end.year ? intl.DateFormat.MMMMd(locale).format(run.start) : date(run.start)}'
          ' – ${date(end)}',
    null when upcoming => date(run.start),
    null => l.sinceDate(date(run.start)),
  };
  if (upcoming) {
    final days = dateOnly(run.start).difference(dateOnly(run.today)).inDays;
    return (
      headline: days > 0 ? l.startsIn(days) : l.stateUpcoming,
      detail: null,
      dates: dates,
    );
  }
  final n = countLabel(run.entry, l);
  final length = run.length;
  if (length == null) {
    return (
      headline: switch (c.cadence) {
        'weekly' => l.weekNumber(n),
        'monthly' => l.monthNumber(n),
        _ => l.dayNumber(run.entry),
      },
      detail: null,
      dates: dates,
    );
  }
  final total = countLabel(length, l);
  final left = length - run.entry + 1;
  final leftText = countLabel(left, l);
  return (
    headline: switch (c.cadence) {
      'weekly' => l.weekOfTotal(n, total),
      'monthly' => l.monthOfTotal(n, total),
      _ => l.dayOfTotal(run.entry, length),
    },
    detail: switch (c.cadence) {
      'weekly' => left <= 1 ? l.lastWeek : l.weeksLeft(left, leftText),
      'monthly' => left <= 1 ? l.lastMonth : l.monthsLeft(left, leftText),
      _ => left <= 1 ? l.lastDay : l.daysLeft(left, leftText),
    },
    dates: dates,
  );
}

/// "85 people have signed up since February 2026", on an ongoing campaign
/// where that is more than are committed now; null otherwise.
String? signedUpSinceLabel(CampaignDetail d, AppStrings l) {
  final n = d.signedUp, start = d.run?.start;
  if (n == null || start == null || !d.campaign.showPeopleCount) return null;
  if (n <= d.campaign.peopleCommitted) return null;
  return l.signedUpSince(
    n,
    intl.DateFormat.yMMMM(dateLocaleOf(l.localeName)).format(start),
  );
}
