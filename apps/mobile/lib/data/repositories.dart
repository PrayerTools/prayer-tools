import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../models/campaign_form.dart';
import '../models/campaign_stats.dart';
import '../models/coverage.dart';
import '../models/platform_links.dart';

/// Where campaigns come from: the server's `/v1/directory`,
/// `/v1/sites/<slug>` and each campaign's `/v1/sites/<slug>/pages/<campaign>`.
abstract interface class CampaignRepository {
  /// Every campaign the user can browse.
  Future<List<Campaign>> list({required String language});

  /// One campaign's details: its landing and about pages, in [language] when
  /// the site offers it. [slug] is the campaign's key (`<site>~<campaign>`).
  Future<CampaignDetail> detail(String slug, {required String language});

  /// Campaign [slug]'s stats page, in [language] when the site offers it.
  Future<CampaignStats> stats(String slug, {required String language});

  /// The slots of 24/7 campaign [slug], as they are right now: never a
  /// stored copy, since others are choosing too.
  Future<Coverage> coverage(String slug);

  /// The questions the champion of [site] added to the contact form.
  Future<List<FormQuestion>> contactQuestions(
    String site, {
    required String language,
  });

  /// Site [site]'s campaign slugs, and the one its address shows, when any.
  /// Throws an `ApiException` when there is no such site.
  Future<({String? current, List<String> slugs})> siteCampaigns(
    String site, {
    required String language,
  });

  /// Prayer.Tools' own links (`/v1/platform`), from the stored copy when
  /// the server can't be reached.
  Future<PlatformLinks> platform();
}

/// Where each day's prayer content comes from.
abstract interface class PrayerContentRepository {
  /// Day [day]'s prayer for campaign [slug] (`<site>~<campaign>`), as the raw
  /// JSON body. A day stored on the device is read from there, unless
  /// [refresh] asks the server again (decision D8). Throws
  /// `PrayerContentNotFound` when the campaign has no prayer that day.
  Future<String> dayBody({
    required String slug,
    required int day,
    required String language,
    bool refresh = false,
  });

  /// How many people are praying right now on [siteSlug], or null when the
  /// site doesn't show it.
  Future<int?> prayingNow(String siteSlug);
}

/// The device's registration, as `POST /v1/devices` returns it.
class DeviceRegistration {
  const DeviceRegistration({
    required this.deviceId,
    required this.accountId,
    required this.credential,
  });

  final String deviceId;
  final String accountId;
  final String credential;
}

/// Everything the app sends on the person's behalf, through `/v1` with the
/// device credential. The outbox and the areas call these; screens go
/// through them or `AppState`.
abstract interface class AccountRepository {
  /// `POST /v1/devices`: an anonymous account for this install.
  Future<DeviceRegistration> registerDevice(Map<String, dynamic> body);

  /// `PATCH /v1/devices/me`.
  Future<void> patchDevice(Map<String, dynamic> body);

  /// `DELETE /v1/devices/me`: the server forgets this phone's credential
  /// (signing out). The account and everything on it stay.
  Future<void> forgetDevice();

  /// `POST /v1/devices/me/identity`: signs in with a Google or Apple ID
  /// token, moving this phone's account into the person's account. Returns
  /// the account (`intercessor_id`, `name`, `email`).
  Future<Map<String, dynamic>> signIn(Map<String, dynamic> body);

  /// `POST /v1/devices/me/email`: mails a six-digit code to `email`.
  Future<void> requestEmailCode(Map<String, dynamic> body);

  /// `POST /v1/devices/me/email/confirm`: signs in with the emailed code, as
  /// [signIn] does with a provider's token. Returns the account.
  Future<Map<String, dynamic>> confirmEmailCode(Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/notify`: asks to hear when an ended campaign
  /// runs again. Returns whether the account hears by `email` too.
  Future<Map<String, dynamic>> notify(String site, Map<String, dynamic> body);

  /// `PUT /v1/sites/<site>/subscription`: joins the site or updates the
  /// subscription's language and time zone. Returns the subscription.
  Future<Map<String, dynamic>> putSubscription(
    String site,
    Map<String, dynamic> body,
  );

  /// `DELETE /v1/sites/<site>/subscription`.
  Future<void> deleteSubscription(String site);

  /// `POST /v1/sites/<site>/commitments`. Returns the commitment.
  Future<Map<String, dynamic>> postCommitment(
    String site,
    Map<String, dynamic> body,
  );

  /// `PATCH /v1/sites/<site>/commitments/<id>`. Returns the commitment.
  Future<Map<String, dynamic>> patchCommitment(
    String site,
    String id,
    Map<String, dynamic> body,
  );

  /// `DELETE /v1/sites/<site>/commitments/<id>`.
  Future<void> deleteCommitment(String site, String id);

  /// `POST /v1/sites/<site>/leave`: leaves one campaign, keeping its prayer
  /// times on record.
  Future<void> leaveCampaign(String site, Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/amen`.
  Future<void> amen(String site, Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/pings`. Returns how many are praying now.
  Future<int?> ping(String site, Map<String, dynamic> body);

  /// `POST /v1/collect`.
  Future<void> collect(Map<String, dynamic> body);

  /// `GET /v1/me/subscriptions`. [held] names the subscription the phone
  /// holds on each site, by its server id, so the server can say which were
  /// deleted there (`deleted_sites`).
  Future<Map<String, dynamic>> mySubscriptions({
    Map<String, String> held = const {},
  });

  /// `GET /v1/me/history`: the person's finished prayer sessions across
  /// sites, newest first.
  Future<Map<String, dynamic>> myHistory();

  /// `GET /v1/me/export`: everything the account holds, across sites.
  Future<Map<String, dynamic>> exportMyData();

  /// `GET /v1/me/deletion`: whether deleting would keep the account, and
  /// why (`keeps`), with the sites the person is a champion of.
  Future<Map<String, dynamic>> deletionPreview();

  /// `POST /v1/me/delete`: deletes the account's prayer data everywhere,
  /// every phone of the account, then the account unless it is still in
  /// use (`account_deleted`, `kept_reason`).
  Future<Map<String, dynamic>> deleteAccount();

  /// `POST /v1/sites/<site>/report`: tells Prayer.Tools operators that a
  /// site is inappropriate. `reason` is at most 60 characters; `email` is
  /// where they may reply, which a signed-in account's address stands in for.
  Future<void> report(String site, Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/contact`: a message to the champion.
  Future<void> sendContact(String site, Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/story`: a story for the champion.
  Future<void> sendStory(String site, Map<String, dynamic> body);

  /// `POST /v1/sites/<site>/details`: the sign-up form's answers and
  /// consents, for a signed-in account.
  Future<void> sendSignupDetails(String site, Map<String, dynamic> body);

  /// `GET /v1/me/account`: the account, and whether its address can be
  /// changed here (`can_edit`).
  Future<Map<String, dynamic>> myAccount();

  /// `PATCH /v1/me/account`: changes the name. Returns the account.
  Future<Map<String, dynamic>> updateAccount(Map<String, dynamic> body);

  /// `POST /v1/me/account/email`: mails a code to the new address. 403
  /// `reauth` when the phone signed in too long ago.
  Future<void> requestEmailChange(Map<String, dynamic> body);

  /// `POST /v1/me/account/email/confirm`: moves the account to the new
  /// address. Returns the account.
  Future<Map<String, dynamic>> confirmEmailChange(Map<String, dynamic> body);

  /// `POST /v1/me/account/web-link`: a link that opens My prayer in the
  /// browser signed in as this account. It works once, within two minutes.
  Future<String> webLink();
}
