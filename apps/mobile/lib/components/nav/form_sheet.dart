import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';

/// Closes the sheet [context] is in with [result], unless it is closed or
/// closing already: a request can finish just after the person left.
void closeFormSheet<T>(BuildContext context, T result) {
  if (!context.mounted) return;
  if (ModalRoute.of(context)?.isCurrent ?? false) {
    Navigator.of(context).pop(result);
  }
}

/// Opens [builder] as a sheet that rises from the bottom, sized to its
/// content and clear of the notch: the app's sheet for forms (feedback, a
/// prayer time, a report). Returns what the sheet pops with.
///
/// With [dismissible] false, a tap outside, a swipe down and the system's back
/// do nothing, so the sheet needs a button of its own that closes it.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
  bool dismissible = true,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  isDismissible: dismissible,
  enableDrag: dismissible,
  backgroundColor: context.palette.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: (context) => PopScope(
    canPop: dismissible,
    child: Builder(builder: builder),
  ),
);
