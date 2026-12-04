import 'dart:async';
import 'dart:ui' show lerpDouble;

import 'package:flutter/foundation.dart' show defaultTargetPlatform;
import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';

/// The launch screen's logo, for each device brightness: the same images
/// flutter_native_splash draws (see pubspec.yaml), so the hand-over from the
/// native splash can't be seen.
const String _splashAssetLight = 'assets/images/prayer-tools-logo.png';
const String _splashAssetDark = 'assets/images/prayer-tools-logo-dark.png';

/// The title bar's logo, as `TopNavBar` draws it (light lettering on navy).
const String _barLogoAsset = 'assets/images/prayer-tools-logo-dark.png';

/// The logo's aspect ratio, and its width on the launch screen in points.
/// iOS and Android 11 and below draw `splash_logo_*.png` (480px at 4x);
/// Android 12+ draws the logo inside its 288dp splash icon at 160dp.
double get _splashLogoWidth =>
    defaultTargetPlatform == TargetPlatform.android ? 160 : 120;
const double _logoAspect = 240 / 77;

/// Whether the splash is still covering the app, so the title bar's logo
/// stays hidden until the splash's own copy of it has landed in its place.
final ValueNotifier<bool> _splashCovering = ValueNotifier<bool>(false);

/// The title bars' logos, for the splash to fly into. Usually one: the app
/// shell's.
final List<_SplashTargetState> _targets = <_SplashTargetState>[];

/// Picks up where the native launch screen leaves off: the same background
/// (cream, or navy when the device is in dark mode) and the same logo in the
/// same place, which then shrinks and moves up into the title bar, turning
/// into the bar's logo there as the background fades away to show the app.
///
/// The native launch screen can only follow the device's brightness, not the
/// theme chosen in Settings, so neither does this.
///
/// When the first screen has no title bar logo (the welcome wizard), the logo
/// shrinks away where it is instead. With the system's reduce-motion setting
/// on, the splash only fades.
///
/// Holds back the app's first frame until the splash image is decoded, so the
/// launch screen gives way to an identical picture, never to a blank one.
class SplashTransition extends StatefulWidget {
  const SplashTransition({super.key, required this.child});

  final Widget child;

  @override
  State<SplashTransition> createState() => _SplashTransitionState();
}

