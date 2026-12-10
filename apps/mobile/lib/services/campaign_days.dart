import '../models/campaign.dart';

/// The calendar date of [d], as a UTC midnight, so day arithmetic ignores
/// time zones and daylight saving.
DateTime dateOnly(DateTime d) => DateTime.utc(d.year, d.month, d.day);

/// `YYYY-MM-DD` for [d]'s calendar date.
String isoDate(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The API's day number for [campaign]'s prayer on [date], or null before
/// its first day.
///
/// Counts from the campaign's start date, a day, week or month per prayer as
/// its cadence says. Null for a personal-start campaign, which isn't prayed
/// by the calendar (see `EntryProgress`).
int? dayNumberFor(Campaign campaign, DateTime date) {
  final startDate = campaign.startDate;
  if (campaign.personalStart || startDate == null) return null;
  final start = dateOnly(startDate);
  final on = dateOnly(date);
  if (on.isBefore(start)) return null;
  final days = on.difference(start).inDays;
  return switch (campaign.cadence) {
    'weekly' => days ~/ 7 + 1,
    'monthly' =>
      (on.year - start.year) * 12 +
          on.month -
          start.month -
          (on.day < start.day ? 1 : 0) +
          1,
    _ => days + 1,
  };
}

/// [d]'s calendar date, as a local midnight: what the date bar steps through.
DateTime localDate(DateTime d) => DateTime(d.year, d.month, d.day);

/// Whether a date campaign hasn't started yet on [now]: there is nothing to
/// pray. Never true of a personal-start campaign, which starts when the
/// person joins it.
bool notStarted(Campaign c, DateTime now) {
  if (c.personalStart) return false;
  final start = c.startDate;
  if (start == null) return c.state == CampaignState.upcoming;
  return dateOnly(start).isAfter(dateOnly(now));
}

/// Whole days from [now] until a date campaign starts; null once it has
/// started, or when it has no start date.
int? daysUntilStart(Campaign c, DateTime now) {
  final start = c.startDate;
  if (!notStarted(c, now) || start == null) return null;
  return dateOnly(start).difference(dateOnly(now)).inDays;
}

/// Whether a date campaign has ended by [now]: past its end date, or the
/// server says so.
bool hasEnded(Campaign c, DateTime now) {
  if (c.personalStart) return false;
  final end = c.endDate;
  return c.state == CampaignState.ended ||
      (end != null && dateOnly(end).isBefore(dateOnly(now)));
}

/// The last day a date campaign has a prayer for as of [now]: today while it
/// runs, its end date once it has ended.
DateTime lastPrayerDate(Campaign c, DateTime now) {
  final end = c.endDate;
  return end != null && dateOnly(end).isBefore(dateOnly(now))
      ? localDate(end)
      : localDate(now);
}
