import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_theme.dart';

/// A dialog with a close button in its top corner, above the content
/// [builder] returns. It follows the theme: white in light mode, the dark
/// surface in dark mode.
///
/// Scrolls when large accessibility font scales make the content taller than
/// the dialog, and shrink-wraps otherwise.
class ClosableDialog extends StatelessWidget {
  const ClosableDialog({
    super.key,
    required this.builder,
    this.alwaysLight = false,
  });

  /// Builds the content under the close button. Read colours from the
  /// context it is given, which carries the dialog's own palette.
  final List<Widget> Function(BuildContext context) builder;

  /// Keeps the dialog white in dark mode too, drawing its content with the
  /// light palette (keeping any campaign brand), for content that needs a
  /// white ground, such as a QR code to scan.
  final bool alwaysLight;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    if (!alwaysLight || !palette.isDark) return _dialog(context);
    // Dark mode's primary is the app's orange, or a campaign brand lightened
    // for dark backgrounds; put the brand back against white.
    final onWhite = palette.primary == AppPalette.dark.primary
        ? AppPalette.light
        : AppPalette.light.withBrand(palette.primary);
    return Theme(
      data: AppTheme.fromPalette(onWhite),
      child: Builder(builder: _dialog),
    );
  }

  Widget _dialog(BuildContext context) {
    return Dialog(
      backgroundColor: context.palette.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppSpacing.md),
      ),
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Align(
              alignment: AlignmentDirectional.topEnd,
              child: IconButton(
                icon: Icon(Icons.close, color: context.palette.primary),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            ...builder(context),
          ],
        ),
      ),
    );
  }
}
