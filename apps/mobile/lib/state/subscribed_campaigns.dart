import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_client.dart';
import '../data/db/app_database.dart';
import '../models/campaign.dart';
import '../services/entry_progress.dart';
import 'outbox.dart';
import 'prayer_language.dart';

export '../data/db/app_database.dart' show CampaignServerState;

/// A campaign the person follows.
@immutable
class SubscribedCampaign {
  const SubscribedCampaign({
    required this.slug,
    required this.siteSlug,
    required this.campaignSlug,
    required this.name,
    required this.followedAt,
    this.campaignId,
    this.imageUrl,
    this.personalStart = false,
    this.language,
    this.serverState = CampaignServerState.open,
    this.progress = EntryProgress.start,
  });

  /// The campaign's key, `<site>~<campaign>`.
  final String slug;
  final String siteSlug;
  final String campaignSlug;
  final String? campaignId;
  final String name;
  final String? imageUrl;

  /// Each person starts the campaign when they join it: it has one prayer
  /// time, and day 1 is the day they joined.
  final bool personalStart;

  /// The language picked for this campaign, or null to follow the app's
  /// prayer language.
  final String? language;

  /// What the server last said about the campaign (decision D19).
  final CampaignServerState serverState;

  /// When the person started following it: day 1 of a personal-start
  /// campaign without a prayer time.
  final DateTime followedAt;

  /// Personal-start campaigns: how far the person has come, by the device's
  /// count and the server's, whichever is further.
  final EntryProgress progress;

  /// Still running for this person: reminders and prayer apply.
  bool get isOpen => serverState == CampaignServerState.open;

  /// The campaign itself has ended: there is a celebration for it.
  bool get hasEnded => serverState == CampaignServerState.ended;

  /// The person unsubscribed from its site, on the web or from an email.
  bool get isUnsubscribed => serverState == CampaignServerState.unsubscribed;

  factory SubscribedCampaign._fromRow(FollowedCampaign row) =>
      SubscribedCampaign(
        slug: row.key,
        siteSlug: row.siteSlug,
        campaignSlug: row.campaignSlug,
        campaignId: row.campaignId,
        name: row.name,
        imageUrl: row.imageUrl,
        personalStart: row.personalStart,
        language: row.language,
        serverState: row.serverState,
        followedAt: row.followedAt,
        progress: EntryProgress(
          done: row.entriesDone,
          advancedOn: row.advancedOn,
        ),
      );
}

/// Every campaign the person follows, oldest first, and the one the Pray tab
/// opens on.
@immutable
class SubscribedCampaigns {
  const SubscribedCampaigns({
    required this.list,
    this.activeSlug,
    this.emails = const {},
  });

  /// In the order they were added, oldest first: the order the home carousel
  /// renders, so a card never moves once it is on screen.
  final List<SubscribedCampaign> list;

  /// The campaign the Pray tab opens on: the last one the user chose to pray
  /// for, by any route. Null falls back to the first.
  final String? activeSlug;

  /// Whether each site's subscription has its emails on, by site slug.
  final Map<String, bool> emails;

  static const empty = SubscribedCampaigns(list: <SubscribedCampaign>[]);

  /// Whether [site] emails the person (once their address is confirmed).
  bool emailOn(String site) => emails[site] ?? false;

  /// The sites of the followed campaigns, in the order first followed.
  List<String> get sites => {for (final g in list) g.siteSlug}.toList();

  /// Whether the person stopped [site] (unsubscribed): its email can't be
  /// turned on until they start it again.
  bool isStopped(String site) => onSite(site).any((g) => g.isUnsubscribed);

  bool get isEmpty => list.isEmpty;
  bool contains(String slug) => list.any((g) => g.slug == slug);

  SubscribedCampaign? bySlug(String slug) {
    for (final g in list) {
      if (g.slug == slug) return g;
    }
    return null;
  }

  /// The campaigns followed on [site].
  Iterable<SubscribedCampaign> onSite(String site) =>
      list.where((g) => g.siteSlug == site);

  /// The active campaign, resolved: the one matching [activeSlug] if it is
  /// still followed, otherwise the first, otherwise null.
  SubscribedCampaign? get active {
    if (list.isEmpty) return null;
    final slug = activeSlug;
    if (slug != null) {
      final match = bySlug(slug);
      if (match != null) return match;
    }
    return list.first;
  }
}

