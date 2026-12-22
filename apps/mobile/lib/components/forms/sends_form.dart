import 'package:flutter/widgets.dart';

import '../../data/api/api_client.dart';
import '../../services/app_log.dart';
import '../../strings/app_strings.dart';
import 'checked_field.dart';

/// Lets a form send itself: [checkForm] before sending, [busy] while a request
/// runs, and [error], to show in a `FormErrorText`, when either failed.
///
/// Its send button stays on while something is missing, so that pressing it
/// shows what.
mixin SendsForm<T extends StatefulWidget> on State<T> {
  bool busy = false;
  String? error;

  /// For the [Form] around the fields.
  final formKey = GlobalKey<FormState>();

  /// Whether the form can be sent. If not, its [CheckedField]s are marked and
  /// [error] says so.
  bool checkForm() {
    final l = AppStrings.of(context);
    final problem = checkFields(formKey);
    setState(
      () =>
          error = problem == l.questionRequired ? l.requiredQuestions : problem,
    );
    return problem == null;
  }

  /// Redraws after a field changed; what was wrong before may not be now.
  void changed() => setState(() => error = null);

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

/// What is wrong with [text] as the email address a form needs, if anything.
String? emailProblem(AppStrings l, String text) => text.trim().isEmpty
    ? l.questionRequired
    : looksLikeEmail(text)
    ? null
    : l.feedbackInvalidEmail;

/// What is wrong with [text] as an answer a form needs: only being blank.
String? blankProblem(AppStrings l, String text) =>
    text.trim().isEmpty ? l.questionRequired : null;

/// Whether [text] looks like an email address; the server has the last word.
bool looksLikeEmail(String text) =>
    RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(text.trim());
