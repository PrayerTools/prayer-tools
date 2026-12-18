import 'package:flutter/foundation.dart';

import '../services/entry_progress.dart';

/// A prayer time: when the person means to pray for a campaign, in the
/// server's commitment shape (decision D6). The app's reminders are worked
/// out from these.
@immutable
class PrayerTime {
  const PrayerTime({
    required this.id,
    required this.campaignKey,
    required this.time,
    required this.timezone,
    this.serverId,
    this.kind = 'recurring',
    this.frequency = 'daily',
    this.daysOfWeek = const [],
    this.dayOfMonth,
    this.dates = const [],
    this.durationMin,
    this.paused = false,
    this.remind = true,
    this.startsOn,
    this.endsOn,
    this.progress,
  });

  /// Generated on the device.
  final String id;

  /// The server's id, once the server has it.
  final String? serverId;

  /// The campaign (`<site>~<campaign>`).
  final String campaignKey;

  /// `recurring` or `dates`.
  final String kind;

  /// `daily`, `weekly` or `monthly`; null for `dates`.
  final String? frequency;

  /// 0 = Sunday … 6 = Saturday, as the server counts them. Weekly rules list
  /// the days; a monthly rule without [dayOfMonth] has one ("the first
  /// Monday").
  final List<int> daysOfWeek;

  /// A monthly rule's day of the month (the server allows 1 and 15).
  final int? dayOfMonth;

  /// A `dates` rule's moments, as ISO strings.
  final List<String> dates;

  /// `HH:MM`, in [timezone].
  final String time;
  final String timezone;
  final int? durationMin;

  /// Paused on the server, from My prayer on the web, which takes it out of
  /// the campaign's coverage and stats. The app never pauses a time, but
  /// turning its reminder on starts it again.
  final bool paused;

  /// Whether this phone sends a reminder at this time. Device only: the
  /// server never hears of it.
  final bool remind;

  /// `YYYY-MM-DD`, from the server.
  final String? startsOn;
  final String? endsOn;

  /// Personal-start campaigns: how far the person has come, as the server
  /// last said.
  final EntryProgress? progress;

  /// Whether this phone reminds the person: not while paused on the server.
  bool get reminds => remind && !paused;

  int get hour => int.parse(time.split(':')[0]);
  int get minute => int.parse(time.split(':')[1]);

  /// Dart weekdays (Monday = 1 … Sunday = 7) this prayer time falls on each
  /// week, or null when it isn't a weekly pattern (monthly, dates).
  List<int>? get weekdays => switch (frequency) {
    'daily' when kind == 'recurring' => const [1, 2, 3, 4, 5, 6, 7],
    'weekly' when kind == 'recurring' => [
      for (final d in daysOfWeek) dartWeekdayOf(d),
    ]..sort(),
    _ => null,
  };

  /// What the server needs to create this prayer time
  /// (`POST /v1/sites/<site>/commitments`).
  Map<String, dynamic> toApiJson({required String campaignSlug}) => {
    'campaign': campaignSlug,
    'kind': kind,
    if (kind == 'recurring') 'frequency': frequency,
    if (kind == 'recurring') 'days_of_week': daysOfWeek,
    if (dayOfMonth != null) 'day_of_month': dayOfMonth,
    if (kind == 'dates') 'dates': dates,
    'time': time,
    'timezone': timezone,
    'duration_min': durationMin,
  };

  /// What the server accepts to change this prayer time
  /// (`PATCH /v1/sites/<site>/commitments/<id>`): the rule and its time zone.
  Map<String, dynamic> toPatchJson() => {
    'frequency': frequency,
    'days_of_week': daysOfWeek,
    'day_of_month': dayOfMonth,
    'time': time,
    'timezone': timezone,
    'duration_min': durationMin,
  };

