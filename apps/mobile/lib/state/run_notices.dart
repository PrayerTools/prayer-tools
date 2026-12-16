import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/repositories.dart';
import '../models/campaign.dart';
import 'identity.dart';

/// The ended campaigns the person asked to hear about when they run again,
/// by campaign key, each with whether they hear by email as well as by push.
/// The server sends both; the phone keeps the list so a campaign's page says
/// they have asked.
class RunNoticesArea {
  RunNoticesArea({
    required this._account,
    required this._identity,
    SharedPreferencesAsync? prefs,
  }) : _prefs = prefs ?? SharedPreferencesAsync();

  final AccountRepository _account;
  final IdentityArea _identity;
  final SharedPreferencesAsync _prefs;

  static const _key = 'run_notices';

  final ValueNotifier<Map<String, bool>> state = ValueNotifier(const {});

  Future<void> load() async {
    final raw = await _prefs.getString(_key);
    state.value = raw == null
        ? const {}
        : (jsonDecode(raw) as Map<String, dynamic>).cast<String, bool>();
  }

  /// Asks for [campaign], at once rather than through the outbox, so the page
  /// can say it worked. By email too when [email], which only a signed-in
  /// account can be, and which agrees to the site's updates: say so first.
  /// Throws an `ApiException` when the server can't be reached or the
  /// campaign's next run is already open (409).
  Future<void> ask(
    Campaign campaign, {
    required String language,
    required bool email,
  }) async {
    await _identity.ensureRegistered();
    final json = await _account.notify(campaign.siteSlug, {
      'campaign': campaign.campaignSlug,
      'language': language,
      'email': email,
    });
    await _store({...state.value, campaign.slug: json['email'] == true});
  }

  /// The server's list (`waiting_to_hear` in `GET /v1/me/subscriptions`),
  /// which replaces this one: answered requests drop out, and those made on
  /// the account's other phones come in.
  Future<void> replace(List<dynamic> waiting) => _store({
    for (final w in waiting.cast<Map<String, dynamic>>())
      campaignKey(w['site'] as String, w['campaign'] as String):
          w['email'] == true,
  });

  Future<void> _store(Map<String, bool> notices) async {
    state.value = Map.unmodifiable(notices);
    await _prefs.setString(_key, jsonEncode(notices));
  }
}
