import 'dart:async';

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../services/code_cooldown.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../../strings/composed_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../forms/checked_field.dart';
import '../forms/form_sheet_body.dart';
import '../forms/sends_form.dart';
import '../inputs/text_field.dart';
import '../misc/hyphenated_text.dart';
import '../nav/form_sheet.dart';

/// Signs the person in with their email: they type the address, then the
/// six-digit code mailed to it. [intro] says what the address is for.
/// [askName] asks for a name too, kept for an account that has none. Given
/// [email] (and [name]), typed already, the code is sent at once. Returns
/// whether they signed in.
Future<bool> showEmailSignInSheet(
  BuildContext context, {
  required String intro,
  bool askName = false,
  String? email,
  String? name,
}) async {
  final l = AppStrings.of(context);
  return await showEmailCodeSheet(
        context,
        builder: (_) => EmailCodeSheet(
          title: askName ? l.signUpWithEmail : l.signInWithEmail,
          intro: intro,
          note: l.signInNamedNote,
          askName: askName,
          email: email,
          send: app.requestEmailCode,
          // A name left blank where the sheet was opened from is no name:
          // the one typed in the sheet counts then.
          confirm: (email, code, typedName) => app.signInWithEmail(
            email,
            code,
            name: (name ?? '').isNotEmpty ? name : typedName,
          ),
        ),
      ) ??
      false;
}

