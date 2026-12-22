import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:package_info_plus/package_info_plus.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../config/server_config.dart';
import '../data/api/api_client.dart';
import '../data/api/api_repositories.dart';
import '../data/db/app_database.dart';
import '../data/db/db_response_cache.dart';
import '../data/repositories.dart';
import '../data/sample/sample_repositories.dart';
import '../models/campaign.dart';
import '../services/campaign_names.dart';
import '../services/device_timezone.dart';
import 'identity.dart';
import 'notifications_setting.dart';
import 'outbox.dart';
import 'past_campaigns.dart';
import 'prayer.dart';
import 'prayer_content.dart';
import 'prayer_language.dart';
import 'prayer_times.dart';
import 'run_notices.dart';
import 'subscribed_campaigns.dart';
import 'sync.dart';

/// Everything the app knows and does, built once at launch. Screens reach it
/// through [app]; each area takes its collaborators in its constructor, so
/// tests build their own.
class AppState {
  AppState._({
    required this.config,
    required this.db,
    required this.campaignRepository,
    required this.contentRepository,
    required this.account,
    required this.identity,
    required this.outbox,
    required this.language,
    required this.campaigns,
    required this.prayerTimes,
    required this.content,
    required this.prayer,
    required this.sync,
    required this.past,
    required this.runNotices,
    required this.notifications,
    required this.onboarded,
  });

  final ServerConfig config;
  final AppDatabase db;
  final CampaignRepository campaignRepository;
  final PrayerContentRepository contentRepository;

  /// The server's `/v1` account calls. Only the areas and [reportCampaign]
  /// use it; screens go through them.
  final AccountRepository account;
  final IdentityArea identity;
  final Outbox outbox;
  final PrayerLanguage language;
  final SubscribedCampaignsArea campaigns;
  final PrayerTimesArea prayerTimes;
  final PrayerContentArea content;
  final PrayerArea prayer;
  final SyncArea sync;
  final PastCampaignsArea past;
  final RunNoticesArea runNotices;

  /// The app's one notifications switch.
  final NotificationsSetting notifications;

  /// Whether onboarding has ended (finished or skipped): until then nothing
  /// is sent and the device doesn't register (decision D4).
  final bool Function() onboarded;

  /// Builds the app's state for [config], and loads what the first frame
  /// needs.
  static Future<AppState> create({
    required ServerConfig config,
    required bool Function() onboarded,
    required String deviceLanguage,
    AppDatabase? db,
    http.Client? httpClient,
  }) async {
    final database = db ?? AppDatabase();
    final language = PrayerLanguage();
    await language.load(deviceLanguage: deviceLanguage);

    final CampaignRepository campaignRepository;
    final PrayerContentRepository contentRepository;
    final AccountRepository account;
    late final IdentityArea identity;
    if (config.isSample) {
      campaignRepository = SampleCampaignRepository();
      contentRepository = SamplePrayerContentRepository();
      account = SampleAccountRepository();
    } else {
      final client = ApiClient(
        config: config,
        httpClient: httpClient ?? http.Client(),
        credentials: _LateCredentials(() => identity),
        cache: DbResponseCache(database),
      );
      campaignRepository = ApiCampaignRepository(client);
      contentRepository = ApiPrayerContentRepository(client);
      account = ApiAccountRepository(client);
    }

    identity = IdentityArea(
      account: account,
      deviceInfo: () async => {
        ...await deviceInfo(language.code.value),
        // Registering again after the server forgot the phone: the new
        // device record gets the push id at once, as nothing else would
        // send it until it changed.
        'push_id': ?await _knownPushId(),
      },
    );
    final outbox = Outbox(
      db: database,
      account: account,
      identity: identity,
      mayRegister: onboarded,
    );
    final campaigns = SubscribedCampaignsArea(
      db: database,
      outbox: outbox,
      language: language,
      timezone: deviceTimezone,
    );
    final prayerTimes = PrayerTimesArea(
      db: database,
      outbox: outbox,
      campaigns: campaigns,
    );
    Campaign? campaignOf(String key) => knownCampaign(key);
    final content = PrayerContentArea(
      repository: contentRepository,
      campaigns: campaigns,
      language: language,
      campaignOf: campaignOf,
    );
    final prayer = PrayerArea(
      db: database,
      outbox: outbox,
      identity: identity,
      account: account,
      content: contentRepository,
      campaignOf: campaignOf,
    );
    final past = PastCampaignsArea();
    final runNotices = RunNoticesArea(account: account, identity: identity);
    final notifications = NotificationsSetting(outbox: outbox);
    final sync = SyncArea(
      db: database,
      account: account,
      identity: identity,
      outbox: outbox,
      campaigns: campaigns,
      prayerTimes: prayerTimes,
      past: past,
      runNotices: runNotices,
    );
    await Future.wait([
      identity.load(),
      campaigns.load(),
      prayerTimes.load(),
      prayer.load(),
      past.load(),
      runNotices.load(),
      notifications.load(),
    ]);
    await prayerTimes.pauseSwitchedOff();
    return AppState._(
      config: config,
      db: database,
      campaignRepository: campaignRepository,
      contentRepository: contentRepository,
      account: account,
      identity: identity,
      outbox: outbox,
      language: language,
      campaigns: campaigns,
      prayerTimes: prayerTimes,
      content: content,
      prayer: prayer,
      sync: sync,
      past: past,
      runNotices: runNotices,
      notifications: notifications,
      onboarded: onboarded,
    );
  }

