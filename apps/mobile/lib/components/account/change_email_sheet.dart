import 'package:flutter/widgets.dart';

import '../../data/api/api_client.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../nav/form_sheet.dart';
import 'email_sign_in_sheet.dart';

/// Moves the account to another address: the new one is typed, then proved
/// with the code mailed to it. When the phone signed in too long ago, the
/// current address is proved first, with a code of its own, so someone who
/// picks up an unlocked phone can't take the account. Returns whether it
/// changed.
Future<bool> showChangeEmailSheet(BuildContext context) async {
  final l = AppStrings.of(context);
  final language = app.language.code.value;
  final current = app.identity.account.value!.email;
  String? pending;
  final changed = await showFormSheet<bool>(
    context,
    builder: (sheetContext) => EmailCodeSheet(
      title: l.changeEmail,
      emailLabel: l.newEmailAddress,
      send: (email) async {
        try {
          await app.identity.requestEmailChange(email, language: language);
        } on ApiException catch (e) {
          if (e.message != 'reauth') rethrow;
          pending = email;
          if (sheetContext.mounted) Navigator.of(sheetContext).pop(false);
        }
      },
      confirm: (email, code, _) =>
          app.identity.confirmEmailChange(email, code, language: language),
    ),
  );
  final email = pending;
  if (email == null || !context.mounted) return changed ?? false;

  final proved = await showFormSheet<bool>(
    context,
    builder: (_) => EmailCodeSheet(
      title: l.changeEmail,
      email: current,
      sentMessage: l.changeEmailConfirmFirst,
      send: app.requestEmailCode,
      confirm: (email, code, _) => app.signInWithEmail(email, code),
    ),
  );
  if (proved != true || !context.mounted) return false;
  return await showFormSheet<bool>(
        context,
        builder: (_) => EmailCodeSheet(
          title: l.changeEmail,
          emailLabel: l.newEmailAddress,
          email: email,
          send: (email) =>
              app.identity.requestEmailChange(email, language: language),
          confirm: (email, code, _) =>
              app.identity.confirmEmailChange(email, code, language: language),
        ),
      ) ??
      false;
}
