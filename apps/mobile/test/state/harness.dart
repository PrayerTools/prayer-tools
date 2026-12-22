import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:mobile_prayer_tools/data/api/api_client.dart';
import 'package:mobile_prayer_tools/data/db/app_database.dart';
import 'package:mobile_prayer_tools/data/repositories.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/state/identity.dart';
import 'package:mobile_prayer_tools/state/outbox.dart';
import 'package:mobile_prayer_tools/state/past_campaigns.dart';
import 'package:mobile_prayer_tools/state/prayer_language.dart';
import 'package:mobile_prayer_tools/state/prayer_times.dart';
import 'package:mobile_prayer_tools/state/run_notices.dart';
import 'package:mobile_prayer_tools/state/subscribed_campaigns.dart';
import 'package:mobile_prayer_tools/state/sync.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

/// One call the app made to the fake server.
typedef Call = ({String method, String site, Object? body});

/// A server that records every call and answers as each test scripts it:
/// [answer] returns the response, or throws an [ApiException].
class FakeAccount implements AccountRepository {
  final List<Call> calls = [];

  /// Scripts the next answers by method (`postCommitment`, …). Unscripted
  /// calls succeed with a plausible body.
  final Map<String, List<Object? Function(Call)>> script = {};

  Map<String, dynamic> me = {'subscriptions': <dynamic>[]};
  int _nextId = 0;
  int registrations = 0;

  void answer(String method, Object? Function(Call) reply) =>
      script.putIfAbsent(method, () => []).add(reply);

  void fail(String method, int? status, [String message = 'Bad request']) =>
      answer(method, (_) => throw ApiException(status, message));

  Object? _run(
    String method,
    String site,
    Object? body,
    Object? Function() ok,
  ) {
    final call = (method: method, site: site, body: body);
    calls.add(call);
    final queued = script[method];
    if (queued != null && queued.isNotEmpty) return queued.removeAt(0)(call);
    return ok();
  }

  List<Call> callsOf(String method) => [
    for (final c in calls)
      if (c.method == method) c,
  ];

  @override
  Future<DeviceRegistration> registerDevice(Map<String, dynamic> body) async {
    _run('registerDevice', '', body, () => null);
    registrations++;
    return DeviceRegistration(
      deviceId: 'device-$registrations',
      accountId: 'account-$registrations',
      credential: 'credential-$registrations',
    );
  }

  @override
  Future<void> patchDevice(Map<String, dynamic> body) async =>
      _run('patchDevice', '', body, () => null);

  @override
  Future<void> forgetDevice() async =>
      _run('forgetDevice', '', null, () => null);

  @override
  Future<Map<String, dynamic>> signIn(Map<String, dynamic> body) async => _run(
    'signIn',
    '',
    body,
    () => {
      'intercessor_id': 'account-1',
      'name': 'Ada',
      'email': 'ada@example.com',
    },
  ) as Map<String, dynamic>;

  @override
  Future<void> requestEmailCode(Map<String, dynamic> body) async =>
      _run('requestEmailCode', '', body, () => null);

  @override
  Future<Map<String, dynamic>> confirmEmailCode(
    Map<String, dynamic> body,
  ) async => _run(
    'confirmEmailCode',
    '',
    body,
    () => {
      'intercessor_id': 'account-1',
      'name': null,
      'email': (body['email'] as String).toLowerCase(),
    },
  ) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> notify(
    String site,
    Map<String, dynamic> body,
  ) async => _run(
    'notify',
    site,
    body,
    () => {'ok': true, 'already': false, 'email': body['email']},
  ) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> putSubscription(
    String site,
    Map<String, dynamic> body,
  ) async => _run(
    'putSubscription',
    site,
    body,
    () => {'id': 'sub-7', 'status': 'active'},
  ) as Map<String, dynamic>;

  @override
  Future<void> deleteSubscription(String site) async =>
      _run('deleteSubscription', site, null, () => null);

  @override
  Future<Map<String, dynamic>> postCommitment(
    String site,
    Map<String, dynamic> body,
  ) async => _run(
    'postCommitment',
    site,
    body,
    () => {
      ...body,
      'id': 'server-${_nextId++}',
      'starts_on': '2026-12-07',
      'current_entry': 1,
    },
  ) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> patchCommitment(
    String site,
    String id,
    Map<String, dynamic> body,
  ) async => _run('patchCommitment', site, {
    'id': id,
    ...body,
  }, () => {...body, 'id': id}) as Map<String, dynamic>;

  @override
  Future<void> deleteCommitment(String site, String id) async =>
      _run('deleteCommitment', site, {'id': id}, () => null);

  @override
  Future<void> leaveCampaign(String site, Map<String, dynamic> body) async =>
      _run('leaveCampaign', site, body, () => null);

  @override
  Future<void> amen(String site, Map<String, dynamic> body) async =>
      _run('amen', site, body, () => null);

  @override
  Future<int?> ping(String site, Map<String, dynamic> body) async =>
      _run('ping', site, body, () => 3) as int?;

  @override
  Future<void> collect(Map<String, dynamic> body) async =>
      _run('collect', '', body, () => null);

  /// What `GET /v1/me/history` answers.
  Map<String, dynamic> history = {'sessions': <dynamic>[]};

