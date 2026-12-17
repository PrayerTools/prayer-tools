import 'package:material_ui/material_ui.dart';

import 'locale_controller.dart';
import 'reminders_notifications.dart' show timeInDeviceZone;

import 'package:intl/intl.dart' as intl;

import '../strings/app_strings.dart';
import '../models/prayer_time.dart';
import 'reminder_schedule.dart' show nextOccurrence, timeIn;

String formatReminderTime(BuildContext context, PrayerTime t) =>
    TimeOfDay(hour: t.hour, minute: t.minute).format(context);

/// [formatReminderTime], and while the phone is in another time zone than
/// the one [t] was set in, the same moment here: "7:00 AM in London ·
/// 2:00 AM here". Prayer times keep their zone when the person travels.
String formatReminderTimeWithLocal(BuildContext context, PrayerTime t) {
  if (t.kind == 'dates') {
    // Several moments: the next one, with its date.
    final next = nextOccurrence(t, DateTime.now());
    if (next != null) return formatMoment(context, next, t.timezone);
  }
  final set = formatReminderTime(context, t);
  final here = timeInDeviceZone(t);
  if (here == null) return set;
  return AppStrings.of(context).timeThereAndHere(
    set,
    zonePlaceName(t.timezone),
    TimeOfDay(hour: here.hour, minute: here.minute).format(context),
  );
}

/// The moment [at] as [zone] reads it: "Thu, Dec 17, 2026 · 7:15 PM".
String formatMoment(BuildContext context, DateTime at, String zone) {
  final local = timeIn(zone, at);
  final date = intl.DateFormat.yMMMEd(
    dateLocaleOf(Localizations.localeOf(context).toString()),
  ).format(DateTime(local.year, local.month, local.day));
  return '$date · ${TimeOfDay.fromDateTime(local).format(context)}';
}

/// [formatMoment] for one of [t]'s dates, with how long the prayer is when it
/// has a length.
String formatMomentOf(BuildContext context, PrayerTime t, DateTime at) =>
    _withLength(context, t, formatMoment(context, at, t.timezone));

/// [t] in full, a line for each moment: its chosen dates in order, or "Every
/// day · 7:00 AM · 15 minutes".
List<String> formatSchedule(BuildContext context, PrayerTime t) {
  if (t.kind == 'dates') {
    final moments = [for (final d in t.dates) ?DateTime.tryParse(d)]..sort();
    return [for (final at in moments) formatMomentOf(context, t, at)];
  }
  final when =
      '${formatReminderDays(context, t)} · ${formatReminderTime(context, t)}';
  return [_withLength(context, t, when)];
}

String _withLength(BuildContext context, PrayerTime t, String when) {
  final minutes = t.durationMin;
  if (minutes == null) return when;
  return '$when · ${AppStrings.of(context).minutesLabel(minutes)}';
}

/// The place an IANA time zone is named after: `America/New_York` →
/// "New York".
String zonePlaceName(String zone) => zone.split('/').last.replaceAll('_', ' ');

/// Localized weekday short names ordered by the locale's first day of week.
/// Index by DateTime weekday (1=Mon ... 7=Sun).
List<int> weekdaysInLocaleOrder(BuildContext context) {
  final firstDay = MaterialLocalizations.of(context).firstDayOfWeekIndex;
  // Material's index: 0=Sun ... 6=Sat. DateTime weekday: 1=Mon ... 7=Sun.
  return List.generate(7, (i) {
    final matIndex = (firstDay + i) % 7;
    return matIndex == 0 ? DateTime.sunday : matIndex;
  });
}

String shortWeekdayLabel(BuildContext context, int weekday) {
  // narrowWeekdays is length 7, indexed 0=Sun ... 6=Sat.
  final narrow = MaterialLocalizations.of(context).narrowWeekdays;
  return narrow[weekday == DateTime.sunday ? 0 : weekday];
}

/// The full localized weekday name (e.g. "Monday"), for accessibility labels
/// where the single-letter [shortWeekdayLabel] would be ambiguous.
String fullWeekdayLabel(BuildContext context, int weekday) {
  // 2024-01-01 is a Monday, so the day-of-month lines up with DateTime's
  // weekday numbering (1=Mon ... 7=Sun).
  final date = DateTime(2024, 1, weekday);
  return intl.DateFormat.EEEE(
    dateLocaleOf(Localizations.localeOf(context).toString()),
  ).format(date);
}

/// When [t] falls, in a few words: "Every day", "M · W · F", "15th of each
/// month", "On chosen dates".
String formatReminderDays(BuildContext context, PrayerTime t) {
  final l = AppStrings.of(context);
  final weekdays = t.weekdays;
  if (weekdays == null) {
    final day = t.dayOfMonth;
    if (t.frequency == 'monthly' && day != null) return l.monthlyOnDay(day);
    if (t.frequency == 'monthly' && t.daysOfWeek.isNotEmpty) {
      return l.monthlyOnWeekday(
        fullWeekdayLabel(context, dartWeekdayOf(t.daysOfWeek.first)),
      );
    }
    return l.onChosenDates;
  }
  if (weekdays.isEmpty) return l.noDaysSelected;
  if (weekdays.length == 7) return l.everyDay;
  final order = weekdaysInLocaleOrder(context);
  final selected = weekdays.toSet();
  return order
      .where(selected.contains)
      .map((w) => shortWeekdayLabel(context, w))
      .join(' · ');
}
