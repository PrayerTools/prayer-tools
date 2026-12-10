import 'package:intl/intl.dart' as intl;

import '../models/campaign.dart';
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
