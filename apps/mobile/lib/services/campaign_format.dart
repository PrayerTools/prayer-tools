import 'package:intl/intl.dart' as intl;

import '../models/campaign.dart';
import '../strings/app_strings.dart';

/// When [c] runs, in a few words: "Starts 6 Dec", "Live now · until 28 Dec",
/// "Start any day", "Ended 12 Dec".
String campaignWhenLabel(Campaign c, AppStrings l) {
  String day(DateTime d) => intl.DateFormat.MMMd(l.localeName).format(d);
  return switch (c.state) {
    CampaignState.upcoming when c.startDate != null => l.startsOn(
      day(c.startDate!),
    ),
    CampaignState.upcoming => l.stateUpcoming,
    CampaignState.active when c.startMode == 'join' => l.startAnyDay,
    CampaignState.active when c.endDate != null => l.liveUntil(day(c.endDate!)),
    CampaignState.active => l.liveNow,
    CampaignState.ended when c.endDate != null => l.endedOn(day(c.endDate!)),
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
