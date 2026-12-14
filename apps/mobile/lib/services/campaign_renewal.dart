import '../models/campaign.dart';
import '../models/prayer_time.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';
import 'campaign_names.dart';
import 'reminder_schedule.dart';

/// A followed campaign whose prayer times have all passed, and when the last
/// one was.
typedef RanOutCampaign = ({SubscribedCampaign group, DateTime at});

/// When the person's prayer times in [group] run out: the moment of the
/// last one, or null when there is nothing to ask. Only ongoing campaigns
/// (open, with no end date, not personal-start) ask; a campaign that ends
/// gets its celebration instead, and a personal-start one finishes. Null
/// too while any of its prayer times never ends, or when it has none.
DateTime? campaignRunsOutAt(
  SubscribedCampaign group,
  List<PrayerTime> times, {
  required Campaign? campaign,
}) {
  if (!group.isOpen || group.personalStart) return null;
  if (campaign == null || campaign.endDate != null) return null;
  if (campaign.state == CampaignState.ended) return null;
  DateTime? last;
  var any = false;
  for (final t in times) {
    if (t.campaignKey != group.slug) continue;
    any = true;
    final end = lastOccurrence(t);
    if (end == null) return null;
    if (last == null || end.isAfter(last)) last = end;
  }
  return any ? last : null;
}

/// The followed campaigns whose prayer times have all passed by [now]
/// (see [campaignRunsOutAt]), the longest ago first: each asks the person
/// to sign up for more prayer times or leave.
List<RanOutCampaign> campaignsToRenew(
  SubscribedCampaigns campaigns,
  List<PrayerTime> times, {
  required Campaign? Function(String key) campaignOf,
  required DateTime now,
}) {
  final out = <RanOutCampaign>[];
  for (final g in campaigns.list) {
    final at = campaignRunsOutAt(g, times, campaign: campaignOf(g.slug));
    if (at != null && !at.isAfter(now)) out.add((group: g, at: at));
  }
  out.sort((a, b) => a.at.compareTo(b.at));
  return out;
}

/// [campaignsToRenew] for what the app holds now.
List<RanOutCampaign> currentRenewals() => campaignsToRenew(
  app.campaigns.value,
  app.prayerTimes.value,
  campaignOf: knownCampaign,
  now: DateTime.now(),
);

/// [groups] with the campaigns in [toRenew] first, in its order, and the
/// rest after them in their own order: what needs the person's choice sits
/// in front on Home.
List<SubscribedCampaign> renewalsFirst(
  List<SubscribedCampaign> groups,
  List<RanOutCampaign> toRenew,
) {
  final first = [for (final r in toRenew) r.group.slug];
  return [
    for (final slug in first) groups.firstWhere((g) => g.slug == slug),
    for (final g in groups)
      if (!first.contains(g.slug)) g,
  ];
}
