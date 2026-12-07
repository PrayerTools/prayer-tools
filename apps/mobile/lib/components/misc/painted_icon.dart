import 'package:material_ui/material_ui.dart';

/// The frame every hand-drawn icon shares: a [size] square, tinted [color] or
/// the surrounding [IconTheme]'s, with [painter] drawing the shape.
class PaintedIcon extends StatelessWidget {
  const PaintedIcon({
    super.key,
    required this.size,
    required this.painter,
    this.color,
  });

  final double size;
  final Color? color;

  /// Builds the painter for the resolved tint.
  final CustomPainter Function(Color tint) painter;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: painter(tint)),
    );
  }
}
