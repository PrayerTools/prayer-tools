import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/db/app_database.dart';
import '../data/repositories.dart';
import '../models/campaign.dart';
import '../services/app_log.dart';
import '../services/campaign_days.dart';
import 'identity.dart';
import 'outbox.dart';

/// Prayer sessions: pings while praying, the amen at the end, and the
/// person's history (decisions D9, D20).
class PrayerArea {
  PrayerArea({
    required this._db,
    required this._outbox,
    required this._identity,
    required this._account,
    required this._content,
    required this._campaignOf,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final AppDatabase _db;
  final Outbox _outbox;
  final IdentityArea _identity;
  final AccountRepository _account;
  final PrayerContentRepository _content;

  /// The campaign behind a key, as the campaign list last loaded it.
  final Campaign? Function(String key) _campaignOf;
  final DateTime Function() _clock;

  static const _uuid = Uuid();

  /// Campaigns prayed for today: the "Prayed today" mark on home cards.
  final ValueNotifier<Set<String>> prayedToday = ValueNotifier(const {});

  /// The latest "praying now" count for the site being prayed for.
  final ValueNotifier<int?> prayingNow = ValueNotifier(null);

  static const Duration _prayingNowGap = Duration(minutes: 2);
  DateTime? _lastPrayingNow;

  Future<void> load() => _refreshPrayedToday();

  /// A new session id: the id every ping and the amen of one session share,
  /// which the server deduplicates on.
  String newSessionId() => _uuid.v4();

  /// A "still praying" ping. Sent only while online and dropped otherwise
  /// (decision D20); only a registered device can send one.
  Future<void> ping({
    required String campaignKey,
    required String sessionId,
    required int? day,
    required String language,
  }) async {
    final campaign = _campaignOf(campaignKey);
    final id = campaign?.campaignId;
    if (id == null || _identity.state.value is! Registered) return;
    try {
      final now = await _account.ping(campaign!.siteSlug, {
        'id': sessionId,
        'campaign': id,
        'day': ?day,
        'language': language,
      });
      if (now != null) prayingNow.value = now;
    } catch (e) {
      // Offline or refused: a missing ping only drops this session from a
      // count for a moment.
    }
  }

  /// Records a finished session: in the history at once, and through the
  /// outbox to the server (decision D9).
  Future<void> amen({
    required String campaignKey,
    required String sessionId,
    required int? day,
    required String language,
    required DateTime openedAt,
    required int seconds,
  }) async {
    final now = _clock();
    final campaign = _campaignOf(campaignKey);
    final campaignId = campaign?.campaignId;
    await _db.transaction(() async {
      await _db
          .into(_db.prayerRecords)
          .insertOnConflictUpdate(
            PrayerRecordsCompanion.insert(
              id: sessionId,
              campaignKey: campaignKey,
              seconds: seconds,
              openedAt: openedAt,
              prayedAt: now,
            ),
          );
      if (campaign != null && campaignId != null) {
        await _outbox.add(campaign.siteSlug, OutboxKind.amen, {
          'body': {
            'id': sessionId,
            'campaign': campaignId,
            'day': ?day,
            'language': language,
            'prayed_at': now.toUtc().toIso8601String(),
            'seconds': seconds,
          },
        });
      }
    });
    await _refreshPrayedToday();
  }

  /// How many times the person has said Amen for [campaignKey] on this
  /// phone.
  Future<int> amenCount(String campaignKey) =>
      (_db.selectOnly(_db.prayerRecords)
            ..addColumns([_db.prayerRecords.id.count()])
            ..where(_db.prayerRecords.campaignKey.equals(campaignKey)))
          .map((r) => r.read(_db.prayerRecords.id.count()) ?? 0)
          .getSingle();

  Future<void> _refreshPrayedToday() async {
    final start = dateOnly(_clock());
    final today = DateTime(start.year, start.month, start.day);
    final rows = await (_db.select(
      _db.prayerRecords,
    )..where((r) => r.prayedAt.isBiggerOrEqualValue(today))).get();
    prayedToday.value = {for (final r in rows) r.campaignKey};
  }

  /// Refetches [siteSlug]'s praying-now count, at most every two minutes.
  /// A failed fetch keeps the last value.
  Future<void> refreshPrayingNow(String siteSlug) async {
    final now = _clock();
    final last = _lastPrayingNow;
    if (last != null && now.difference(last) < _prayingNowGap) return;
    _lastPrayingNow = now;
    try {
      final count = await _content.prayingNow(siteSlug);
      if (count != null) prayingNow.value = count;
    } catch (e, s) {
      reportError(e, s, reason: 'praying now failed to load');
    }
  }
}