/// The campaigns the person follows (decisions D5, D13, D19). Following a
/// campaign joins its site on the server; leaving the last campaign of a
/// site leaves the site.
class SubscribedCampaignsArea implements OutboxHandler {
  SubscribedCampaignsArea({
    required this._db,
    required this._outbox,
    required this._language,
    required this._timezone,
    SharedPreferencesAsync? prefs,
    DateTime Function()? clock,
  }) : _prefs = prefs ?? SharedPreferencesAsync(),
       _clock = clock ?? DateTime.now {
    _language.code.addListener(_onAppLanguageChanged);
    _outbox.handle([
      OutboxKind.putSubscription,
      OutboxKind.deleteSubscription,
    ], this);
  }

  final AppDatabase _db;
  final Outbox _outbox;
  final PrayerLanguage _language;
  final Future<String> Function() _timezone;
  final SharedPreferencesAsync _prefs;
  final DateTime Function() _clock;

  static const _activeKey = 'active_campaign_key';

  final ValueNotifier<SubscribedCampaigns> state = ValueNotifier(
    SubscribedCampaigns.empty,
  );

  SubscribedCampaigns get value => state.value;

  /// The resolved active campaign: the single most-read thing here.
  SubscribedCampaign? get active => state.value.active;

  Future<void> load() => _reload();

  Future<void> _reload() async {
    final rows = await (_db.select(
      _db.followedCampaigns,
    )..orderBy([(c) => OrderingTerm.asc(c.followedAt)])).get();
    final subs = await _db.select(_db.siteSubscriptions).get();
    state.value = SubscribedCampaigns(
      list: [for (final r in rows) SubscribedCampaign._fromRow(r)],
      activeSlug: await _prefs.getString(_activeKey),
      emails: {for (final s in subs) s.siteSlug: s.email},
    );
  }

  /// The language [g] is prayed in: its own choice, or the app's prayer
  /// language.
  String languageOf(SubscribedCampaign g) => g.language ?? _language.code.value;

  /// Follows [campaign] and makes it active. Returns false when it is
  /// already followed. Callers add its prayer times straight after
  /// (`savePrayerTimes`): a followed campaign always has one.
  Future<bool> follow(Campaign campaign) async {
    if (state.value.contains(campaign.slug)) return false;
    await _db.transaction(() async {
      await _db
          .into(_db.followedCampaigns)
          .insert(
            FollowedCampaignsCompanion.insert(
              key: campaign.slug,
              siteSlug: campaign.siteSlug,
              campaignSlug: campaign.campaignSlug,
              campaignId: Value(campaign.campaignId),
              name: campaign.name,
              imageUrl: Value(campaign.imageUrl),
              personalStart: Value(campaign.personalStart),
              serverState: Value(_stateOf(campaign)),
              followedAt: _clock(),
            ),
          );
      await _queueSubscription(
        campaign.siteSlug,
        campaign.languageOrDefault(_language.code.value),
        resubscribe: true,
      );
      await _reopen(campaign.siteSlug);
    });
    await _prefs.setString(_activeKey, campaign.slug);
    await _reload();
    return true;
  }

  /// Starts [site] again after the person unsubscribed from it elsewhere:
  /// their own choice, so the server may subscribe them again.
  Future<void> rejoin(String site) async {
    final first = state.value.onSite(site).firstOrNull;
    if (first == null) return;
    await _db.transaction(() async {
      await _queueSubscription(site, languageOf(first), resubscribe: true);
      await _reopen(site);
    });
    await _reload();
  }

  /// Forgets [site] on the phone only, sending nothing: the person deleted
  /// their data there (on the web), so the server has nothing left to hear.
  /// Callers forget its campaigns' prayer times first.
  Future<void> forgetSite(String site) async {
    final active = await _prefs.getString(_activeKey);
    await _db.transaction(() async {
      await (_db.delete(
        _db.followedCampaigns,
      )..where((c) => c.siteSlug.equals(site))).go();
      await (_db.delete(
        _db.siteSubscriptions,
      )..where((s) => s.siteSlug.equals(site))).go();
    });
    if (active != null && state.value.bySlug(active)?.siteSlug == site) {
      await _prefs.remove(_activeKey);
    }
    await _reload();
  }

