import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';

import '../data/api/api_client.dart';
import '../data/db/app_database.dart';
import '../data/repositories.dart';
import '../services/app_log.dart';
import 'identity.dart';

/// How the server answered one outbox entry.
sealed class OutboxOutcome {
  const OutboxOutcome();
}

/// Done. [response] is the server's JSON, when it sent one.
final class Delivered extends OutboxOutcome {
  const Delivered(this.response);

  final Object? response;
}

/// Not reached, or the server failed: send the same entry again later.
final class RetryLater extends OutboxOutcome {
  const RetryLater();
}

/// The server doesn't know the credential: the device was removed (A7).
final class CredentialRejected extends OutboxOutcome {
  const CredentialRejected();
}

/// The server's answer, with a `401`, when the person deleted their account
/// (on the web or on another phone): this phone clears itself instead of
/// registering again.
const accountDeletedMessage = 'Account deleted';

/// The person deleted their account: the phone clears itself and goes back
/// to onboarding, sending nothing again.
final class AccountDeleted extends OutboxOutcome {
  const AccountDeleted();
}

/// The site is draft, suspended or deleted: nothing for it can land.
final class SiteGone extends OutboxOutcome {
  const SiteGone();
}

/// The server refused the entry for good (decision D21).
final class Rejected extends OutboxOutcome {
  const Rejected(this.error);

  final ApiException error;
}

/// What [error] means for an entry of [kind].
OutboxOutcome outcomeOf(ApiException error, OutboxKind kind) {
  final status = error.statusCode;
  if (error.isNetwork || error.isServer || status == 408 || status == 429) {
    return const RetryLater();
  }
  if (status == 401) {
    return error.message == accountDeletedMessage
        ? const AccountDeleted()
        : const CredentialRejected();
  }
  if (status == 404 && error.message == 'Site not found') {
    return const SiteGone();
  }
  // Removing something the server no longer has is done already.
  if (status == 404 &&
      (kind == OutboxKind.deleteCommitment ||
          kind == OutboxKind.deleteSubscription)) {
    return const Delivered(null);
  }
  return Rejected(error);
}

/// Applies the server's answer to an entry to the device's own data.
abstract interface class OutboxHandler {
  /// The entry landed; [response] is the server's JSON.
  Future<void> delivered(OutboxEntry entry, Object? response);

  /// The server refused the entry for good: undo its local change.
  Future<void> rejected(OutboxEntry entry, ApiException error);
}

/// A change the server refused, for the app to tell the person about.
@immutable
class OutboxNotice {
  const OutboxNotice(this.kind, this.statusCode, [this.message = '']);

  final OutboxKind kind;

  /// The server's answer: 409 on a prayer time means its campaign ended,
  /// or, with [message] `commitment_limit`, that it holds as many prayer
  /// times as it can.
  final int? statusCode;

  final String message;
}

