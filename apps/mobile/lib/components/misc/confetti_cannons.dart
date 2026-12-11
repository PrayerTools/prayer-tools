import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Two confetti cannons, one in each lower corner, that fire a short
/// stream up and in once the route they're on has finished opening, then
/// let the pieces flutter down and fade. Paints over whatever sits beneath
/// it and never takes a tap.
///
/// Nothing shows when the platform asks for reduced motion.
class ConfettiCannons extends StatefulWidget {
  const ConfettiCannons({super.key, required this.colors, this.seed});

  /// The pieces' colours, picked at random for each one.
  final List<Color> colors;

  /// Fixes the random layout, for tests.
  final int? seed;

  @override
  State<ConfettiCannons> createState() => _ConfettiCannonsState();
}

class _ConfettiCannonsState extends State<ConfettiCannons>
    with SingleTickerProviderStateMixin {
  /// The whole show: the last piece leaves at half a second and has faded
  /// by the end.
  static const _duration = Duration(milliseconds: 7000);

  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: _duration,
  );
  late final List<_Piece> _pieces = _launch(
    math.Random(widget.seed),
    widget.colors,
  );
  bool? _reduced;

  /// The opening animation of the route this sits on, while it is waited for.
  Animation<double>? _opening;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_reduced != null) return;
    _reduced = MediaQuery.disableAnimationsOf(context);
    if (_reduced!) return;
    // On the route's first build its animation is still a stand-in that
    // reads as complete; the real one is in place by the next frame.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final opening = ModalRoute.of(context)?.animation;
      if (opening == null || opening.isCompleted) {
        _controller.forward();
      } else {
        _opening = opening..addStatusListener(_onOpening);
      }
    });
  }

  /// Fires once the route is fully open, so the confetti isn't lost in the
  /// sheet's slide up.
  void _onOpening(AnimationStatus status) {
    if (!status.isCompleted) return;
    _opening?.removeStatusListener(_onOpening);
    _opening = null;
    _controller.forward();
  }

  @override
  void dispose() {
    _opening?.removeStatusListener(_onOpening);
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_reduced ?? true) return const SizedBox.shrink();
    return IgnorePointer(
      child: RepaintBoundary(
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => !_controller.isAnimating
              ? const SizedBox.shrink()
              : CustomPaint(
                  size: Size.infinite,
                  painter: _ConfettiPainter(
                    _pieces,
                    _controller.value * _duration.inMilliseconds / 1000,
                  ),
                ),
        ),
      ),
    );
  }
}

/// How long each cannon keeps firing, in seconds, and how many pieces it
/// fires in that time.
const _streamFor = 0.5;
const _piecesEach = 90;

/// Each cannon streams its pieces out evenly over [_streamFor].
List<_Piece> _launch(math.Random r, List<Color> colors) {
  double between(double a, double b) => a + r.nextDouble() * (b - a);
  final pieces = <_Piece>[];
  for (final fromLeft in [true, false]) {
    for (var i = 0; i < _piecesEach; i++) {
      final delay = _streamFor * i / _piecesEach;
      // Up and in, between 40° and 75° above the horizontal.
      final angle = between(40, 75) * math.pi / 180;
      final speed = between(1.4, 2.8);
      pieces.add(
        _Piece(
          fromLeft: fromLeft,
          delay: delay + between(0, 0.03),
          vx: math.cos(angle) * speed,
          vy: -math.sin(angle) * speed,
          color: colors[r.nextInt(colors.length)],
          width: between(6, 10),
          height: between(3, 6),
          spin: between(-14, 14),
          wobble: between(2, 6),
          phase: between(0, math.pi * 2),
          drag: between(3.0, 4.5),
          life: between(4.5, 6.5),
        ),
      );
    }
  }
  return pieces;
}

/// One piece of confetti: where and how it leaves the cannon.
class _Piece {
  const _Piece({
    required this.fromLeft,
    required this.delay,
    required this.vx,
    required this.vy,
    required this.color,
    required this.width,
    required this.height,
    required this.spin,
    required this.wobble,
    required this.phase,
    required this.drag,
    required this.life,
  });

  final bool fromLeft;

  /// Seconds after the start that it leaves the cannon.
  final double delay;

  /// Launch velocity a second: x in screen widths towards the middle, y in
  /// screen heights.
  final double vx, vy;
  final Color color;
  final double width, height;

  /// Radians a second.
  final double spin;

  /// How fast it flutters from side to side as it falls.
  final double wobble;
  final double phase;

  /// Air drag, a second: how fast it loses its launch speed, and so how
  /// slowly it then falls (a gravity's worth divided by this).
  final double drag;

  /// Seconds from launch until it has faded out.
  final double life;
}

class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.pieces, this.seconds);

  final List<_Piece> pieces;
  final double seconds;

  /// Gravity, in screen heights a second squared. Under each piece's drag
  /// it settles to a fall of about a seventh of the screen a second.
  static const _g = 0.5;

  /// Where the cannons sit, as a share of the height from the top.
  static const _muzzle = 0.8;

  @override
  void paint(Canvas canvas, Size size) {
    final h = size.height;
    final paint = Paint();
    for (final p in pieces) {
      final t = seconds - p.delay;
      if (t <= 0 || t >= p.life) continue;
      // Motion under gravity with linear drag, in closed form: the launch
      // speed dies away within a fraction of a second, leaving a steady
      // fall at g/k. y grows downwards and vy is negative, upwards.
      final k = p.drag;
      final terminal = _g / k;
      final slow = (1 - math.exp(-k * t)) / k;
      final along = p.vx * slow * size.width;
      // Paper sways more once it has stopped flying and starts to fall.
      final sway = 14 * math.min(t / 1.5, 1);
      final drift = math.sin(t * p.wobble + p.phase) * sway;
      final x = p.fromLeft ? along + drift : size.width - along + drift;
      final y = (_muzzle + terminal * t + (p.vy - terminal) * slow) * h;
      if (y > h + 20) continue;
      final fade = ((p.life - t) / 0.8).clamp(0.0, 1.0);
      paint.color = p.color.withValues(alpha: p.color.a * fade);
      canvas
        ..save()
        ..translate(x, y)
        ..rotate(p.spin * t + p.phase)
        // A spinning flat piece shows its edge now and then.
        ..scale(1, math.cos(t * p.wobble * 1.7 + p.phase))
        ..drawRect(
          Rect.fromCenter(
            center: Offset.zero,
            width: p.width,
            height: p.height,
          ),
          paint,
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter old) => old.seconds != seconds;
}
