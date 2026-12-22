import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'app_database.g.dart';

/// What the server last said about a followed campaign (decision D19).
enum CampaignServerState {
  /// Running, or not yet started.
  open,

  /// The campaign has ended.
  ended,

  /// The person's subscription on the site is `completed`.
  finished,

  /// The site is unpublished, archived, suspended or deleted.
  unavailable,

  /// The person unsubscribed from the site, on the web or by a link in an
  /// email. Only their own tap starts it again.
  unsubscribed,
}

/// What an outbox entry asks the server to do.
enum OutboxKind {
  patchDevice,
  putSubscription,
  deleteSubscription,
  postCommitment,
  patchCommitment,
  deleteCommitment,
  amen,
  collect,
  leaveCampaign,
  signupDetails,
}

/// A campaign the person follows, keyed `<site>~<campaign>` as the rest of
/// the app keys campaigns.
class FollowedCampaigns extends Table {
  TextColumn get key => text()();
  TextColumn get siteSlug => text()();
  TextColumn get campaignSlug => text()();

  /// The server's campaign id, needed for amens and pings. Null until a
  /// campaign list or the pull has told us.
  TextColumn get campaignId => text().nullable()();
  TextColumn get name => text()();
  TextColumn get imageUrl => text().nullable()();

  /// Each person starts the campaign when they join it (`start_mode` is
  /// `join`): one prayer time, and day 1 is the day they joined.
  BoolColumn get personalStart =>
      boolean().withDefault(const Constant(false))();

  /// The language picked for this campaign, or null to follow the app's
  /// prayer language (decision D13).
  TextColumn get language => text().nullable()();
  TextColumn get serverState =>
      textEnum<CampaignServerState>().withDefault(const Constant('open'))();
  DateTimeColumn get followedAt => dateTime()();

  /// Personal-start campaigns: entries prayed, and the day (`YYYY-MM-DD`)
  /// the person last moved forward (`EntryProgress`).
  IntColumn get entriesDone => integer().withDefault(const Constant(0))();
  TextColumn get advancedOn => text().nullable()();

  @override
  Set<Column> get primaryKey => {key};
}

/// The person's subscription on one site, as the server last reported it.
class SiteSubscriptions extends Table {
  TextColumn get siteSlug => text()();
  TextColumn get serverId => text().nullable()();

  /// `active`, `inactive`, `completed` or `unsubscribed`.
  TextColumn get status => text().nullable()();

  /// Whether the subscription's emails are on. One subscription per site,
  /// shared with the web: a web sign-up turns them on, the app's own start
  /// with them off.
  BoolColumn get email => boolean().withDefault(const Constant(false))();

  /// Whether its address is confirmed: emails go out only once it is.
  BoolColumn get emailConfirmed =>
      boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {siteSlug};
}

/// A prayer time, in the server's commitment shape (decision D6).
class Commitments extends Table {
  /// Generated on the device; the server's id is [serverId].
  TextColumn get id => text()();
  TextColumn get serverId => text().nullable()();
  TextColumn get campaignKey => text()();

  /// `recurring` or `dates`.
  TextColumn get kind => text()();

  /// `daily`, `weekly` or `monthly`; null for `dates`.
  TextColumn get frequency => text().nullable()();

  /// 0 = Sunday … 6 = Saturday, as the server counts them.
  TextColumn get daysOfWeek =>
      text().map(const _IntListConverter()).withDefault(const Constant('[]'))();
  IntColumn get dayOfMonth => integer().nullable()();
  TextColumn get dates => text()
      .map(const _StringListConverter())
      .withDefault(const Constant('[]'))();

  /// `HH:MM`, in [timezone].
  TextColumn get time => text()();
  TextColumn get timezone => text()();
  IntColumn get durationMin => integer().nullable()();

  /// Paused, in the app or on the web: no reminders, on the phone or by
  /// email, and out of coverage and stats.
  BoolColumn get paused => boolean().withDefault(const Constant(false))();

  /// Schema 3 only: the phone's own reminder switch for this time, before
  /// pausing replaced it. A time switched off there is paused once, on the
  /// next launch (`PrayerTimesArea.load`), and this goes back to true.
  BoolColumn get remind => boolean().withDefault(const Constant(true))();
  TextColumn get startsOn => text().nullable()();
  TextColumn get endsOn => text().nullable()();

  /// Personal-start campaigns: the entry the person is on, and the day
  /// (`YYYY-MM-DD`) they last moved forward, as the server last said.
  IntColumn get currentEntry => integer().nullable()();
  TextColumn get advancedOn => text().nullable()();

  /// Removed by the person; kept until the server has been told, so the
  /// outbox can name its server id.
  BoolColumn get deleted => boolean().withDefault(const Constant(false))();
  DateTimeColumn get createdAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A change waiting to be sent to the server (decision D3).
class OutboxEntries extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// The site slug the entry belongs to, or [deviceQueue] for the device's
  /// own requests. Each queue is sent in order, on its own (decision D23).
  TextColumn get queue => text()();
  TextColumn get kind => textEnum<OutboxKind>()();

  /// What the entry is about (a commitment id or a campaign key), so the
  /// merge can tell which local rows still have changes on their way.
  TextColumn get subject => text().nullable()();
  TextColumn get payload => text()();
  IntColumn get attempts => integer().withDefault(const Constant(0))();
  DateTimeColumn get notBefore => dateTime().nullable()();
  DateTimeColumn get createdAt => dateTime()();
}

/// The queue name for requests that belong to the device, not a site.
const String deviceQueue = '';

/// One finished prayer session (decision D9). [id] is the session id the
/// server deduplicates amens on.
class PrayerRecords extends Table {
  TextColumn get id => text()();
  TextColumn get campaignKey => text()();
  IntColumn get seconds => integer()();
  DateTimeColumn get openedAt => dateTime()();
  DateTimeColumn get prayedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {id};
}

/// A `GET` response as the server last sent it, kept for offline use:
/// campaign lists and pages, and the prayer content stored ahead (decision
/// D8). Past days are kept.
class CachedResponses extends Table {
  TextColumn get url => text()();
  TextColumn get body => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {url};
}

@DriftDatabase(
  tables: [
    FollowedCampaigns,
    SiteSubscriptions,
    Commitments,
    OutboxEntries,
    PrayerRecords,
    CachedResponses,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'prayer_tools'));

  @override
  int get schemaVersion => 4;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(followedCampaigns, followedCampaigns.entriesDone);
        await m.addColumn(followedCampaigns, followedCampaigns.advancedOn);
        await m.addColumn(commitments, commitments.advancedOn);
      }
      if (from < 3) await m.addColumn(commitments, commitments.remind);
      if (from < 4) {
        await m.addColumn(siteSubscriptions, siteSubscriptions.email);
        await m.addColumn(siteSubscriptions, siteSubscriptions.emailConfirmed);
      }
    },
  );

  /// Empties every table: the Debug screen's reset, and a change of server.
  Future<void> clearAll() => transaction(() async {
    for (final table in allTables) {
      await delete(table).go();
    }
  });
}

class _IntListConverter extends TypeConverter<List<int>, String> {
  const _IntListConverter();

  @override
  List<int> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<int>();

  @override
  String toSql(List<int> value) => jsonEncode(value);
}

class _StringListConverter extends TypeConverter<List<String>, String> {
  const _StringListConverter();

  @override
  List<String> fromSql(String fromDb) =>
      (jsonDecode(fromDb) as List<dynamic>).cast<String>();

  @override
  String toSql(List<String> value) => jsonEncode(value);
}
