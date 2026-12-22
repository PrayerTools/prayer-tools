import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api/api_client.dart';
import '../data/repositories.dart';
import '../models/campaign.dart' as campaign_model;
import '../services/code_cooldown.dart';

/// Who the app is to the server (decision D4).
sealed class IdentityState {
  const IdentityState();
}

/// No account yet. The app registers when onboarding ends, or before the
/// first request that needs a credential once onboarding has ended.
final class Unregistered extends IdentityState {
  const Unregistered();
}

/// An anonymous account with this install's credential.
final class Registered extends IdentityState {
  const Registered({required this.deviceId, required this.credential});

  final String deviceId;
  final String credential;
}

/// The account the person signed in to with Google, Apple or their email, as
/// the server
/// named it. The phone's credential acts for it.
@immutable
class SignedInAccount {
  const SignedInAccount({
    required this.email,
    this.name,
    this.canChangeEmail = false,
  });

  final String email;
  final String? name;

  /// Whether the address can be changed in the app: the server says no for a
  /// platform admin's, which changes in the admin app.
  final bool canChangeEmail;
}

/// A personal-start campaign where signing in kept one of two prayer times:
/// the account had a different one on the web or another phone, and a person
/// has one there (`combined_times` in the sign-in answer).
@immutable
class CombinedTime {
  const CombinedTime({required this.campaignKey, required this.time});

  /// The campaign (`<site>~<campaign>`).
  final String campaignKey;

  /// The prayer time kept, `HH:MM` in its own time zone.
  final String time;

  static List<CombinedTime> listFrom(Object? json) => [
    for (final c
        in (json as List<dynamic>? ?? const []).cast<Map<String, dynamic>>())
      CombinedTime(
        campaignKey: campaign_model.campaignKey(
          c['site'] as String,
          c['campaign'] as String,
        ),
        time: c['time'] as String,
      ),
  ];
}

/// The device's registration and credential. The credential lives with the
/// app's other local data, so a reinstall starts a new account (decision
/// D14).
class IdentityArea implements CredentialSource {
  IdentityArea({
    required this._account,
    required this._deviceInfo,
    SharedPreferencesAsync? prefs,
  }) : _prefs = prefs ?? SharedPreferencesAsync();

  final AccountRepository _account;
  final Future<Map<String, dynamic>> Function() _deviceInfo;
  final SharedPreferencesAsync _prefs;

  static const _deviceIdKey = 'device_id';
  static const _credentialKey = 'device_credential';
  static const _accountEmailKey = 'account_email';
  static const _accountNameKey = 'account_name';
  static const _canChangeEmailKey = 'account_can_edit';

  final ValueNotifier<IdentityState> state = ValueNotifier(
    const Unregistered(),
  );

  /// The account signed in to, or null while the phone is anonymous.
  final ValueNotifier<SignedInAccount?> account = ValueNotifier(null);

  /// What the last sign-in kept where two prayer times became one, for
  /// [takeCombinedTimes].
  List<CombinedTime> _combinedTimes = const [];

  /// The combined times of the last sign-in, once: told once, then gone.
  List<CombinedTime> takeCombinedTimes() {
    final times = _combinedTimes;
    _combinedTimes = const [];
    return times;
  }

  /// When another emailed code may be asked for. Kept here rather than in the
  /// sheet that asks, so closing the sheet doesn't reset it.
  final codeCooldown = CodeCooldown();

  Future<Registered>? _registering;

  @override
  String? get credential => switch (state.value) {
    Registered(:final credential) => credential,
    Unregistered() => null,
  };

  Future<void> load() async {
    final deviceId = await _prefs.getString(_deviceIdKey);
    final credential = await _prefs.getString(_credentialKey);
    state.value = deviceId != null && credential != null
        ? Registered(deviceId: deviceId, credential: credential)
        : const Unregistered();
    final email = await _prefs.getString(_accountEmailKey);
    account.value = email == null
        ? null
        : SignedInAccount(
            email: email,
            name: await _prefs.getString(_accountNameKey),
            canChangeEmail: await _prefs.getBool(_canChangeEmailKey) ?? false,
          );
  }

  /// Signs in with [provider]'s (`google` or `apple`) [idToken], registering
  /// first when the phone hasn't yet. The server moves this phone's account
  /// into the person's, so everything waiting for the server must have been
  /// sent first (see `AppState.signIn`). Apple gives the person's [name] to
  /// the app only the first time. Throws an [ApiException] when the server
  /// refuses the token or can't be reached.
  Future<SignedInAccount> signIn(
    String provider,
    String idToken, {
    String? name,
  }) async {
    await ensureRegistered();
    final json = await _account.signIn({
      'provider': provider,
      'id_token': idToken,
      if (name != null && name.isNotEmpty) 'name': name,
    });
    _combinedTimes = CombinedTime.listFrom(json['combined_times']);
    return _signedIn(json);
  }