  /// The app came to the foreground (or just launched): send what's
  /// waiting, pull the server's view, and store the week ahead.
  Future<void> resumed() async {
    await _sendTimezoneIfChanged();
    await outbox.retryNow();
    await sync.pull();
    await prayer.restoreHistory();
    await content.storeAhead();
  }

  static const _sentPushIdKey = 'sent_push_id';

  /// The phone's push id as last sent, if it has one.
  static Future<String?> _knownPushId() async {
    final id = await SharedPreferencesAsync().getString(_sentPushIdKey);
    return id == null || id.isEmpty ? null : id;
  }

  /// Tells the server this phone's push subscription id ([id], null when
  /// there is none), so it can send the campaign thank-yous and champions'
  /// announcements. Sent once per change.
  Future<void> setPushId(String? id) async {
    final prefs = SharedPreferencesAsync();
    if (await prefs.getString(_sentPushIdKey) == (id ?? '')) return;
    await prefs.setString(_sentPushIdKey, id ?? '');
    await outbox.add(deviceQueue, OutboxKind.patchDevice, {
      'body': {'push_id': id},
    });
  }

  static const _sentTimezoneKey = 'sent_timezone';

  /// Tells the server the phone's new time zone after travel or a move, so
  /// the account's app subscriptions take it and each site shows where the
  /// person is now. Prayer times keep the zone they were set in. The zone at the first launch is
  /// the one registration sends.
  Future<void> _sendTimezoneIfChanged() async {
    final prefs = SharedPreferencesAsync();
    final zone = await deviceTimezone();
    final sent = await prefs.getString(_sentTimezoneKey);
    if (sent == zone) return;
    await prefs.setString(_sentTimezoneKey, zone);
    if (sent == null) return;
    await outbox.add(deviceQueue, OutboxKind.patchDevice, {
      'body': {'timezone': zone},
    });
  }

  /// Signs in with Google or Apple (see [IdentityArea.signIn]): sends what's
  /// waiting first, so the server moves everything on this phone into the
  /// account, then pulls the account's campaigns from its other phones.
  Future<SignedInAccount> signIn(
    String provider,
    String idToken, {
    String? name,
  }) => _joinAccount(() => identity.signIn(provider, idToken, name: name));

  /// Has the server mail a sign-in code to [email].
  Future<void> requestEmailCode(String email) =>
      identity.requestEmailCode(email, language: language.code.value);

  /// Signs in with the code mailed to [email], as [signIn] does.
  Future<SignedInAccount> signInWithEmail(
    String email,
    String code, {
    String? name,
  }) => _joinAccount(() => identity.signInWithEmail(email, code, name: name));

  Future<SignedInAccount> _joinAccount(
    Future<SignedInAccount> Function() signIn,
  ) async {
    await outbox.retryNow();
    final account = await signIn();
    await sync.pull();
    await prayer.restoreHistory();
    // After the pull, so the times kept are on the phone to show and change.
    combinedTimes.value = identity.takeCombinedTimes();
    return account;
  }

  /// Personal-start campaigns where the last sign-in kept one of two prayer
  /// times. The app shell tells the person once and clears it; missed, it is
  /// gone, as the server keeps nothing to tell later.
  final ValueNotifier<List<CombinedTime>> combinedTimes = ValueNotifier(
    const [],
  );

  /// Signs out: sends what's waiting, has the server forget this phone's
  /// credential, then clears the phone (see [reset]). Everything stays on
  /// the account for the next sign-in, so nothing is copied to a new
  /// anonymous account. Throws an [ApiException] and changes nothing when
  /// something can't be sent, so nothing waiting is lost.
  Future<void> signOut() async {
    await outbox.retryNow();
    if (await outbox.pendingCount() > 0) {
      throw const ApiException(null, 'Changes still waiting to be sent');
    }
    try {
      await account.forgetDevice();
    } on ApiException catch (e) {
      // The server had already forgotten it.
      if (e.statusCode != 401) rethrow;
    }
    await reset();
  }

