import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../services/device_reset.dart';
import '../../services/open_external.dart';
import '../../services/social_sign_in.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../misc/action_modal.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import 'email_sign_in_sheet.dart';

/// Settings' Account section: who the person is signed in as, or Google,
/// Apple and email sign-in. Signing in is optional; it keeps the person's campaigns
/// and prayers on every phone and on prayer.tools, and names them to the
/// campaigns they follow, which it says before they choose.
class AccountSection extends StatefulWidget {
  const AccountSection({super.key});

  @override
  State<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<AccountSection> {
  late final Future<bool> _apple = appleSignInAvailable();
  late final Future<bool> _google = googleSignInAvailable();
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

  Future<void> _signInWithEmail() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    final signedIn = await showEmailSignInSheet(context, intro: l.signInIntro);
    final account = app.identity.account.value;
    if (!signedIn || account == null) return;
    showNotice(
      messenger,
      l.signedInAs(account.email),
      kind: NoticeKind.success,
    );
  }

  /// Confirms, then signs out and starts onboarding again (see
  /// [resetDevice]).
  Future<void> _signOut(SignedInAccount account) async {
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final l = AppStrings.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ActionModal(
        message: l.signOutConfirm(account.email),
        // The safe choice trails, as in the remove-campaign confirm.
        actionButtons: [
          ActionButton(
            label: l.signOut,
            onPressed: () => Navigator.of(ctx).pop(true),
            color: ActionButtonColor.secondaryLight,
            isOutlined: true,
          ),
          ActionButton(
            label: l.cancel,
            onPressed: () => Navigator.of(ctx).pop(false),
            color: ActionButtonColor.white,
          ),
        ],
      ),
    );
    if (confirmed != true) return;
    setState(() => _busy = true);
    try {
      await resetDevice(signOut: true);
      router.go('/wizard');
    } on ApiException catch (e, s) {
      if (!e.isNetwork) reportError(e, s, reason: 'sign-out failed');
      showNotice(
        messenger,
        e.isNetwork ? l.signOutOffline : l.signOutFailed,
        kind: e.isNetwork ? NoticeKind.warning : NoticeKind.error,
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ValueListenableBuilder<SignedInAccount?>(
      valueListenable: app.identity.account,
      builder: (context, account, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          HyphenatedText(l.accountSection, style: AppTypography.titleMedium),
          if (account != null)
            _signedIn(context, l, account)
          else
            ..._signInButtons(context, l),
        ],
      ),
    );
  }

  Widget _signedIn(BuildContext context, AppStrings l, SignedInAccount a) =>
      Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.xxs,
        children: [
          if (a.name case final name? when name.isNotEmpty)
            HyphenatedText(name, style: AppTypography.bodyLarge),
          HyphenatedText(
            l.signedInAs(a.email),
            style: AppTypography.bodySmall.copyWith(
              color: context.palette.textMuted,
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          ActionButton.iconLabel(
            label: l.signOut,
            icon: const Icon(Icons.logout),
            color: ActionButtonColor.white,
            isOutlined: true,
            onPressed: _busy ? null : () => _signOut(a),
          ),
        ],
      );

  List<Widget> _signInButtons(BuildContext context, AppStrings l) => [
    HyphenatedText(l.signInIntro, style: AppTypography.bodyMedium),
    FutureBuilder<bool>(
      future: _apple,
      builder: (context, snapshot) => snapshot.data == true
          ? ActionButton.fullWidth(
              label: l.signInWithApple,
              icon: const Icon(Icons.apple),
              color: ActionButtonColor.white,
              isOutlined: true,
              onPressed: _busy ? null : () => _signIn('apple', signInWithApple),
            )
          : const SizedBox.shrink(),
    ),
    FutureBuilder<bool>(
      future: _google,
      builder: (context, snapshot) => snapshot.data == true
          ? ActionButton.fullWidth(
              label: l.signInWithGoogle,
              icon: const Icon(Icons.account_circle_outlined),
              color: ActionButtonColor.white,
              isOutlined: true,
              onPressed: _busy
                  ? null
                  : () => _signIn('google', signInWithGoogle),
            )
          : const SizedBox.shrink(),
    ),
    ActionButton.fullWidth(
      label: l.signInWithEmail,
      icon: const Icon(Icons.mail_outline),
      color: ActionButtonColor.white,
      isOutlined: true,
      onPressed: _busy ? null : _signInWithEmail,
    ),
    HyphenatedText(
      l.signInNamedNote,
      style: AppTypography.caption.copyWith(color: context.palette.textMuted),
    ),
  ];
}
