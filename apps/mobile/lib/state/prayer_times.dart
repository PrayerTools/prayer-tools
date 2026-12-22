import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:uuid/uuid.dart';

import '../data/api/api_client.dart';
import '../data/db/app_database.dart';
import '../models/campaign.dart';
import '../models/prayer_time.dart';
import '../services/entry_progress.dart';
import 'outbox.dart';
import 'subscribed_campaigns.dart';

/// The most prayer times one person has in a campaign; the server refuses
/// more with `409 commitment_limit` (MAX_COMMITMENTS_PER_CAMPAIGN).
const maxPrayerTimesPerCampaign = 24;

/// The server's answer to a prayer time for a campaign that has ended.
const campaignNotOpenMessage = 'Campaign is not open';

/// The server's answer to a prayer time past [maxPrayerTimesPerCampaign].
const commitmentLimitMessage = 'commitment_limit';

/// The person's prayer times, stored in the server's commitment shape
/// (decision D6) and sent through the outbox.
///
/// A personal-start campaign has one prayer time; adding another changes it
/// (decision D24), as the server does.
class PrayerTimesArea implements OutboxHandler {
  PrayerTimesArea({
    required this._db,
    required this._outbox,
    required this._campaigns,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now {
    _outbox.handle([
      OutboxKind.postCommitment,
      OutboxKind.patchCommitment,
      OutboxKind.deleteCommitment,
    ], this);
  }

  final AppDatabase _db;
  final Outbox _outbox;
  final SubscribedCampaignsArea _campaigns;
  final DateTime Function() _clock;

  static const _uuid = Uuid();

  /// Every prayer time the person has (not the ones being removed), by time
  /// of day.
  final ValueNotifier<List<PrayerTime>> state = ValueNotifier(const []);

  List<PrayerTime> get value => state.value;

  /// [campaignKey]'s prayer times, by time of day.
  List<PrayerTime> forCampaign(String campaignKey) => [
    for (final t in state.value)
      if (t.campaignKey == campaignKey) t,
  ];

  /// The followed campaigns a new prayer time can go to: the open ones,
  /// except a personal-start campaign that already has its one (D24).
  List<SubscribedCampaign> campaignsTakingNewTimes() => [
    for (final g in _campaigns.value.list)
      if (g.isOpen &&
          !(g.personalStart && forCampaign(g.slug).isNotEmpty) &&
          forCampaign(g.slug).length < maxPrayerTimesPerCampaign)
        g,
  ];

  /// A new id for a prayer time made on the device.
  static String newId() => _uuid.v4();

  Future<void> load() => _reload();

  /// Times whose reminder was switched off on this phone before pausing
  /// replaced the switch (schema 3): paused now, so the server stops their
  /// emails too. Once each, after the followed campaigns have loaded.
  Future<void> pauseSwitchedOff() async {
    final rows = await (_db.select(
      _db.commitments,
    )..where((c) => c.remind.equals(false) & c.deleted.equals(false))).get();
    for (final r in rows) {
      if (_campaigns.value.bySlug(r.campaignKey) == null) continue;
      await setPaused(r.id, true);
      await (_db.update(_db.commitments)..where((c) => c.id.equals(r.id)))
          .write(const CommitmentsCompanion(remind: Value(true)));
    }
  }

  Future<void> _reload() async {
    final rows =
        await (_db.select(_db.commitments)
              ..where((c) => c.deleted.equals(false))
              ..orderBy([(c) => OrderingTerm.asc(c.time)]))
            .get();
    state.value = [for (final r in rows) _fromRow(r)];
  }

  /// Adds [time] for its campaign. On a personal-start campaign that already
  /// has a prayer time, that one changes instead.
  Future<void> add(PrayerTime time) async {
    final campaign = _campaigns.value.bySlug(time.campaignKey);
    if (campaign == null) return;
    final existing = forCampaign(time.campaignKey);
    if (campaign.personalStart && existing.isNotEmpty) {
      return update(_withRule(existing.first, time));
    }
    await _db.transaction(() async {
      await _db.into(_db.commitments).insert(_toRow(time));
      await _queuePost(campaign, time);
    });
    await _reload();
  }

  /// Saves a change to a prayer time.
  Future<void> update(PrayerTime time) async {
    final before = _byId(time.id);
    if (before == null || before.campaignKey != time.campaignKey) return;
    if (before.sameRuleAs(time)) return;
    final campaign = _campaigns.value.bySlug(time.campaignKey);
    if (campaign == null) return;
    await _db.transaction(() async {
      await (_db.update(
        _db.commitments,
      )..where((c) => c.id.equals(time.id))).write(_changes(time));
      if (before.serverId == null && await _outbox.dropPending(time.id)) {
        // Not sent yet: send the new rule in its place, still paused if it
        // was (the pause queued with it was dropped too).
        await _queueCreate(campaign, time.copyWith(paused: before.paused));
      } else {
        await _outbox.add(campaign.siteSlug, OutboxKind.patchCommitment, {
          'commitment': time.id,
          'body': time.toPatchJson(),
          'previous': before.toPatchJson(),
        }, subject: time.id);
      }
    });
    await _reload();
  }

  /// Pauses or resumes [id], as My prayer on the web does: while paused it
  /// reminds nobody, on this phone or by email, and stays out of the
  /// campaign's coverage and stats. One the server hasn't heard of yet is
  /// paused once it has.
  Future<void> setPaused(String id, bool paused) async {
    final t = _byId(id) ?? _timeOf(await _rowOf(id));
    final campaign = t == null ? null : _campaigns.value.bySlug(t.campaignKey);
    if (t == null || campaign == null || t.paused == paused) return;
    await _db.transaction(() async {
      await (_db.update(_db.commitments)..where((c) => c.id.equals(id))).write(
        CommitmentsCompanion(paused: Value(paused)),
      );
      await _outbox.add(campaign.siteSlug, OutboxKind.patchCommitment, {
        'commitment': id,
        'body': {'paused': paused},
        'previous': {'paused': !paused},
      }, subject: id);
    });
    await _reload();
  }

  /// Removes a prayer time. One the server never heard of just goes.
  Future<void> remove(String id) async {
    final t = _byId(id);
    if (t == null) return;
    final campaign = _campaigns.value.bySlug(t.campaignKey);
    await _db.transaction(() async {
      if (t.serverId == null && await _outbox.dropPending(id)) {
        await _deleteRow(id);
        return;
      }
      await (_db.update(_db.commitments)..where((c) => c.id.equals(id))).write(
        const CommitmentsCompanion(deleted: Value(true)),
      );
      await _outbox.add(
        campaign?.siteSlug ?? parseCampaignKey(t.campaignKey)!.$1,
        OutboxKind.deleteCommitment,
        {'commitment': id},
        subject: id,
      );
    });
    await _reload();
  }

  /// Removes every prayer time of [campaignKey]: the cascade behind leaving
  /// a campaign. Returns how many went.
  Future<int> removeForCampaign(String campaignKey) async {
    final times = forCampaign(campaignKey);
    for (final t in times) {
      await remove(t.id);
    }
    return times.length;
  }

  /// Forgets [campaignKey]'s prayer times on the phone only, with anything
  /// about them still waiting to be sent: the person left the campaign on
  /// the server, which keeps its prayer times on record (see
  /// [SubscribedCampaignsArea.unfollow]). Their reminders stop with them.
  Future<void> forgetForCampaign(String campaignKey) async {
    await _db.transaction(() async {
      for (final t in forCampaign(campaignKey)) {
        await _outbox.dropPending(t.id);
        await (_db.delete(
          _db.commitments,
        )..where((c) => c.id.equals(t.id))).go();
      }
      // Ones already removed, still waiting to tell the server, go too.
      await (_db.delete(
        _db.commitments,
      )..where((c) => c.campaignKey.equals(campaignKey))).go();
    });
    await _reload();
  }

  /// Queues every prayer time again as new, after the server lost them: a
  /// new account (A7) or a subscription it let go of (A6). [site] limits it
  /// to one site.
  Future<void> resend({String? site}) async {
    final rows = await (_db.select(
      _db.commitments,
    )..where((c) => c.deleted.equals(false))).get();
    for (final row in rows) {
      final t = _fromRow(row);
      final campaign = _campaigns.value.bySlug(t.campaignKey);
      if (campaign == null ||
          campaign.serverState == CampaignServerState.unsubscribed ||
          (site != null && campaign.siteSlug != site)) {
        continue;
      }
      await _db.transaction(() async {
        await (_db.update(_db.commitments)..where((c) => c.id.equals(t.id)))
            .write(const CommitmentsCompanion(serverId: Value(null)));
        await _outbox.dropPending(t.id);
        await _queueCreate(campaign, t);
      });
    }
    // Rows the person removed that the server never heard of go too.
    await (_db.delete(
      _db.commitments,
    )..where((c) => c.deleted.equals(true))).go();
    await _reload();
  }

  /// Brings [campaignKey]'s prayer times in line with the server's
  /// (A2, A3): the server's removals and edits win, except on prayer times
  /// with changes of the person's still on their way.
  Future<void> merge(
    String campaignKey,
    List<Map<String, dynamic>> serverJson,
  ) async {
    final local = await (_db.select(
      _db.commitments,
    )..where((c) => c.campaignKey.equals(campaignKey))).get();
    final byServerId = {
      for (final r in local)
        if (r.serverId != null) r.serverId!: r,
    };
    final seen = <String>{};
    for (final json in serverJson) {
      final serverId = json['id'] as String?;
      if (serverId == null) continue;
      seen.add(serverId);
      final row = byServerId[serverId];
      if (row == null) {
        // Added on the server, or our own whose answer never arrived.
        await _db
            .into(_db.commitments)
            .insert(
              _toRow(
                PrayerTime.fromApiJson(
                  json,
                  id: newId(),
                  campaignKey: campaignKey,
                ),
              ),
            );
        continue;
      }
      if (row.deleted || await _outbox.hasPending(row.id)) continue;
      final server = PrayerTime.fromApiJson(
        json,
        id: row.id,
        campaignKey: campaignKey,
      );
      if (!server.sameRuleAs(_fromRow(row))) {
        await (_db.update(
          _db.commitments,
        )..where((c) => c.id.equals(row.id))).write(_changes(server));
      }
    }
    for (final row in local) {
      final serverId = row.serverId;
      if (serverId == null || seen.contains(serverId)) continue;
      if (await _outbox.hasPending(row.id)) continue;
      await _deleteRow(row.id);
    }
    await _reload();
  }

  @override
  Future<void> delivered(OutboxEntry entry, Object? response) async {
    final id = entry.subject;
    if (id == null) return;
    switch (entry.kind) {
      case OutboxKind.postCommitment || OutboxKind.patchCommitment
          when response is Map<String, dynamic>:
        final row = _timeOf(await _rowOf(id));
        if (row == null) return;
        final server = PrayerTime.fromApiJson(
          response,
          id: id,
          campaignKey: row.campaignKey,
        );
        await (_db.update(_db.commitments)..where((c) => c.id.equals(id)))
            .write(_changes(row.withServerFields(server)));
        await _reload();
      case OutboxKind.deleteCommitment:
        await _deleteRow(id);
      default:
        break;
    }
  }

  @override
  Future<void> rejected(OutboxEntry entry, ApiException error) async {
    final id = entry.subject;
    if (id == null) return;
    final row = await _rowOf(id);
    switch (entry.kind) {
      case OutboxKind.postCommitment:
        await _deleteRow(id);
        if (row != null && error.message == 'Unsubscribed') {
          // They unsubscribed on the web since the phone last heard.
          await _campaigns.setSiteState(
            entry.queue,
            CampaignServerState.unsubscribed,
          );
        } else if (row != null && error.message == campaignNotOpenMessage) {
          // The campaign ended meanwhile. At the limit of prayer times
          // (`commitment_limit`) the campaign stays as it is.
          await _campaigns.setServerState(
            row.campaignKey,
            CampaignServerState.ended,
          );
        }
      case OutboxKind.patchCommitment:
        final previous =
            (jsonDecode(entry.payload) as Map<String, dynamic>)['previous']
                as Map<String, dynamic>?;
        final t = _timeOf(row);
        if (t != null && previous != null) {
          await (_db.update(_db.commitments)..where((c) => c.id.equals(id)))
              .write(_changes(_withPatch(t, previous)));
        }
      case OutboxKind.deleteCommitment:
        await (_db.update(_db.commitments)..where((c) => c.id.equals(id)))
            .write(const CommitmentsCompanion(deleted: Value(false)));
      default:
        break;
    }
    await _reload();
  }

  /// Queues [time] to be created, and paused straight after when it is:
  /// creating takes no pause.
  Future<void> _queueCreate(
    SubscribedCampaign campaign,
    PrayerTime time,
  ) async {
    await _queuePost(campaign, time);
    if (!time.paused) return;
    await _outbox.add(campaign.siteSlug, OutboxKind.patchCommitment, {
      'commitment': time.id,
      'body': {'paused': true},
      'previous': {'paused': false},
    }, subject: time.id);
  }

  Future<void> _queuePost(SubscribedCampaign campaign, PrayerTime time) =>
      _outbox.add(campaign.siteSlug, OutboxKind.postCommitment, {
        'commitment': time.id,
        'body': time.toApiJson(campaignSlug: campaign.campaignSlug),
      }, subject: time.id);

  PrayerTime? _byId(String id) {
    for (final t in state.value) {
      if (t.id == id) return t;
    }
    return null;
  }

  Future<Commitment?> _rowOf(String id) => (_db.select(
    _db.commitments,
  )..where((c) => c.id.equals(id))).getSingleOrNull();

  PrayerTime? _timeOf(Commitment? row) => row == null ? null : _fromRow(row);

  Future<void> _deleteRow(String id) async {
    await (_db.delete(_db.commitments)..where((c) => c.id.equals(id))).go();
    await _reload();
  }

  /// [target] with [rule]'s schedule: what changes when a personal-start
  /// campaign's one prayer time is set again.
  PrayerTime _withRule(PrayerTime target, PrayerTime rule) => target.copyWith(
    kind: rule.kind,
    frequency: rule.frequency,
    daysOfWeek: rule.daysOfWeek,
    dayOfMonth: rule.dayOfMonth,
    clearDayOfMonth: rule.dayOfMonth == null,
    dates: rule.dates,
    time: rule.time,
    timezone: rule.timezone,
    durationMin: rule.durationMin,
  );

  PrayerTime _withPatch(PrayerTime t, Map<String, dynamic> patch) =>
      patch['paused'] is bool && patch.length == 1
      ? t.copyWith(paused: patch['paused'] as bool)
      : t.copyWith(
          frequency: patch['frequency'] as String?,
          daysOfWeek: [
            for (final d in patch['days_of_week'] as List<dynamic>? ?? const [])
              (d as num).toInt(),
          ],
          dayOfMonth: (patch['day_of_month'] as num?)?.toInt(),
          clearDayOfMonth: patch['day_of_month'] == null,
          time: patch['time'] as String?,
          timezone: patch['timezone'] as String?,
          durationMin: (patch['duration_min'] as num?)?.toInt(),
        );

  PrayerTime _fromRow(Commitment r) => PrayerTime(
    id: r.id,
    serverId: r.serverId,
    campaignKey: r.campaignKey,
    kind: r.kind,
    frequency: r.frequency,
    daysOfWeek: r.daysOfWeek,
    dayOfMonth: r.dayOfMonth,
    dates: r.dates,
    time: r.time,
    timezone: r.timezone,
    durationMin: r.durationMin,
    paused: r.paused,
    startsOn: r.startsOn,
    endsOn: r.endsOn,
    progress: EntryProgress.fromCommitment(r.currentEntry, r.advancedOn),
  );

  /// [t] as an update to its row, keeping when it was made.
  CommitmentsCompanion _changes(PrayerTime t) =>
      _toRow(t).copyWith(createdAt: const Value.absent());

  CommitmentsCompanion _toRow(PrayerTime t) => CommitmentsCompanion.insert(
    id: t.id,
    serverId: Value(t.serverId),
    campaignKey: t.campaignKey,
    kind: t.kind,
    frequency: Value(t.frequency),
    daysOfWeek: Value(t.daysOfWeek),
    dayOfMonth: Value(t.dayOfMonth),
    dates: Value(t.dates),
    time: t.time,
    timezone: t.timezone,
    durationMin: Value(t.durationMin),
    paused: Value(t.paused),
    startsOn: Value(t.startsOn),
    endsOn: Value(t.endsOn),
    currentEntry: Value(t.progress == null ? null : t.progress!.done + 1),
    advancedOn: Value(t.progress?.advancedOn),
    createdAt: _clock(),
  );
}