  /// [site]'s campaigns the person had unsubscribed from run again.
  Future<void> _reopen(String site) =>
      (_db.update(_db.followedCampaigns)..where(
            (c) =>
                c.siteSlug.equals(site) &
                c.serverState.equalsValue(CampaignServerState.unsubscribed),
          ))
          .write(
            const FollowedCampaignsCompanion(
              serverState: Value(CampaignServerState.open),
            ),
          );

  /// Follows a campaign the server lists for the person that this phone
  /// doesn't follow: one followed on another phone of the account they
  /// signed in to. The server already has it, so nothing is queued. Its name
  /// and picture are brought up to date by [refreshFrom].
  Future<void> adopt({
    required String siteSlug,
    required String campaignSlug,
    required String name,
    String? campaignId,
    bool personalStart = false,
  }) async {
    final key = '$siteSlug~$campaignSlug';
    if (state.value.contains(key)) return;
    await _db
        .into(_db.followedCampaigns)
        .insert(
          FollowedCampaignsCompanion.insert(
            key: key,
            siteSlug: siteSlug,
            campaignSlug: campaignSlug,
            campaignId: Value(campaignId),
            name: name,
            personalStart: Value(personalStart),
            followedAt: _clock(),
          ),
        );
    await _reload();
  }

  /// Stops following [slug]. Its prayer times go first, through
  /// `PrayerTimesArea.removeForCampaign`; leaving the last campaign of a
  /// site leaves the site on the server.
  ///
  /// With [keepHistory] the campaign is left on the server instead, as the
  /// web's manage page leaves one: its prayer times end there but stay on
  /// record, so it shows among the past campaigns. Its prayer times are then
  /// forgotten on the phone only (`PrayerTimesArea.forgetForCampaign`).
  /// Needs the campaign's server id; returns false, doing nothing, without
  /// it.
  Future<bool> unfollow(String slug, {bool keepHistory = false}) async {
    final g = state.value.bySlug(slug);
    if (g == null) return false;
    final campaignId = g.campaignId;
    if (keepHistory && campaignId == null) return false;
    await _db.transaction(() async {
      if (keepHistory) {
        await _outbox.add(g.siteSlug, OutboxKind.leaveCampaign, {
          'body': {'campaign': campaignId},
        }, subject: slug);
      }
      await (_db.delete(
        _db.followedCampaigns,
      )..where((c) => c.key.equals(slug))).go();
      final others = state.value
          .onSite(g.siteSlug)
          .where((o) => o.slug != slug);
      if (others.isEmpty) {
        await _outbox.add(
          g.siteSlug,
          OutboxKind.deleteSubscription,
          const {},
          subject: g.siteSlug,
        );
      }
    });
    if (await _prefs.getString(_activeKey) == slug) {
      await _prefs.remove(_activeKey);
    }
    await _reload();
    return true;
  }

  Future<void> setActive(String slug) async {
    final current = state.value;
    if (current.activeSlug == slug || !current.contains(slug)) return;
    await _prefs.setString(_activeKey, slug);
    state.value = SubscribedCampaigns(
      list: current.list,
      activeSlug: slug,
      emails: current.emails,
    );
  }

  /// Picks [code] as [slug]'s language, or null to follow the app's.
  Future<void> setLanguage(String slug, String? code) async {
    final g = state.value.bySlug(slug);
    if (g == null || g.language == code) return;
    await _db.transaction(() async {
      await (_db.update(_db.followedCampaigns)
            ..where((c) => c.key.equals(slug)))
          .write(FollowedCampaignsCompanion(language: Value(code)));
      await _queueSubscription(g.siteSlug, code ?? _language.code.value);
    });
    await _reload();
  }

  /// Every followed campaign that follows the app language moves with it.
  void _onAppLanguageChanged() {
    final sites = {
      for (final g in state.value.list)
        if (g.language == null) g.siteSlug,
    };
    for (final site in sites) {
      _queueSubscription(site, _language.code.value);
    }
  }

