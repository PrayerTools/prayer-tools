import 'package:flutter/widgets.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../strings/app_strings.dart';

/// Lets a form send itself: [busy] while a request runs, and [error], to show
/// in a `FormErrorText`, when it failed.
mixin SendsForm<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? error;

  /// Runs [request] and returns whether it succeeded. [messageOf] words a
  /// refusal the form knows about; anything else gets the usual wording, and
  /// is reported as [what] unless it is the network or a limit.
  Future<bool> sendForm(
    Future<void> Function() request, {
    required String what,
    String? Function(ApiException e)? messageOf,
  }) async {
    if (busy) return false;
    final l = AppStrings.of(context);
    setState(() {
      busy = true;
      error = null;
    });
    String? message;
    try {
      await request();
    } on ApiException catch (e, s) {
      final known = messageOf?.call(e);
      message =
          known ??
          switch (e.statusCode) {
            null => l.couldNotSendOffline,
            429 => l.feedbackTooMany,
            400 when e.message == 'email' => l.feedbackInvalidEmail,
            400 when e.message == 'required_field' => l.requiredQuestions,
            _ => l.couldNotSend,
          };
      if (known == null && message == l.couldNotSend) {
        reportError(e, s, reason: '$what failed');
      }
    } catch (e, s) {
      message = l.couldNotSend;
      reportError(e, s, reason: '$what failed');
    }
    if (mounted) {
      setState(() {
        busy = false;
        error = message;
      });
    }
    return message == null;
  }
}

/// Whether [text] looks like an email address; the server has the last word.
bool looksLikeEmail(String text) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text.trim());
