import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../services/device_reset.dart';
import '../../state/app_state.dart';
import '../../state/identity.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../misc/action_modal.dart';
import '../misc/hyphenated_text.dart';
import '../misc/notice.dart';
import '../misc/platform_link.dart';
import '../forms/checked_field.dart';
import '../forms/form_sheet_body.dart';
import '../forms/sends_form.dart';
import '../inputs/text_field.dart';
import 'change_email_sheet.dart';
import 'email_sign_in_sheet.dart';
import 'sign_in_buttons.dart';

/// The Account page's own part: who the person is signed in as, with their
/// name and address to change, or Google,
/// Apple and email sign-up. Signing in is optional; it keeps the person's
/// campaigns and prayers on every phone and on prayer.tools, and names them
/// to the campaigns they follow, which it says before they choose.
class AccountSection extends StatefulWidget {
  const AccountSection({super.key});

  @override
  State<AccountSection> createState() => _AccountSectionState();
}

class _AccountSectionState extends State<AccountSection>
    with SendsForm<AccountSection> {
  late final _name = TextEditingController(
    text: app.identity.account.value?.name,
  );

  @override
  void initState() {
    super.initState();
    // Another phone or the website may have changed it since; a name the
    // person has started typing meanwhile is theirs to keep.
    final shown = _name.text;
    app.identity.refreshAccount().then((_) {
      final name = app.identity.account.value?.name;
      if (!mounted || name == null || _name.text != shown) return;
      setState(() => _name.text = name);
    });
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _signInWithEmail() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    final signedIn = await showEmailSignInSheet(
      context,
      intro: l.signInIntro,
      askName: true,
    );
    final account = app.identity.account.value;
    if (!signedIn || account == null) return;
    if (mounted) setState(() => _name.text = account.name ?? '');
    showNotice(
      messenger,
      l.signedInAs(account.email),
      kind: NoticeKind.success,
    );
  }

  Future<void> _saveName() async {
    if (!checkForm()) return;
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    final name = _name.text.trim();
    // Already the account's name: nothing to send.
    if (name == app.identity.account.value?.name) {
      showNotice(messenger, l.nameSaved, kind: NoticeKind.success);
      return;
    }
    final saved = await sendForm(
      () => app.identity.rename(name),
      what: 'name change',
    );
    if (saved) showNotice(messenger, l.nameSaved, kind: NoticeKind.success);
  }

  Future<void> _changeEmail() async {
    final messenger = ScaffoldMessenger.of(context);
    final l = AppStrings.of(context);
    final changed = await showChangeEmailSheet(context);
    final account = app.identity.account.value;
    if (!changed || account == null) return;
    showNotice(
      messenger,
      l.emailChanged(account.email),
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
    setState(() => busy = true);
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
      if (mounted) setState(() => busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ValueListenableBuilder<SignedInAccount?>(
      valueListenable: app.identity.account,
      builder: (context, account, _) => Form(
        key: formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: account == null
              ? _signedOut(context, l)
              : _signedIn(context, l, account),
        ),
      ),
    );
  }

  List<Widget> _signedIn(
    BuildContext context,
    AppStrings l,
    SignedInAccount a,
  ) => [
    HyphenatedText(l.signedInAs(a.email), style: AppTypography.bodyMedium),
    CheckedField(
      problem: blankProblem(l, _name.text),
      builder: (errorText) => AppTextField(
        label: requiredLabel(l.feedbackYourName),
        errorText: errorText,
        controller: _name,
        autofillHints: const [AutofillHints.name],
        onChanged: (_) => changed(),
      ),
    ),
    if (error case final message?) FormErrorText(message),
    Wrap(
      spacing: AppSpacing.md,
      runSpacing: AppSpacing.md,
      children: [
        ActionButton(
          label: l.save,
          color: ActionButtonColor.secondary,
          onPressed: busy ? null : _saveName,
        ),
        // A platform admin's address changes in the admin app, so theirs
        // opens its account page in the browser.
        ActionButton.iconLabel(
          label: l.changeEmail,
          icon: Icon(a.canChangeEmail ? Icons.mail_outline : Icons.open_in_new),
          color: ActionButtonColor.white,
          isOutlined: true,
          onPressed: busy
              ? null
              : a.canChangeEmail
              ? _changeEmail
              : () =>
                    openPlatformLink(context, (links) => links.adminAccountUrl),
        ),
      ],
    ),
    if (!a.canChangeEmail)
      HyphenatedText(
        l.accountEmailInAdmin,
        style: AppTypography.caption.copyWith(color: context.palette.textMuted),
      ),
    Align(
      alignment: AlignmentDirectional.centerStart,
      child: ActionButton.iconLabel(
        label: l.signOut,
        icon: const Icon(Icons.logout),
        color: ActionButtonColor.white,
        isOutlined: true,
        onPressed: busy ? null : () => _signOut(a),
      ),
    ),
  ];

  List<Widget> _signedOut(BuildContext context, AppStrings l) => [
    HyphenatedText(l.signInIntro, style: AppTypography.bodyMedium),
    const SignInButtons(),
    SignInButton(
      label: l.signUpWithEmail,
      icon: Icons.mail_outline,
      onPressed: busy ? null : _signInWithEmail,
    ),
    HyphenatedText(
      l.signInNamedNote,
      style: AppTypography.caption.copyWith(color: context.palette.textMuted),
    ),
  ];
}
