import 'package:material_ui/material_ui.dart';

import '../misc/triangle_icon.dart';

/// The app's back button: a small triangle pointing to where the reader came
/// from (left, or right in a right-to-left language).
class BackTriangleButton extends StatelessWidget {
  const BackTriangleButton({super.key, required this.onPressed, this.color});

  final VoidCallback? onPressed;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: TriangleIcon(
        color: color,
        direction: TriangleDirection.start,
        size: 12,
      ),
      tooltip: MaterialLocalizations.of(context).backButtonTooltip,
      onPressed: onPressed,
    );
  }
}