  /// Tells the server about [site]: joins it, or updates its language and
  /// time zone. Only the person's own choice to follow or start again sends
  /// [resubscribe]; anything else leaves an unsubscribe made on the web as it
  /// is.
  Future<void> _queueSubscription(
    String site,
    String language, {
    bool resubscribe = false,
  }) async => _outbox.add(site, OutboxKind.putSubscription, {
    'body': {
      'language': language,
      'timezone': await _timezone(),
      if (resubscribe) 'resubscribe': true,
    },
  }, subject: site);

  /// Joins every followed site again: the replay after a new account (A7)
  /// or after the server let go of a subscription (A6). Not one they
  /// unsubscribed from.
  Future<void> resubscribe({String? site}) async {
    final sites = {
      for (final g in state.value.list)
        if ((site == null || g.siteSlug == site) &&
            g.serverState != CampaignServerState.unsubscribed)
          g.siteSlug,
    };
    for (final s in sites) {
      final first = state.value.onSite(s).first;
      await _queueSubscription(s, languageOf(first));
    }
  }

  /// Brings each followed campaign's name, photo, id and state up to date
  /// with the latest campaign list.
  Future<void> refreshFrom(List<Campaign> campaigns) async {
    final bySlug = {for (final c in campaigns) c.slug: c};
    var changed = false;
    for (final g in state.value.list) {
      final c = bySlug[g.slug];
      if (c == null) continue;
      final serverState = g.serverState == CampaignServerState.open
          ? _stateOf(c)
          : g.serverState;
      if (c.name == g.name &&
          (c.imageUrl == null || c.imageUrl == g.imageUrl) &&
          c.campaignId == g.campaignId &&
          serverState == g.serverState) {
        continue;
      }
      changed = true;
      await (_db.update(
        _db.followedCampaigns,
      )..where((r) => r.key.equals(g.slug))).write(
        FollowedCampaignsCompanion(
          name: Value(c.name),
          imageUrl: c.imageUrl == null
              ? const Value.absent()
              : Value(c.imageUrl),
          campaignId: Value(c.campaignId),
          serverState: Value(serverState),
        ),
      );
    }
    if (changed) await _reload();
  }

  /// [slug]'s entry [entry] was prayed on [today]: the person moves forward
  /// when it was the one they were on (see [EntryProgress.prayed]).
  Future<void> recordPrayed(
    String slug,
    int entry, {
    required String cadence,
    required int? entries,
  }) async {
    final g = state.value.bySlug(slug);
    if (g == null || !g.personalStart) return;
    await _setProgress(g, g.progress.prayed(entry, cadence, _clock(), entries));
  }

  /// What the server says of how far the person has come in [slug]: kept
  /// when it is further than the device's own count.
  Future<void> mergeProgress(String slug, EntryProgress server) async {
    final g = state.value.bySlug(slug);
    if (g == null || !g.personalStart) return;
    await _setProgress(g, g.progress.furthest(server));
  }

  Future<void> _setProgress(SubscribedCampaign g, EntryProgress next) async {
    if (next == g.progress) return;
    await (_db.update(
      _db.followedCampaigns,
    )..where((c) => c.key.equals(g.slug))).write(
      FollowedCampaignsCompanion(
        entriesDone: Value(next.done),
        advancedOn: Value(next.advancedOn),
      ),
    );
    await _reload();
  }

  /// Records what the server said about [slug] (decision D19).
  Future<void> setServerState(String slug, CampaignServerState value) async {
    await (_db.update(_db.followedCampaigns)..where((c) => c.key.equals(slug)))
        .write(FollowedCampaignsCompanion(serverState: Value(value)));
    await _reload();
  }

  /// Records that [campaign], as its own page was just loaded, has ended, so
  /// Home doesn't still show it running. Nothing for one not followed, or
  /// whose state is already something other than open.
  Future<void> noteEnded(Campaign campaign) async {
    final g = state.value.bySlug(campaign.slug);
    if (g == null || !g.isOpen) return;
    if (_stateOf(campaign) != CampaignServerState.ended) return;
    await setServerState(g.slug, CampaignServerState.ended);
  }

