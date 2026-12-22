import '../data/api/api_client.dart';
import '../data/db/app_database.dart';
import '../data/repositories.dart';
import '../services/app_log.dart';
import 'identity.dart';
import 'outbox.dart';
import 'past_campaigns.dart';
import 'prayer_times.dart';
import 'run_notices.dart';
import 'subscribed_campaigns.dart';

/// How a [SyncArea.pull] went, for a screen that reports it.
enum PullOutcome {
  /// The server's view was fetched and merged.
  done,

  /// Another pull was already running; it brings the same data.
  alreadyRunning,

  /// The device isn't registered with the server yet, so there is nothing
  /// to pull.
  notRegistered,

  /// The server couldn't be reached.
  offline,

  /// The server refused the device's credential; it is being registered
  /// again, with everything queued for the new account.
  credentialRejected,

  /// The person deleted their account; the phone is being cleared.
  accountDeleted,

  /// The server answered with an error (reported to crash reporting).
  failed,
}

/// The pull: what the server says about the person's subscriptions,
/// brought onto the device (A2–A6). Runs on launch and on resume.
///
/// The server wins on status and removals; the person's own choices still
/// in the outbox win over the server's copy of them.
class SyncArea {
  SyncArea({
    required this._db,
    required this._account,
    required this._identity,
    required this._outbox,
    required this._campaigns,
    required this._prayerTimes,
    required this._past,
    required this._runNotices,
  }) {
    _outbox.onSiteGone = _siteGone;
    _outbox.onCredentialRejected = _replayAll;
    _outbox.onAccountDeleted = _accountDeleted;
  }

  /// Clears the phone once the server says the person deleted their account
  /// (on the web, or on another phone): set in `main` to `resetDevice`.
  Future<void> Function()? onAccountDeleted;

  Future<void>? _clearing;

  /// Clears the phone once, however many requests heard the news.
  Future<void> _accountDeleted() =>
      _clearing ??= (onAccountDeleted?.call() ?? Future.value()).whenComplete(
        () => _clearing = null,
      );

  final AppDatabase _db;
  final AccountRepository _account;
  final IdentityArea _identity;
  final Outbox _outbox;
  final SubscribedCampaignsArea _campaigns;
  final PrayerTimesArea _prayerTimes;
  final PastCampaignsArea _past;
  final RunNoticesArea _runNotices;

  bool _pulling = false;

  /// Pulls `/v1/me/subscriptions` and merges it. Does nothing before the
  /// device is registered, or offline.
  Future<PullOutcome> pull() async {
    if (_pulling) return PullOutcome.alreadyRunning;
    if (_identity.state.value is! Registered) return PullOutcome.notRegistered;
    _pulling = true;
    try {
      final Map<String, dynamic> body;
      try {
        body = await _account.mySubscriptions(held: await _held());
      } on ApiException catch (e, s) {
        if (e.statusCode == 401 && e.message == accountDeletedMessage) {
          await _accountDeleted();
          return PullOutcome.accountDeleted;
        }
        if (e.statusCode == 401) {
          // The device was removed (A7): the outbox handles it, with
          // everything queued again for the new account.
          await _identity.forget();
          await _replayAll();
          return PullOutcome.credentialRejected;
        }
        if (e.isNetwork) return PullOutcome.offline;
        reportError(e, s, reason: 'pull failed');
        return PullOutcome.failed;
      }
      await _merge(body);
      return PullOutcome.done;
    } finally {
      _pulling = false;
    }
  }

  /// The subscription the phone holds on each site, by its server id.
  Future<Map<String, String>> _held() async => {
    for (final s in await _db.select(_db.siteSubscriptions).get())
      s.siteSlug: ?s.serverId,
  };

  Future<void> _merge(Map<String, dynamic> body) async {
    final listed = <String>{};
    final past = <PastCampaign>[];
    for (final raw in body['subscriptions'] as List<dynamic>? ?? const []) {
      final entry = raw as Map<String, dynamic>;
      final site = entry['site'] as Map<String, dynamic>;
      final slug = site['slug'] as String;
      listed.add(slug);
      await _mergeSite(slug, site, entry);
      for (final p in entry['past'] as List<dynamic>? ?? const []) {
        past.add(PastCampaign.fromApi(site, p as Map<String, dynamic>));
      }
    }
    await _lostSites(listed, {
      for (final slug in body['deleted_sites'] as List<dynamic>? ?? const [])
        slug as String,
    });
    await _past.replace(past);
    if (body['waiting_to_hear'] case final List<dynamic> waiting) {
      await _runNotices.replace(waiting);
    }
  }