class _SplashTransitionState extends State<SplashTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 850),
  );

  bool _done = false;
  bool _firstFrameAllowed = false;
  bool _started = false;

  /// Where the title bar's logo is, in this widget's coordinates, once known.
  Rect? _target;

  @override
  void initState() {
    super.initState();
    _splashCovering.value = true;
    WidgetsBinding.instance.deferFirstFrame();
    _controller.addStatusListener((status) {
      if (status != AnimationStatus.completed) return;
      _splashCovering.value = false;
      setState(() => _done = true);
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Never held for long: a slow decode costs a moment of plain green, not
    // a stuck launch screen.
    unawaited(
      Future.any([
        precacheImage(AssetImage(_splashAssetFor(context)), context),
        Future<void>.delayed(const Duration(milliseconds: 600)),
      ]).whenComplete(_allowFirstFrame),
    );
  }

  void _allowFirstFrame() {
    if (_firstFrameAllowed) return;
    _firstFrameAllowed = true;
    WidgetsBinding.instance.allowFirstFrame();
    // A beat on the identical picture first, so the hand-over reads as one
    // thing, and so the screen under it has laid out its title bar.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(const Duration(milliseconds: 150), () {
        if (!mounted) return;
        setState(() => _target = _findTarget());
        if (MediaQuery.disableAnimationsOf(context)) {
          _controller.duration = const Duration(milliseconds: 250);
        }
        _controller.forward();
      });
    });
  }

  Rect? _findTarget() {
    final self = context.findRenderObject();
    if (self is! RenderBox || !self.hasSize) return null;
    final screen = Offset.zero & self.size;
    for (final target in _targets.reversed) {
      final box = target.context.findRenderObject();
      if (box is! RenderBox || !box.attached || !box.hasSize) continue;
      final rect = MatrixUtils.transformRect(
        box.getTransformTo(self),
        Offset.zero & box.size,
      );
      if (screen.overlaps(rect) && !rect.isEmpty) return rect;
    }
    return null;
  }

  @override
  void dispose() {
    _controller.dispose();
    _splashCovering.value = false;
    // Never leave the app without a first frame.
    _allowFirstFrame();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_done) return widget.child;
    return Stack(
      textDirection: TextDirection.ltr,
      children: [
        widget.child,
        Positioned.fill(
          child: LayoutBuilder(
            builder: (context, constraints) => AnimatedBuilder(
              animation: _controller,
              builder: (context, _) => _frame(context, constraints.biggest),
            ),
          ),
        ),
      ],
    );
  }

  /// The splash at [_controller]'s value.
  Widget _frame(BuildContext context, Size screen) {
    final t = _controller.value;
    final reduced = MediaQuery.disableAnimationsOf(context);
    double phase(double begin, double end, [Curve curve = Curves.linear]) =>
        curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

    // The launch screen centres the image at its own size in points.
    final start = Rect.fromCenter(
      center: screen.center(Offset.zero),
      width: _splashLogoWidth,
      height: _splashLogoWidth / _logoAspect,
    );
    final target = _target;
    final travel = reduced ? 0.0 : phase(0, 1, Curves.easeInOutCubic);

    // Where the logo goes: onto the title bar's logo, or, with no bar to go
    // to, down to nothing where it is.
    final Rect end;
    if (target != null) {
      end = target;
    } else {
      end = Rect.fromCenter(center: start.center, width: 0, height: 0);
    }
    final circle = Rect.lerp(start, end, travel)!;
    final circleOpacity = reduced
        ? 1.0
        : 1 - phase(target == null ? 0.4 : 0.55, 0.9);
    final backdrop = 1 - phase(reduced ? 0 : 0.35, 1, Curves.easeOut);

    return IgnorePointer(
      ignoring: t > 0.6,
      child: Stack(
        children: [
          Positioned.fill(
            child: ColoredBox(
              color: _backdropFor(context).withValues(alpha: backdrop),
            ),
          ),
          if (circle.width > 0 && circleOpacity > 0)
            Positioned.fromRect(
              rect: circle,
              child: Opacity(
                opacity: circleOpacity,
                child: Image(
                  image: AssetImage(_splashAssetFor(context)),
                  fit: BoxFit.contain,
                  gaplessPlayback: true,
                ),
              ),
            ),
          // The bar's own logo, fading in as the circle lands where it is.
          if (target != null && !reduced)
            Positioned.fromRect(
              rect: target,
              child: Opacity(
                opacity: phase(0.55, 0.9),
                child: Transform.scale(
                  scale: lerpDouble(0.8, 1, phase(0.5, 1, Curves.easeOut)),
                  child: Image.asset(_barLogoAsset, fit: BoxFit.contain),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

bool _deviceIsDark(BuildContext context) =>
    MediaQuery.platformBrightnessOf(context) == Brightness.dark;

String _splashAssetFor(BuildContext context) =>
    _deviceIsDark(context) ? _splashAssetDark : _splashAssetLight;

Color _backdropFor(BuildContext context) =>
    AppPalette.of(MediaQuery.platformBrightnessOf(context)).background;

/// Marks the title bar's logo as where the splash lands, and keeps it hidden
/// while the splash's own copy is on its way there.
class SplashTarget extends StatefulWidget {
  const SplashTarget({super.key, required this.child});

  final Widget child;

  @override
  State<SplashTarget> createState() => _SplashTargetState();
}

class _SplashTargetState extends State<SplashTarget> {
  @override
  void initState() {
    super.initState();
    _targets.add(this);
  }

  @override
  void dispose() {
    _targets.remove(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: _splashCovering,
      // Kept in the semantics tree while hidden, so the bar is announced the
      // same with or without the splash over it.
      builder: (context, covering, child) => Opacity(
        opacity: covering ? 0 : 1,
        alwaysIncludeSemantics: true,
        child: child,
      ),
      child: widget.child,
    );
  }
}