  /// Records what the server said about every campaign on [site], or with
  /// [onlyOpen] about those still running: an ended one stays ended.
  Future<void> setSiteState(
    String site,
    CampaignServerState value, {
    bool onlyOpen = false,
  }) async {
    await (_db.update(_db.followedCampaigns)..where(
          (c) =>
              c.siteSlug.equals(site) &
              (onlyOpen
                  ? c.serverState.equalsValue(CampaignServerState.open)
                  : const Constant(true)),
        ))
        .write(FollowedCampaignsCompanion(serverState: Value(value)));
    await _reload();
  }

  /// Records the campaign's server id, learned from the pull.
  Future<void> setCampaignId(String slug, String id) async {
    await (_db.update(_db.followedCampaigns)..where((c) => c.key.equals(slug)))
        .write(FollowedCampaignsCompanion(campaignId: Value(id)));
  }

  CampaignServerState _stateOf(Campaign c) => c.state == CampaignState.ended
      ? CampaignServerState.ended
      : CampaignServerState.open;

  /// Turns [site]'s emails on or off: its prayer reminders, welcome and
  /// check-ins by email, as on the web. On needs a signed-in account with a
  /// confirmed address; the server refuses it otherwise, and it goes back
  /// off ([rejected]).
  Future<void> setEmail(String site, bool on) async {
    if (state.value.emailOn(site) == on) return;
    await _db.transaction(() async {
      await _writeEmail(site, on);
      await _outbox.add(site, OutboxKind.putSubscription, {
        'body': {'email': on},
      }, subject: site);
    });
    await _reload();
  }

  /// Turns the emails of every followed site on or off, except the ones the
  /// person stopped.
  Future<void> setAllEmails(bool on) async {
    for (final site in state.value.sites) {
      if (!state.value.isStopped(site)) await setEmail(site, on);
    }
  }

  Future<void> _writeEmail(String site, bool on) => _db
      .into(_db.siteSubscriptions)
      .insert(
        SiteSubscriptionsCompanion.insert(siteSlug: site, email: Value(on)),
        onConflict: DoUpdate(
          (_) => SiteSubscriptionsCompanion(email: Value(on)),
        ),
      );

  /// Applies the site's subscription as the server returned it.
  Future<void> applySubscription(String site, Map<String, dynamic> json) async {
    final status = json['status'] as String?;
    await _db
        .into(_db.siteSubscriptions)
        .insertOnConflictUpdate(
          SiteSubscriptionsCompanion.insert(
            siteSlug: site,
            serverId: Value(json['id']?.toString()),
            status: Value(status),
            email: json['email'] is bool
                ? Value(json['email'] as bool)
                : const Value.absent(),
            emailConfirmed: json['email_confirmed'] is bool
                ? Value(json['email_confirmed'] as bool)
                : const Value.absent(),
          ),
        );
    switch (status) {
      case 'completed':
        await setSiteState(site, CampaignServerState.finished);
      case 'unsubscribed':
        await setSiteState(
          site,
          CampaignServerState.unsubscribed,
          onlyOpen: true,
        );
      case 'active' || 'inactive':
        // Started again on the web.
        await _reopen(site);
        await _reload();
      default:
        // The email setting may have changed.
        await _reload();
    }
  }

  @override
  Future<void> delivered(OutboxEntry entry, Object? response) async {
    switch (entry.kind) {
      case OutboxKind.putSubscription when response is Map<String, dynamic>:
        await applySubscription(entry.queue, response);
      case OutboxKind.deleteSubscription:
        await (_db.delete(
          _db.siteSubscriptions,
        )..where((s) => s.siteSlug.equals(entry.queue))).go();
      default:
        break;
    }
  }

  /// A refused subscription change leaves the campaign followed, and the
  /// next pull shows the server's view. A refused email switch goes back at
  /// once.
  @override
  Future<void> rejected(OutboxEntry entry, ApiException error) async {
    if (entry.kind != OutboxKind.putSubscription) return;
    final body = (jsonDecode(entry.payload) as Map<String, dynamic>)['body'];
    if (body is Map<String, dynamic> && body['email'] is bool) {
      await _writeEmail(entry.queue, !(body['email'] as bool));
      await _reload();
    }
  }

  void dispose() => _language.code.removeListener(_onAppLanguageChanged);
}