/// Opens an [EmailCodeSheet]. Only its own buttons close it: losing it to a
/// stray tap would mean asking for another code.
Future<bool?> showEmailCodeSheet(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showFormSheet<bool>(context, dismissible: false, builder: builder);

/// A sheet that proves an address: it is typed, or given as [email], [send]
/// mails it a six-digit code, and [confirm] takes the code. Pops with true
/// once [confirm] succeeds, or false on Cancel. Open it with
/// [showEmailCodeSheet].
class EmailCodeSheet extends StatefulWidget {
  const EmailCodeSheet({
    super.key,
    required this.title,
    required this.send,
    required this.confirm,
    this.intro,
    this.sentMessage,
    this.emailLabel,
    this.note,
    this.askName = false,
    this.email,
    this.cooldown,
  });

  final String title;
  final String? intro;

  /// What to say once the code has gone to an address.
  final String Function(String email)? sentMessage;
  final String? emailLabel;
  final String? note;
  final bool askName;
  final String? email;
  final Future<void> Function(String email) send;
  final Future<void> Function(String email, String code, String? name) confirm;

  /// When another code may be asked for; the app's own unless given.
  final CodeCooldown? cooldown;

  @override
  State<EmailCodeSheet> createState() => _EmailCodeSheetState();
}

class _EmailCodeSheetState extends State<EmailCodeSheet>
    with SendsForm<EmailCodeSheet> {
  static const _codeLength = 6;

  late final _email = TextEditingController(text: widget.email);
  final _name = TextEditingController();
  final _code = TextEditingController();

  /// The address the code went to; null while it is still being typed.
  String? _sentTo;

  late final _cooldown = widget.cooldown ?? app.identity.codeCooldown;

  /// Redraws the countdown each second while there is one.
  Timer? _tick;

  @override
  void initState() {
    super.initState();
    if (widget.email != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _send();
      });
    }
  }

  @override
  void dispose() {
    _tick?.cancel();
    _email.dispose();
    _name.dispose();
    _code.dispose();
    super.dispose();
  }

  Future<bool> _run(Future<void> Function() request) {
    final l = AppStrings.of(context);
    return sendForm(
      request,
      what: 'email code',
      messageOf: (e) {
        if (e.isServer || e.statusCode == 409) {
          reportError(e, null, reason: 'email code refused');
        }
        return _messageOf(e, l);
      },
    );
  }

  String _messageOf(ApiException e, AppStrings l) => switch (e.statusCode) {
    null => l.signInOffline,
    400 => l.feedbackInvalidEmail,
    403 => l.emailCodeWrong,
    429 => l.tooManyCodes(e.retryAfter),
    _ => l.signInFailed,
  };

  /// Mails a code to the typed address. One sent moments ago still works, so
  /// during the cooldown this goes straight to typing it.
  Future<void> _send() async {
    final email = _email.text.trim();
    if (_cooldown.left(email) > Duration.zero) {
      setState(() {
        _sentTo = email;
        error = null;
      });
    } else {
      await _run(() async {
        await widget.send(email);
        _code.clear();
        _sentTo = email;
      });
    }
    if (mounted) _countDown();
  }

  void _countDown() {
    _tick?.cancel();
    if (_cooldown.left(_email.text) == Duration.zero) return;
    _tick = Timer.periodic(const Duration(seconds: 1), (tick) {
      if (_cooldown.left(_email.text) == Duration.zero) tick.cancel();
      setState(() {});
    });
  }

  Future<void> _confirm() async {
    final name = _name.text.trim();
    final done = await _run(
      () => widget.confirm(_sentTo!, _code.text, name.isEmpty ? null : name),
    );
    if (done && mounted) closeFormSheet(context, true);
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final sentTo = _sentTo;
    final wait = sentTo == null ? Duration.zero : _cooldown.left(sentTo);
    final text = sentTo == null
        ? widget.intro
        : widget.sentMessage?.call(sentTo) ?? l.emailCodeSent(sentTo);
    return FormSheetBody(
      formKey: formKey,
      title: widget.title,
      children: [
        if (text != null)
          HyphenatedText(
            text,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
        if (sentTo == null) ...[
          if (widget.askName)
            AppTextField(
              label: l.firstNameOptional,
              controller: _name,
              autofillHints: const [AutofillHints.name],
            ),
          CheckedField(
            key: const ValueKey('email'),
            problem: emailProblem(l, _email.text),
            builder: (errorText) => AppTextField(
              errorText: errorText,
              label: requiredLabel(widget.emailLabel ?? l.emailAddress),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autofillHints: const [AutofillHints.email],
              autofocus: !widget.askName && widget.email == null,
              onChanged: (_) => changed(),
            ),
          ),
        ] else
          CheckedField(
            key: const ValueKey('code'),
            problem: _code.text.isEmpty
                ? l.questionRequired
                : _code.text.length < _codeLength
                ? l.emailCodeWrong
                : null,
            builder: (errorText) => AppTextField(
              errorText: errorText,
              label: requiredLabel(l.emailCodeLabel),
              controller: _code,
              keyboardType: TextInputType.number,
              autofillHints: const [AutofillHints.oneTimeCode],
              autofocus: true,
              inputFormatters: [
                FilteringTextInputFormatter.digitsOnly,
                LengthLimitingTextInputFormatter(_codeLength),
              ],
              onChanged: (_) => changed(),
            ),
          ),
        if (error case final message?) FormErrorText(message),
        if (sentTo == null)
          ActionButton.fullWidth(
            label: l.emailSendCode,
            color: ActionButtonColor.secondary,
            onPressed: busy
                ? null
                : () {
                    if (checkForm()) _send();
                  },
          )
        else ...[
          ActionButton.fullWidth(
            label: l.continueLabel,
            color: ActionButtonColor.secondary,
            onPressed: busy
                ? null
                : () {
                    if (checkForm()) _confirm();
                  },
          ),
          TextButton(
            onPressed: busy || wait > Duration.zero ? null : _send,
            child: Text(
              wait > Duration.zero
                  ? l.emailResendCodeIn(_clock(wait))
                  : l.emailResendCode,
            ),
          ),
          TextButton(
            onPressed: busy
                ? null
                : () => setState(() {
                    _sentTo = null;
                    _code.clear();
                    error = null;
                  }),
            child: Text(l.emailUseAnother),
          ),
        ],
        TextButton(
          onPressed: () => closeFormSheet(context, false),
          child: Text(l.cancel),
        ),
        if (widget.note case final note?)
          HyphenatedText(
            note,
            style: AppTypography.caption.copyWith(
              color: context.palette.textMuted,
            ),
            textAlign: TextAlign.center,
          ),
      ],
    );
  }
}

/// [left] as a countdown shows it: "0:30".
String _clock(Duration left) {
  final seconds = (left.inMilliseconds / 1000).ceil();
  return '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';
}
