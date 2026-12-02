import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../misc/triangle_icon.dart';

enum ArrowDirection { back, forward }

class ArrowButton extends StatelessWidget {
  const ArrowButton({
    super.key,
    required this.direction,
    required this.onPressed,
  });

  final ArrowDirection direction;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final triangleDirection = direction == ArrowDirection.back
        ? TriangleDirection.left
        : TriangleDirection.right;
    final label = direction == ArrowDirection.back
        ? MaterialLocalizations.of(context).backButtonTooltip
        : AppStrings.of(context).forwardLabel;
    return Semantics(
      button: true,
      label: label,
      child: Material(
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onPressed,
          child: SizedBox(
            width: 48,
            height: 48,
            child: Center(
              child: TriangleIcon(
                direction: triangleDirection,
                color: context.palette.primary,
                size: AppTypography.sm,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
