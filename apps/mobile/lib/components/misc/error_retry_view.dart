import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../buttons/action_button.dart';
import 'hyphenated_text.dart';

/// A failed load: what went wrong and a Retry button.
class ErrorRetryView extends StatelessWidget {
  const ErrorRetryView({
    super.key,
    required this.message,
    required this.onRetry,
  });

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.lg,
        children: [
          HyphenatedText(message, textAlign: TextAlign.center),
          ActionButton(label: AppStrings.of(context).retry, onPressed: onRetry),
        ],
      ),
    );
  }
}