  /// One commitment from the server, for [campaignKey].
  factory PrayerTime.fromApiJson(
    Map<String, dynamic> json, {
    required String id,
    required String campaignKey,
  }) => PrayerTime(
    id: id,
    serverId: json['id'] as String?,
    campaignKey: campaignKey,
    kind: json['kind'] as String? ?? 'recurring',
    frequency: json['frequency'] as String?,
    daysOfWeek: [
      for (final d in json['days_of_week'] as List<dynamic>? ?? const [])
        (d as num).toInt(),
    ],
    dayOfMonth: (json['day_of_month'] as num?)?.toInt(),
    dates: [
      for (final d in json['dates'] as List<dynamic>? ?? const []) d as String,
    ],
    time: (json['time'] as String? ?? '08:00').substring(0, 5),
    timezone: json['timezone'] as String? ?? 'UTC',
    durationMin: (json['duration_min'] as num?)?.toInt(),
    paused: json['paused'] == true,
    startsOn: json['starts_on'] as String?,
    endsOn: json['ends_on'] as String?,
    progress: EntryProgress.fromCommitment(
      (json['current_entry'] as num?)?.toInt(),
      json['advanced_on'] as String?,
    ),
  );

  /// This prayer time with the fields the server decides (its id, the dates
  /// it runs between, how far the person has come) taken from [server], and
  /// everything the person chose kept.
  PrayerTime withServerFields(PrayerTime server) => copyWith(
    serverId: server.serverId,
    startsOn: server.startsOn,
    endsOn: server.endsOn,
    progress: server.progress,
  );

  /// Whether [other] says the same thing as this prayer time, ignoring ids
  /// and the device's own [remind].
  bool sameRuleAs(PrayerTime other) =>
      campaignKey == other.campaignKey &&
      kind == other.kind &&
      frequency == other.frequency &&
      listEquals(daysOfWeek, other.daysOfWeek) &&
      dayOfMonth == other.dayOfMonth &&
      listEquals(dates, other.dates) &&
      time == other.time &&
      timezone == other.timezone &&
      durationMin == other.durationMin &&
      paused == other.paused &&
      startsOn == other.startsOn &&
      endsOn == other.endsOn &&
      progress == other.progress;

  PrayerTime copyWith({
    String? serverId,
    String? campaignKey,
    String? kind,
    String? frequency,
    List<int>? daysOfWeek,
    int? dayOfMonth,
    bool clearDayOfMonth = false,
    List<String>? dates,
    String? time,
    String? timezone,
    int? durationMin,
    bool? paused,
    bool? remind,
    String? startsOn,
    String? endsOn,
    EntryProgress? progress,
  }) => PrayerTime(
    id: id,
    serverId: serverId ?? this.serverId,
    campaignKey: campaignKey ?? this.campaignKey,
    kind: kind ?? this.kind,
    frequency: frequency ?? this.frequency,
    daysOfWeek: daysOfWeek ?? this.daysOfWeek,
    dayOfMonth: clearDayOfMonth ? null : dayOfMonth ?? this.dayOfMonth,
    dates: dates ?? this.dates,
    time: time ?? this.time,
    timezone: timezone ?? this.timezone,
    durationMin: durationMin ?? this.durationMin,
    paused: paused ?? this.paused,
    remind: remind ?? this.remind,
    startsOn: startsOn ?? this.startsOn,
    endsOn: endsOn ?? this.endsOn,
    progress: progress ?? this.progress,
  );
}

/// How long a prayer lasts, in minutes, when neither the person nor the
/// campaign set a length.
const int defaultPrayerMinutes = 15;

/// The server's weekday (0 = Sunday … 6 = Saturday) as a Dart weekday
/// (Monday = 1 … Sunday = 7).
int dartWeekdayOf(int serverDay) =>
    serverDay == 0 ? DateTime.sunday : serverDay;

/// A Dart weekday as the server's (0 = Sunday … 6 = Saturday).
int serverWeekdayOf(int dartWeekday) => dartWeekday % 7;

/// `HH:MM` for [hour] and [minute].
String clockTime(int hour, int minute) =>
    '${hour.toString().padLeft(2, '0')}:${minute.toString().padLeft(2, '0')}';