  /// Whether deleting the account would keep it, and why: null when it
  /// would go, else `team` (a champion, of [AccountDeletion.championOf]),
  /// `operator` or `admin_sign_in`. Null before the phone has an account.
  Future<AccountDeletion> deletionPreview() async {
    if (identity.state.value is! Registered) return const AccountDeletion();
    final body = await account.deletionPreview();
    return AccountDeletion(
      keeps: body['keeps'] as String?,
      championOf: [
        for (final n in body['champion_of'] as List<dynamic>? ?? const [])
          n as String,
      ],
    );
  }

  /// Deletes the account's prayer data everywhere and the account itself
  /// unless it is still in use, then clears the phone (see [reset]). Returns
  /// why the account stays, or null when it went. Throws an [ApiException]
  /// and changes nothing on the phone when the server can't be reached.
  Future<String?> deleteAccount() async {
    String? kept;
    if (identity.state.value is Registered) {
      final body = await account.deleteAccount();
      kept = body['account_deleted'] == true
          ? null
          : body['kept_reason'] as String?;
    }
    await reset();
    return kept;
  }

  /// Everything the account holds on the server, across sites, as JSON.
  Future<Map<String, dynamic>> exportMyData() => account.exportMyData();

  /// Reports campaign site [site] to Prayer.Tools operators, at once, with
  /// the address they may reply to: [email], or the signed-in account's.
  /// Throws an [ApiException] when it can't be sent.
  Future<void> reportCampaign(
    String site, {
    required String reason,
    String? details,
    String? email,
  }) async {
    await identity.ensureRegistered();
    await account.report(site, {
      'reason': reason,
      'details': ?details,
      'email': ?email,
    });
  }

  /// Sends the champion of [site] a message, at once. Throws an
  /// [ApiException] when it can't be sent.
  Future<void> contactChampion(String site, Map<String, dynamic> body) async {
    await identity.ensureRegistered();
    await account.sendContact(site, {...body, 'language': language.code.value});
  }

  /// Sends the champion of [site] a story, at once, as [contactChampion]
  /// does a message.
  Future<void> sendStory(String site, Map<String, dynamic> body) async {
    await identity.ensureRegistered();
    await account.sendStory(site, {...body, 'language': language.code.value});
  }

  /// What a signed-in person answered and agreed to when signing up to the
  /// campaign [campaignKey], sent through the outbox after the sign-up
  /// itself.
  Future<void> sendSignupDetails(
    String campaignKey,
    Map<String, dynamic> details,
  ) async {
    final (site, campaign) = parseCampaignKey(campaignKey)!;
    await outbox.add(site, OutboxKind.signupDetails, {
      'body': {
        ...details,
        'campaign': campaign,
        'language': content.languageFor(campaignKey),
      },
    });
  }

  /// Onboarding just ended: register and send what was queued during it.
  Future<void> onboardingEnded() => outbox.flush();

  /// Records an analytics event (`app_open`, `language_switched`,
  /// `campaign_shared`). Queued until the device is registered.
  Future<void> track(String event, {String? site}) =>
      outbox.add(deviceQueue, OutboxKind.collect, {
        'body': {
          'event_type': event,
          'language': language.code.value,
          'site': ?site,
        },
      });

  /// Forgets everything on the device: the Debug screen's reset, and a
  /// change of server.
  Future<void> reset() async {
    await db.clearAll();
    await identity.forget();
    await SharedPreferencesAsync().clear();
    await Future.wait([
      campaigns.load(),
      prayerTimes.load(),
      prayer.load(),
      past.load(),
      runNotices.load(),
      notifications.load(),
    ]);
  }
}

/// What deleting the account would keep (see [AppState.deletionPreview]).
class AccountDeletion {
  const AccountDeletion({this.keeps, this.championOf = const []});

  final String? keeps;
  final List<String> championOf;
}

/// The app's state, built in `main`.
late AppState app;

/// The app and device, as the server is told at registration and the
/// feedback board with each submission.
Future<Map<String, dynamic>> deviceInfo(String language) async {
  final info = await PackageInfo.fromPlatform();
  return {
    'platform': Platform.operatingSystem,
    'app_version': '${info.version}+${info.buildNumber}',
    'timezone': await deviceTimezone(),
    'language': language,
  };
}

/// The identity's credential, read when a request is made: the client is
/// built before the identity that needs it.
class _LateCredentials implements CredentialSource {
  _LateCredentials(this._identity);

  final IdentityArea Function() _identity;

  @override
  String? get credential => _identity().credential;
}

/// Shared by the reset paths so a server change also clears the override's
/// stale data.
Future<void> switchServer(String? baseHost) async {
  await app.reset();
  await saveServerOverride(baseHost);
}
