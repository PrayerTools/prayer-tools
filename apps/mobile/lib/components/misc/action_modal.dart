import 'package:mobile_prayer_tools/components/buttons/action_button.dart';
import 'package:mobile_prayer_tools/components/buttons/button_bar_wrap.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import 'hyphenated_text.dart';

class ActionModal extends StatelessWidget {
  const ActionModal({
    super.key,
    required this.message,
    required this.actionButtons,
    this.footer,
  }) : assert(
         actionButtons.length == 2,
         'ActionModal lays out exactly two buttons (leading + trailing).',
       );

  final String message;
  final List<ActionButton> actionButtons;

  /// Shown under the buttons — e.g. a countdown bar.
  final Widget? footer;

  @override
  Widget build(BuildContext context) {
    // A plain Dialog rather than AlertDialog: AlertDialog wraps its content in
    // IntrinsicWidth, which both hugs the message width (so a wide button row
    // overflows) and breaks ButtonBar's LayoutBuilder. A Dialog gives the
    // child bounded width, so the button bar can measure it and lay the buttons
    // out side by side — or stacked full width when a longer (e.g. translated)
    // label wouldn't fit.
    return Dialog(
      backgroundColor: context.palette.secondary,
      constraints: const BoxConstraints(minWidth: 280, maxWidth: 400),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: SingleChildScrollView(
        // Scrolls when large accessibility font scales make the content
        // taller than the dialog; shrink-wraps otherwise.
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.xxxl,
          vertical: AppSpacing.xxl,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HyphenatedText(
              message,
              style: AppTypography.bodyLarge.copyWith(
                color: context.palette.onSecondary,
                fontWeight: FontWeight.w500,
              ),
              textAlign: TextAlign.center,
            ),
            const SizedBox(height: AppSpacing.xxl),
            ButtonBarWrap(
              leading: actionButtons.first,
              trailing: actionButtons.last,
            ),
            if (footer != null) ...[
              const SizedBox(height: AppSpacing.xl),
              footer!,
            ],
          ],
        ),
      ),
    );
  }
}
