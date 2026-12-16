import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import '../nav/form_sheet.dart';

/// Signs the person in with their email: they type the address, then the
/// six-digit code mailed to it. [intro] says what the address is for. Returns
/// whether they signed in.
Future<bool> showEmailSignInSheet(
  BuildContext context, {
  required String intro,
}) async =>
    await showFormSheet<bool>(
      context,
      builder: (_) => _EmailSignInSheet(intro: intro),
    ) ??
    false;

class _EmailSignInSheet extends StatefulWidget {
  const _EmailSignInSheet({required this.intro});

  final String intro;

  @override
  State<_EmailSignInSheet> createState() => _EmailSignInSheetState();
}

class _EmailSignInSheetState extends State<_EmailSignInSheet> {
  static const _codeLength = 6;

  final _email = TextEditingController();
  final _code = TextEditingController();

  /// The address the code went to; null while it is still being typed.
  String? _sentTo;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() request) async {
    final l = AppStrings.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    String? error;
    try {
      await request();
    } on ApiException catch (e, s) {
      error = switch (e.statusCode) {
        null => l.signInOffline,
        400 => l.feedbackInvalidEmail,
        403 => l.emailCodeWrong,
        429 => l.emailCodeTooMany,
        _ => l.signInFailed,
      };
      if (e.isServer || e.statusCode == 409) {
        reportError(e, s, reason: 'email sign-in failed');
      }
    } catch (e, s) {
      error = l.signInFailed;
      reportError(e, s, reason: 'email sign-in failed');
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  Future<void> _send() => _run(() async {
    final email = _email.text.trim();
    await app.requestEmailCode(email);
    _code.clear();
    _sentTo = email;
  });

  Future<void> _confirm() => _run(() async {
    await app.signInWithEmail(_sentTo!, _code.text);
    if (mounted) Navigator.of(context).pop(true);
  });

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final sentTo = _sentTo;
    final error = _error;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xxl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.lg,
          children: [
            Center(child: H2(l.signInWithEmail)),
            HyphenatedText(
              sentTo == null ? widget.intro : l.emailCodeSent(sentTo),
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            if (sentTo == null)
              AppTextField(
                key: const ValueKey('email'),
                label: l.emailAddress,
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                autofocus: true,
                onChanged: (_) => setState(() {}),
              )
            else
              AppTextField(
                key: const ValueKey('code'),
                label: l.emailCodeLabel,
                controller: _code,
                keyboardType: TextInputType.number,
                autofillHints: const [AutofillHints.oneTimeCode],
                autofocus: true,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(_codeLength),
                ],
                onChanged: (_) => setState(() {}),
              ),
            if (error != null)
              Semantics(
                liveRegion: true,
                child: HyphenatedText(
                  error,
                  style: AppTypography.bodySmall.copyWith(
                    color: context.palette.danger,
                  ),
                ),
              ),
            if (sentTo == null)
              ActionButton.fullWidth(
                label: l.emailSendCode,
                color: ActionButtonColor.secondary,
                onPressed: _busy || !_email.text.contains('@') ? null : _send,
              )
            else ...[
              ActionButton.fullWidth(
                label: l.signIn,
                color: ActionButtonColor.secondary,
                onPressed: _busy || _code.text.length < _codeLength
                    ? null
                    : _confirm,
              ),
              TextButton(
                onPressed: _busy
                    ? null
                    : () => setState(() {
                        _sentTo = null;
                        _error = null;
                      }),
                child: Text(l.emailUseAnother),
              ),
            ],
            HyphenatedText(
              l.signInNamedNote,
              style: AppTypography.caption.copyWith(
                color: context.palette.textMuted,
              ),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
