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
/// A campaign that starts on a date counts from that date, a day, week or
/// month per prayer as its cadence says. A personal-start campaign counts
/// from [personalStart]: the day the person joined it.
int? dayNumberFor(Campaign campaign, DateTime date, DateTime personalStart) {
  final start = campaign.personalStart
      ? dateOnly(personalStart)
      : campaign.startDate == null
      ? null
      : dateOnly(campaign.startDate!);
  if (start == null) return null;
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
