import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../services/open_external.dart';
import '../../services/social_sign_in.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../misc/notice.dart';

/// One-tap sign-in with Apple and Google, each where this build has it. Says
/// why when one fails, then calls [onSignedIn] when it worked.
/// [signUp] words them for someone new ("Sign up with Apple").
class SignInButtons extends StatefulWidget {
  const SignInButtons({super.key, this.signUp = false, this.onSignedIn});

  final bool signUp;
  final VoidCallback? onSignedIn;

  @override
  State<SignInButtons> createState() => _SignInButtonsState();
}

class _SignInButtonsState extends State<SignInButtons> {
  late final Future<(bool, bool)> _available = (
    appleSignInAvailable(),
    googleSignInAvailable(),
  ).wait;
  bool _busy = false;

  Future<void> _signIn(
    String provider,
    Future<ProviderSignIn?> Function() sheet,
  ) async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    setState(() => _busy = true);
    try {
      final result = await sheet();
      if (result == null) return;
      final account = await app.signIn(
        provider,
        result.idToken,
        name: result.name,
      );
      showNotice(
        messenger,
        l.signedInAs(account.email),
        kind: NoticeKind.success,
      );
      widget.onSignedIn?.call();
    } on ApiException catch (e, s) {
      if (e.message == 'confirm_on_web') {
        // An account with admin access: the website confirms this login by
        // email and links it, after which signing in here works.
        final website = app.config.platform('/my').toString();
        showNotice(
          messenger,
          l.signInConfirmOnWeb,
          kind: NoticeKind.warning,
          duration: const Duration(seconds: 12),
          actionLabel: l.openWebsite,
          onAction: () => openExternal(website),
        );
        return;
      }
      if (!e.isNetwork) reportError(e, s, reason: 'sign-in refused');
      showNotice(
        messenger,
        e.isNetwork ? l.signInOffline : l.signInFailed,
        kind: e.isNetwork ? NoticeKind.warning : NoticeKind.error,
      );
    } catch (e, s) {
      reportError(e, s, reason: 'sign-in failed');
      showNotice(messenger, l.signInFailed, kind: NoticeKind.error);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return FutureBuilder<(bool, bool)>(
      future: _available,
      builder: (context, snapshot) {
        final (apple, google) = snapshot.data ?? (false, false);
        if (!apple && !google) return const SizedBox.shrink();
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            if (apple)
              _button(
                widget.signUp ? l.signupWithApple : l.signInWithApple,
                Icons.apple,
                () => _signIn('apple', signInWithApple),
              ),
            if (google)
              _button(
                widget.signUp ? l.signupWithGoogle : l.signInWithGoogle,
                Icons.account_circle_outlined,
                () => _signIn('google', signInWithGoogle),
              ),
          ],
        );
      },
    );
  }

  Widget _button(String label, IconData icon, VoidCallback onPressed) =>
      SignInButton(
        label: label,
        icon: icon,
        onPressed: _busy ? null : onPressed,
      );
}

/// One way to sign in, outlined so it shows on a page and on a sheet alike.
class SignInButton extends StatelessWidget {
  const SignInButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) => OutlinedButton.icon(
    icon: Icon(icon),
    label: Text(label, textAlign: TextAlign.center),
    onPressed: onPressed,
  );
}
