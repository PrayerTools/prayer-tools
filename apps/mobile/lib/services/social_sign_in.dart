import 'dart:convert';
import 'dart:io' show Platform;

import 'package:flutter/services.dart' show rootBundle;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Google's client ids, from `assets/config/google.json` (git-ignored; copy
/// `google.example.json` beside it). Flutter bundles it with every build, so
/// `flutter run` and release builds need nothing extra. `serverClientId` is
/// the web's Google client (`NUXT_SOCIAL_AUTH_GOOGLE_CLIENT_ID` on the
/// server): Google issues the ID token to it, so the server accepts it. iOS
/// also needs its own `iosClientId`, and its reversed form as a URL scheme
/// (`GOOGLE_REVERSED_CLIENT_ID` in the git-ignored ios/Flutter/Google.xcconfig).
/// Android finds its client by the app's package name and signing key.
typedef _GoogleConfig = ({String server, String ios});

const _googleConfigAsset = 'assets/config/google.json';

// Top-level, so read once, on first use.
final Future<_GoogleConfig> _googleConfig = _loadGoogleConfig();

Future<_GoogleConfig> _loadGoogleConfig() async {
  try {
    final json =
        jsonDecode(await rootBundle.loadString(_googleConfigAsset))
            as Map<String, dynamic>;
    String read(String key) => (json[key] as String? ?? '').trim();
    return (server: read('serverClientId'), ios: read('iosClientId'));
  } catch (_) {
    // No config file in this build (or an unreadable one): no Google.
    return (server: '', ios: '');
  }
}

/// A provider's answer to signing in: the ID token for the server, and the
/// name Apple gives the app the first time only.
typedef ProviderSignIn = ({String idToken, String? name});

/// Whether this build can sign in with Google: a server client id is set,
/// and on iOS an iOS client id too.
Future<bool> googleSignInAvailable() async {
  final c = await _googleConfig;
  return c.server.isNotEmpty && (!Platform.isIOS || c.ios.isNotEmpty);
}

/// Whether this phone can sign in with Apple: on iOS, where it is native. On
/// Android it would need a web flow the app doesn't have.
Future<bool> appleSignInAvailable() async =>
    Platform.isIOS && await SignInWithApple.isAvailable();

bool _googleReady = false;

/// Shows Google's sign-in sheet. Returns null when the person closes it.
Future<ProviderSignIn?> signInWithGoogle() async {
  final google = GoogleSignIn.instance;
  if (!_googleReady) {
    final c = await _googleConfig;
    await google.initialize(
      clientId: c.ios.isEmpty ? null : c.ios,
      serverClientId: c.server,
    );
    _googleReady = true;
  }
  try {
    final account = await google.authenticate();
    final token = account.authentication.idToken;
    return token == null ? null : (idToken: token, name: account.displayName);
  } on GoogleSignInException catch (e) {
    if (e.code == GoogleSignInExceptionCode.canceled) return null;
    rethrow;
  }
}

/// Forgets the Google account chosen last, so the next sign-in asks which
/// one. Apple keeps no such choice on the phone.
Future<void> signOutOfProviders() async {
  if (!_googleReady) return;
  try {
    await GoogleSignIn.instance.signOut();
  } catch (_) {
    // Nothing to forget.
  }
}

/// Shows Apple's sign-in sheet. Returns null when the person closes it.
Future<ProviderSignIn?> signInWithApple() async {
  try {
    final credential = await SignInWithApple.getAppleIDCredential(
      scopes: [
        AppleIDAuthorizationScopes.email,
        AppleIDAuthorizationScopes.fullName,
      ],
    );
    final token = credential.identityToken;
    return token == null ? null : (idToken: token, name: credential.givenName);
  } on SignInWithAppleAuthorizationException catch (e) {
    if (e.code == AuthorizationErrorCode.canceled) return null;
    rethrow;
  }
}