  Future<void> _mergeSite(
    String slug,
    Map<String, dynamic> site,
    Map<String, dynamic> entry,
  ) async {
    final subscription = entry['subscription'] as Map<String, dynamic>;
    // A choice of the person's still on its way (starting again after an
    // unsubscribe, say) is newer than the server's answer.
    if (!await _outbox.hasPending(slug)) {
      await _campaigns.applySubscription(slug, subscription);
    }
    if (subscription['status'] != 'unsubscribed') await _adoptNew(slug, entry);
    final followed = _campaigns.value.onSite(slug).toList();
    if (site['status'] != 'published') {
      await _campaigns.setSiteState(slug, CampaignServerState.unavailable);
    }
    for (final raw in entry['campaigns'] as List<dynamic>? ?? const []) {
      final campaign = raw as Map<String, dynamic>;
      final key = '$slug~${campaign['slug']}';
      final g = _campaigns.value.bySlug(key);
      if (g == null) continue;
      final id = campaign['id'] as String?;
      if (id != null && g.campaignId != id) {
        await _campaigns.setCampaignId(key, id);
      }
      if (campaign['status'] == 'ended' && g.isOpen) {
        await _campaigns.setServerState(key, CampaignServerState.ended);
      }
      await _prayerTimes.merge(key, [
        for (final c in campaign['commitments'] as List<dynamic>? ?? const [])
          c as Map<String, dynamic>,
      ]);
      // A personal-start campaign prayed on the web, or before a reinstall,
      // is further on there than here.
      for (final t in _prayerTimes.forCampaign(key)) {
        if (t.progress case final p?) await _campaigns.mergeProgress(key, p);
      }
    }
    // Followed campaigns the server lists no prayer times for: any of
    // theirs it had are gone.
    final withTimes = {
      for (final raw in entry['campaigns'] as List<dynamic>? ?? const [])
        '$slug~${(raw as Map<String, dynamic>)['slug']}',
    };
    for (final g in followed) {
      if (!withTimes.contains(g.slug)) {
        await _prayerTimes.merge(g.slug, const []);
      }
    }
  }

  /// Campaigns on [site] with prayer times on the server that this phone
  /// doesn't follow: followed on another phone of the account the person
  /// signed in to. They come onto this phone too, with their prayer times
  /// (merged next). Not while anything for the site is still on its way, so
  /// a campaign just left here isn't brought back before the server hears
  /// of it; nor an ended one, which there is nothing left to pray in.
  Future<void> _adoptNew(String site, Map<String, dynamic> entry) async {
    if (await _outbox.hasPendingIn(site)) return;
    for (final raw in entry['campaigns'] as List<dynamic>? ?? const []) {
      final c = raw as Map<String, dynamic>;
      final commitments = c['commitments'] as List<dynamic>? ?? const [];
      if (commitments.isEmpty || c['status'] == 'ended') continue;
      await _campaigns.adopt(
        siteSlug: site,
        campaignSlug: c['slug'] as String,
        name: c['name'] as String? ?? '',
        campaignId: c['id'] as String?,
        personalStart: c['start_mode'] == 'join',
      );
    }
  }

  /// Followed sites the server no longer lists for this account. A site the
  /// server knew (it gave a subscription id) and nothing is on its way to:
  /// the server let go of the subscription (A6), so everything is sent again.
  /// If the site itself is gone, the outbox finds out and marks it. One the
  /// server lists in [deleted] is where the person deleted their data: the
  /// phone forgets it, sending nothing back.
  Future<void> _lostSites(Set<String> listed, Set<String> deleted) async {
    final known = await _db.select(_db.siteSubscriptions).get();
    for (final s in known) {
      if (listed.contains(s.siteSlug) || s.serverId == null) continue;
      if (_campaigns.value.onSite(s.siteSlug).isEmpty) continue;
      if (await _outbox.hasPendingIn(s.siteSlug)) continue;
      if (deleted.contains(s.siteSlug)) {
        for (final g in _campaigns.value.onSite(s.siteSlug).toList()) {
          await _prayerTimes.forgetForCampaign(g.slug);
        }
        await _campaigns.forgetSite(s.siteSlug);
        continue;
      }
      await (_db.delete(
        _db.siteSubscriptions,
      )..where((r) => r.siteSlug.equals(s.siteSlug))).go();
      await _campaigns.resubscribe(site: s.siteSlug);
      await _prayerTimes.resend(site: s.siteSlug);
    }
  }

  Future<void> _siteGone(String site) =>
      _campaigns.setSiteState(site, CampaignServerState.unavailable);

  /// Everything the server needs to know, queued again for a new account
  /// (A7). Amens still waiting stay as they are: they land on the new one.
  Future<void> _replayAll() async {
    await (_db.delete(_db.outboxEntries)..where(
          (e) => e.kind.isNotInValues([OutboxKind.amen, OutboxKind.collect]),
        ))
        .go();
    await _db.delete(_db.siteSubscriptions).go();
    await _campaigns.resubscribe();
    await _prayerTimes.resend();
  }
}