/// Changes on their way to the server (decision D3): one ordered queue per
/// site, sent independently, after the device's own queue (decision D23).
///
/// Nothing is sent until [mayRegister] says so (onboarding has ended,
/// decision D4); then the device registers first if it needs to.
class Outbox {
  Outbox({
    required this._db,
    required this._account,
    required this._identity,
    required this._mayRegister,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now,
       _zone = Zone.current;

  final AppDatabase _db;
  final AccountRepository _account;
  final IdentityArea _identity;
  final bool Function() _mayRegister;
  final DateTime Function() _clock;

  /// Where sending runs: never inside the database transaction that queued
  /// an entry, whose zone would route the outbox's queries to a transaction
  /// that has since closed.
  final Zone _zone;

  final Map<OutboxKind, OutboxHandler> _handlers = {};

  /// Called when the server says a site is gone, before its queue is
  /// emptied.
  Future<void> Function(String site)? onSiteGone;

  /// Called after a `401`, with the old credential already forgotten. It
  /// re-queues everything the server needs to know (A7).
  Future<void> Function()? onCredentialRejected;

  /// Called when the server says the person deleted their account; it
  /// clears the phone.
  Future<void> Function()? onAccountDeleted;

  /// The last change the server refused, for a brief notice.
  final ValueNotifier<OutboxNotice?> notice = ValueNotifier(null);

  /// The entries being sent right now.
  final Set<int> _inFlight = {};

  Future<void>? _running;
  bool _again = false;
  Timer? _retryTimer;
  DateTime? _retryAt;

  /// Routes the answers to entries of [kinds] to [handler].
  void handle(Iterable<OutboxKind> kinds, OutboxHandler handler) {
    for (final kind in kinds) {
      _handlers[kind] = handler;
    }
  }

  /// Queues a request and starts sending. Call it inside the transaction
  /// that makes the matching local change, so the two land together.
  Future<void> add(
    String queue,
    OutboxKind kind,
    Map<String, dynamic> payload, {
    String? subject,
  }) async {
    await _db
        .into(_db.outboxEntries)
        .insert(
          OutboxEntriesCompanion.insert(
            queue: queue,
            kind: kind,
            subject: Value(subject),
            payload: jsonEncode(payload),
            createdAt: _clock(),
          ),
        );
    scheduleFlush();
  }

  /// How many entries are waiting to be sent.
  Future<int> pendingCount() => _db.outboxEntries.count().getSingle();

  /// Whether any entry about [subject] is still waiting to be sent.
  Future<bool> hasPending(String subject) async {
    final row =
        await (_db.select(_db.outboxEntries)
              ..where((e) => e.subject.equals(subject))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// Whether anything for [queue] is still waiting to be sent.
  Future<bool> hasPendingIn(String queue) async {
    final row =
        await (_db.select(_db.outboxEntries)
              ..where((e) => e.queue.equals(queue))
              ..limit(1))
            .getSingleOrNull();
    return row != null;
  }

  /// Removes the waiting entries about [subject], for a change the person
  /// undid before it was sent. Returns false, and removes nothing, when one
  /// of them is being sent right now: its answer is still to come.
  Future<bool> dropPending(String subject) async {
    final entries = await (_db.select(
      _db.outboxEntries,
    )..where((e) => e.subject.equals(subject))).get();
    if (entries.any((e) => _inFlight.contains(e.id))) return false;
    await (_db.delete(
      _db.outboxEntries,
    )..where((e) => e.subject.equals(subject))).go();
    return true;
  }

  /// Starts sending after the current microtask, so a burst of [add]s sends
  /// in one pass.
  void scheduleFlush() => _zone.scheduleMicrotask(() => unawaited(flush()));

  /// Sends everything that is due. A call while a pass runs makes that pass
  /// go round again, and returns when it has finished.
  Future<void> flush() {
    final running = _running;
    if (running != null) {
      _again = true;
      return running;
    }
    return _running = _flushLoop().whenComplete(() => _running = null);
  }

  Future<void> _flushLoop() async {
    do {
      _again = false;
      await _pass();
    } while (_again);
  }

  Future<void> _pass() async {
    if (!_mayRegister()) return;
    final queues = await _queues();
    if (queues.isEmpty) return;
    try {
      await _identity.ensureRegistered();
    } on ApiException catch (e, s) {
      reportError(e, s, reason: 'device registration failed');
      _retryIn(_backoff(1));
      return;
    }
    // The device's own queue first, then every site at once.
    if (queues.remove(deviceQueue)) {
      if (!await _runQueue(deviceQueue)) return;
    }
    final results = await Future.wait(queues.map(_runQueue));
    if (results.contains(false)) _again = true;
  }

  Future<List<String>> _queues() async {
    final query = _db.selectOnly(_db.outboxEntries, distinct: true)
      ..addColumns([_db.outboxEntries.queue]);
    return [
      for (final row in await query.get()) row.read(_db.outboxEntries.queue)!,
    ];
  }

  /// Sends [queue]'s entries in order until it is empty or blocked. Returns
  /// false when the whole pass has to start again (a new credential).
  Future<bool> _runQueue(String queue) async {
    while (true) {
      final entry =
          await (_db.select(_db.outboxEntries)
                ..where((e) => e.queue.equals(queue))
                ..orderBy([(e) => OrderingTerm.asc(e.id)])
                ..limit(1))
              .getSingleOrNull();
      if (entry == null) return true;
      final due = entry.notBefore;
      if (due != null && due.isAfter(_clock())) {
        _retryIn(due.difference(_clock()));
        return true;
      }
      _inFlight.add(entry.id);
      final _Next next;
      try {
        next = await _deliver(queue, entry);
      } finally {
        _inFlight.remove(entry.id);
      }
      switch (next) {
        case _Next.carryOn:
          continue;
        case _Next.stopQueue:
          return true;
        case _Next.restartPass:
          return false;
      }
    }
  }

  /// Sends one entry and applies the server's answer.
  Future<_Next> _deliver(String queue, OutboxEntry entry) async {
    switch (await _send(entry)) {
      case Delivered(:final response):
        await _handlers[entry.kind]?.delivered(entry, response);
        await _remove(entry);
        return _Next.carryOn;
      case RetryLater():
        final attempts = entry.attempts + 1;
        final wait = _backoff(attempts);
        await (_db.update(
          _db.outboxEntries,
        )..where((e) => e.id.equals(entry.id))).write(
          OutboxEntriesCompanion(
            attempts: Value(attempts),
            notBefore: Value(_clock().add(wait)),
          ),
        );
        _retryIn(wait);
        return _Next.stopQueue;
      case CredentialRejected():
        await _identity.forget();
        await onCredentialRejected?.call();
        return _Next.restartPass;
      case AccountDeleted():
        await onAccountDeleted?.call();
        return _Next.stopQueue;
      case SiteGone():
        await onSiteGone?.call(queue);
        await (_db.delete(
          _db.outboxEntries,
        )..where((e) => e.queue.equals(queue))).go();
        return _Next.stopQueue;
      case Rejected(:final error):
        reportError(error, null, reason: 'server refused ${entry.kind}');
        await _handlers[entry.kind]?.rejected(entry, error);
        await _remove(entry);
        notice.value = OutboxNotice(
          entry.kind,
          error.statusCode,
          error.message,
        );
        return _Next.carryOn;
    }
  }

  Future<void> _remove(OutboxEntry entry) =>
      (_db.delete(_db.outboxEntries)..where((e) => e.id.equals(entry.id))).go();

  Future<OutboxOutcome> _send(OutboxEntry entry) async {
    final payload = jsonDecode(entry.payload) as Map<String, dynamic>;
    final site = entry.queue;
    try {
      return Delivered(await _call(entry.kind, site, payload));
    } on ApiException catch (e) {
      return outcomeOf(e, entry.kind);
    } on _NothingToSend {
      return const Delivered(null);
    }
  }

  Future<Object?> _call(
    OutboxKind kind,
    String site,
    Map<String, dynamic> payload,
  ) async {
    Map<String, dynamic> body() => payload['body'] as Map<String, dynamic>;
    switch (kind) {
      case OutboxKind.patchDevice:
        await _account.patchDevice(body());
        return null;
      case OutboxKind.collect:
        await _account.collect(body());
        return null;
      case OutboxKind.putSubscription:
        return _account.putSubscription(site, body());
      case OutboxKind.deleteSubscription:
        await _account.deleteSubscription(site);
        return null;
      case OutboxKind.postCommitment:
        return _account.postCommitment(site, body());
      case OutboxKind.patchCommitment:
        return _account.patchCommitment(
          site,
          await _serverIdOf(payload),
          body(),
        );
      case OutboxKind.deleteCommitment:
        await _account.deleteCommitment(site, await _serverIdOf(payload));
        return null;
      case OutboxKind.amen:
        await _account.amen(site, body());
        return null;
      case OutboxKind.leaveCampaign:
        await _account.leaveCampaign(site, body());
        return null;
      case OutboxKind.signupDetails:
        await _account.sendSignupDetails(site, body());
        return null;
    }
  }

  /// The server id of the prayer time an entry is about. A prayer time the
  /// server never accepted has none, and there is nothing to change.
  Future<String> _serverIdOf(Map<String, dynamic> payload) async {
    final id = payload['commitment'] as String;
    final row = await (_db.select(
      _db.commitments,
    )..where((c) => c.id.equals(id))).getSingleOrNull();
    final serverId = row?.serverId;
    if (serverId == null) throw const _NothingToSend();
    return serverId;
  }

  Duration _backoff(int attempts) => Duration(
    seconds: math.min(3600, 5 * math.pow(2, math.min(attempts, 10)).toInt()),
  );

  /// Flushes again after [wait], or sooner if a retry is already due.
  void _retryIn(Duration wait) {
    final at = _clock().add(wait);
    final current = _retryAt;
    if (_retryTimer?.isActive == true &&
        current != null &&
        !at.isBefore(current)) {
      return;
    }
    _retryTimer?.cancel();
    _retryAt = at;
    _retryTimer = _zone.createTimer(wait, () {
      _retryAt = null;
      unawaited(flush());
    });
  }

  /// Sends what's waiting now, ignoring back-off: the app came back to the
  /// foreground, when a connection is most likely.
  Future<void> retryNow() async {
    _retryTimer?.cancel();
    await _db
        .update(_db.outboxEntries)
        .write(const OutboxEntriesCompanion(notBefore: Value(null)));
    await flush();
  }

  void dispose() => _retryTimer?.cancel();
}

/// What a queue does after one entry.
enum _Next { carryOn, stopQueue, restartPass }

class _NothingToSend implements Exception {
  const _NothingToSend();
}