  /// Has the server mail a six-digit code to [email], for [signInWithEmail].
  Future<void> requestEmailCode(
    String email, {
    required String language,
  }) async {
    await ensureRegistered();
    await _account.requestEmailCode({'email': email, 'language': language});
    codeCooldown.sent(email);
  }

  /// Signs in with the [code] mailed to [email], as [signIn] does with a
  /// provider's token. [name] is kept for an account that has none. Throws an
  /// [ApiException] (403) for a wrong code.
  Future<SignedInAccount> signInWithEmail(
    String email,
    String code, {
    String? name,
  }) async {
    final json = await _account.confirmEmailCode({
      'email': email,
      'code': code,
      if (name != null && name.isNotEmpty) 'name': name,
    });
    codeCooldown.clear();
    _combinedTimes = CombinedTime.listFrom(json['combined_times']);
    return _signedIn(json);
  }

  /// Asks the server who the phone is signed in as, and whether that can be
  /// changed here. Keeps what is known when it can't be reached.
  Future<void> refreshAccount() async {
    if (account.value == null) return;
    try {
      final json = await _account.myAccount();
      if (json['email'] != null) await _signedIn(json);
    } catch (_) {
      // Offline, or no server (sample data).
    }
  }

  /// Changes the account's name, which every site then shows.
  Future<void> rename(String name) async =>
      _signedIn(await _account.updateAccount({'name': name}));

  /// Has the server mail a code to the new address [email]. Throws an
  /// [ApiException] with message `reauth` when the phone signed in too long
  /// ago: [signInWithEmail] with the current address comes first.
  Future<void> requestEmailChange(
    String email, {
    required String language,
  }) async {
    await _account.requestEmailChange({'email': email, 'language': language});
    codeCooldown.sent(email);
  }

  /// Moves the account to [email] with the [code] mailed there.
  Future<SignedInAccount> confirmEmailChange(
    String email,
    String code, {
    required String language,
  }) async {
    final json = await _account.confirmEmailChange({
      'email': email,
      'code': code,
      'language': language,
    });
    codeCooldown.clear();
    return _signedIn(json);
  }

  /// A one-time link that opens My prayer in the browser, signed in as this
  /// account.
  Future<String> webLink() => _account.webLink();

  /// Keeps the account the server signed this phone in to.
  Future<SignedInAccount> _signedIn(Map<String, dynamic> json) async {
    final signedIn = SignedInAccount(
      email: json['email'] as String,
      name: json['name'] as String?,
      canChangeEmail: json['can_edit'] == true,
    );
    await _prefs.setBool(_canChangeEmailKey, signedIn.canChangeEmail);
    await _prefs.setString(_accountEmailKey, signedIn.email);
    if (signedIn.name case final n?) {
      await _prefs.setString(_accountNameKey, n);
    } else {
      await _prefs.remove(_accountNameKey);
    }
    account.value = signedIn;
    return signedIn;
  }

  /// The registration, registering first when there isn't one. Concurrent
  /// callers share one request. Throws an [ApiException] when the server
  /// can't be reached.
  Future<Registered> ensureRegistered() {
    final current = state.value;
    if (current is Registered) return Future.value(current);
    return _registering ??= _register().whenComplete(() => _registering = null);
  }

  Future<Registered> _register() async {
    final registration = await _account.registerDevice(await _deviceInfo());
    await _prefs.setString(_deviceIdKey, registration.deviceId);
    await _prefs.setString(_credentialKey, registration.credential);
    final registered = Registered(
      deviceId: registration.deviceId,
      credential: registration.credential,
    );
    state.value = registered;
    return registered;
  }

  /// Drops the credential: the server no longer knows it (a `401`), or the
  /// app is being reset. The next [ensureRegistered] makes a new account.
  Future<void> forget() async {
    await _prefs.remove(_deviceIdKey);
    await _prefs.remove(_credentialKey);
    await _prefs.remove(_accountEmailKey);
    await _prefs.remove(_accountNameKey);
    await _prefs.remove(_canChangeEmailKey);
    codeCooldown.clear();
    state.value = const Unregistered();
    account.value = null;
  }
}
