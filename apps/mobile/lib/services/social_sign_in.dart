import 'dart:io' show Platform;

import 'package:google_sign_in/google_sign_in.dart';
import 'package:sign_in_with_apple/sign_in_with_apple.dart';

/// Google's client ids for this build, set with `--dart-define`. The server
/// client id is the web's Google client (`NUXT_SOCIAL_AUTH_GOOGLE_CLIENT_ID`
/// on the server): Google issues the ID token to it, so the server accepts
/// it. iOS also needs its own iOS client id, and its reversed form as a URL
/// scheme (`GOOGLE_REVERSED_CLIENT_ID` in ios/Flutter/*.xcconfig). Android
/// finds its client by the app's package name and signing key.
const String _googleServerClientId = String.fromEnvironment(
  'GOOGLE_SERVER_CLIENT_ID',
);
const String _googleIosClientId = String.fromEnvironment(
  'GOOGLE_IOS_CLIENT_ID',
);

/// A provider's answer to signing in: the ID token for the server, and the
/// name Apple gives the app the first time only.
typedef ProviderSignIn = ({String idToken, String? name});

/// Whether this build can sign in with Google: a server client id is set,
/// and on iOS an iOS client id too.
bool get googleSignInAvailable =>
    _googleServerClientId.isNotEmpty &&
    (!Platform.isIOS || _googleIosClientId.isNotEmpty);

/// Whether this phone can sign in with Apple: on iOS, where it is native. On
/// Android it would need a web flow the app doesn't have.
Future<bool> appleSignInAvailable() async =>
    Platform.isIOS && await SignInWithApple.isAvailable();

bool _googleReady = false;

/// Shows Google's sign-in sheet. Returns null when the person closes it.
Future<ProviderSignIn?> signInWithGoogle() async {
  final google = GoogleSignIn.instance;
  if (!_googleReady) {
    await google.initialize(
      clientId: _googleIosClientId.isEmpty ? null : _googleIosClientId,
      serverClientId: _googleServerClientId,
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
