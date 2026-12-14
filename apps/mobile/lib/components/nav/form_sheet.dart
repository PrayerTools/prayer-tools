import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';

/// Opens [builder] as a sheet that rises from the bottom, sized to its
/// content and clear of the notch: the app's sheet for forms (feedback, a
/// prayer time, a report). Returns what the sheet pops with.
Future<T?> showFormSheet<T>(
  BuildContext context, {
  required WidgetBuilder builder,
}) => showModalBottomSheet<T>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  backgroundColor: context.palette.surface,
  shape: const RoundedRectangleBorder(
    borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
  ),
  builder: builder,
);
