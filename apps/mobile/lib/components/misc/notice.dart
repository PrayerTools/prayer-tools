import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import 'hyphenated_text.dart';

/// What a notice tells the person, which sets its colour: info in the app's
/// dark chrome, success green, warning orange, error red.
enum NoticeKind { info, success, warning, error }

/// Shows a brief notice at the bottom of the screen through [messenger]
/// (taken before any `await`, while the caller's context is still mounted).
/// [actionLabel] with [onAction] adds a button to it.
void showNotice(
  ScaffoldMessengerState messenger,
  String message, {
  NoticeKind kind = NoticeKind.info,
  String? actionLabel,
  VoidCallback? onAction,
  Duration? duration,
}) {
  final p = messenger.context.palette;
  final background = switch (kind) {
    NoticeKind.info => p.chrome,
    NoticeKind.success => p.success,
    NoticeKind.warning => p.warning,
    NoticeKind.error => p.danger,
  };
  final foreground = kind == NoticeKind.info
      ? p.onChrome
      : onColorFor(background);
  messenger.showSnackBar(
    SnackBar(
      backgroundColor: background,
      duration: duration ?? const Duration(seconds: 4),
      content: HyphenatedText(
        message,
        style: AppTypography.bodySmall.copyWith(color: foreground),
      ),
      action: actionLabel == null || onAction == null
          ? null
          : SnackBarAction(
              label: actionLabel,
              textColor: foreground,
              onPressed: onAction,
            ),
    ),
  );
}
