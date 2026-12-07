import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';

/// A white dialog with a close button in its top corner, above [children].
///
/// Scrolls when large accessibility font scales make the content taller than
/// the dialog, and shrink-wraps otherwise.
class ClosableDialog extends StatelessWidget {
  const ClosableDialog({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: context.palette.white,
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
            ...children,
          ],
        ),
      ),
    );
  }
}