  @override
  Future<Map<String, dynamic>> myHistory() async =>
      _run('myHistory', '', null, () => history) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> mySubscriptions({
    Map<String, String> held = const {},
  }) async =>
      _run('mySubscriptions', '', held, () => me) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> exportMyData() async =>
      _run('exportMyData', '', null, () => {'sites': <dynamic>[]})
          as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> deletionPreview() async => _run(
    'deletionPreview',
    '',
    null,
    () => {'keeps': null, 'champion_of': <dynamic>[]},
  ) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> deleteAccount() async => _run(
    'deleteAccount',
    '',
    null,
    () => {'ok': true, 'account_deleted': true},
  ) as Map<String, dynamic>;

  @override
  Future<void> report(String site, Map<String, dynamic> body) async =>
      _run('report', site, body, () => null);

  @override
  Future<void> sendContact(String site, Map<String, dynamic> body) async =>
      _run('sendContact', site, body, () => null);

  @override
  Future<void> sendStory(String site, Map<String, dynamic> body) async =>
      _run('sendStory', site, body, () => null);

  @override
  Future<void> sendSignupDetails(
    String site,
    Map<String, dynamic> body,
  ) async => _run('sendSignupDetails', site, body, () => null);

  Map<String, dynamic> _account(Map<String, dynamic> changes) => {
    'name': 'Ada',
    'email': 'ada@example.com',
    'can_edit': true,
    ...changes,
  };

  @override
  Future<Map<String, dynamic>> myAccount() async =>
      _run('myAccount', '', null, () => _account({})) as Map<String, dynamic>;

  @override
  Future<Map<String, dynamic>> updateAccount(Map<String, dynamic> body) async =>
      _run('updateAccount', '', body, () => _account(body))
          as Map<String, dynamic>;

  @override
  Future<void> requestEmailChange(Map<String, dynamic> body) async =>
      _run('requestEmailChange', '', body, () => null);

  @override
  Future<Map<String, dynamic>> confirmEmailChange(
    Map<String, dynamic> body,
  ) async => _run(
    'confirmEmailChange',
    '',
    body,
    () => _account({'email': body['email']}),
  ) as Map<String, dynamic>;

  @override
  Future<String> webLink() async =>
      _run('webLink', '', null, () => 'https://prayer.tools/my/claim/code')
          as String;
}

/// The data layer wired together over an in-memory database and [account].
class Harness {
  Harness._(
    this.db,
    this.account,
    this.identity,
    this.outbox,
    this.language,
    this.campaigns,
    this.prayerTimes,
    this.sync,
    this.past,
    this.runNotices,
  );

  final AppDatabase db;
  final FakeAccount account;
  final IdentityArea identity;
  final Outbox outbox;
  final PrayerLanguage language;
  final SubscribedCampaignsArea campaigns;
  final PrayerTimesArea prayerTimes;
  final SyncArea sync;
  final PastCampaignsArea past;
  final RunNoticesArea runNotices;

  /// Whether onboarding has ended: nothing is sent before (decision D4).
  bool onboarded = true;

  static Future<Harness> create() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final db = AppDatabase(NativeDatabase.memory());
    final account = FakeAccount();
    final identity = IdentityArea(
      account: account,
      deviceInfo: () async => {'platform': 'test'},
    );
    late final Harness harness;
    final outbox = Outbox(
      db: db,
      account: account,
      identity: identity,
      mayRegister: () => harness.onboarded,
    );
    final language = PrayerLanguage();
    await language.load(deviceLanguage: 'en');
    final campaigns = SubscribedCampaignsArea(
      db: db,
      outbox: outbox,
      language: language,
      timezone: () async => 'Europe/Paris',
    );
    final prayerTimes = PrayerTimesArea(
      db: db,
      outbox: outbox,
      campaigns: campaigns,
    );
    final past = PastCampaignsArea();
    final runNotices = RunNoticesArea(account: account, identity: identity);
    final sync = SyncArea(
      db: db,
      account: account,
      identity: identity,
      outbox: outbox,
      campaigns: campaigns,
      prayerTimes: prayerTimes,
      past: past,
      runNotices: runNotices,
    );
    await identity.load();
    await campaigns.load();
    await prayerTimes.load();
    await past.load();
    harness = Harness._(
      db,
      account,
      identity,
      outbox,
      language,
      campaigns,
      prayerTimes,
      sync,
      past,
      runNotices,
    );
    return harness;
  }

  /// Sends everything waiting, ignoring back-off.
  Future<void> send() => outbox.retryNow();

  Future<int> pending() => outbox.pendingCount();

  /// Lets a send the test didn't wait for finish, then closes.
  Future<void> close() async {
    await Future<void>.delayed(Duration.zero);
    await outbox.flush();
    outbox.dispose();
    await db.close();
  }
}

/// A campaign as the campaign list would give it.
Campaign campaign({
  String site = 'pray-paris',
  String slug = '2027',
  String id = 'c-1',
  String startMode = 'date',
  String cadence = 'daily',
  CampaignState state = CampaignState.active,
}) => Campaign(
  siteSlug: site,
  campaignSlug: slug,
  campaignId: id,
  name: 'Pray for Paris',
  siteName: 'Pray for Paris',
  state: state,
  template: CampaignTemplate.other,
  side: false,
  startMode: startMode,
  cadence: cadence,
  languages: const [
    CampaignLanguage(code: 'en', name: 'English'),
    CampaignLanguage(code: 'fr', name: 'Français'),
  ],
);
