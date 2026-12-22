import 'campaign.dart';

/// A campaign's results, as the website's Stats page and an ended campaign's
/// page show them (the server's `StatsView`).
class CampaignStats {
  const CampaignStats({
    this.progress,
    this.signedUp,
    this.commitments = 0,
    this.prayers = 0,
    this.prayerMinutes = 0,
    this.minutesCommitted,
    this.groupPrayers = 0,
    this.prayingNow = 0,
  });

  final GoalProgress? progress;

  /// Ongoing campaigns: everyone who has signed up since the start.
  final int? signedUp;
  final int commitments;
  final int prayers;
  final int prayerMinutes;

  /// Ended campaigns: the minutes of prayer their prayer times committed to.
  final int? minutesCommitted;
  final int groupPrayers;
  final int prayingNow;

  static CampaignStats? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    int? count(String key) => (json[key] as num?)?.round();
    return CampaignStats(
      progress: GoalProgress.fromJson(json['progress']),
      signedUp: count('signedUp'),
      commitments: count('commitments') ?? 0,
      prayers: count('prayers') ?? 0,
      prayerMinutes: count('prayerMinutes') ?? 0,
      minutesCommitted: count('minutesCommitted'),
      groupPrayers: count('groupPrayers') ?? 0,
      prayingNow: count('prayingNow') ?? 0,
    );
  }
}
