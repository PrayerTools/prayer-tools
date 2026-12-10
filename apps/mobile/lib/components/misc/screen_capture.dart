import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter/rendering.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/app_log.dart';

final GlobalKey _boundaryKey = GlobalKey(debugLabel: 'screenCapture');

/// Marks what [captureScreen] takes a picture of: the whole app, wrapped
/// once around the router's output in `main`.
class ScreenCaptureBoundary extends StatelessWidget {
  const ScreenCaptureBoundary({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      RepaintBoundary(key: _boundaryKey, child: child);
}

/// A PNG of the app as it is on screen now, or null when it can't be taken.
/// At most 2× the logical size, so it stays well under the feedback board's
/// upload limit.
Future<Uint8List?> captureScreen() async {
  try {
    final boundary =
        _boundaryKey.currentContext?.findRenderObject()
            as RenderRepaintBoundary?;
    if (boundary == null) return null;
    final view = WidgetsBinding.instance.platformDispatcher.implicitView;
    final ratio = math.min(view?.devicePixelRatio ?? 2, 2.0);
    final image = await boundary.toImage(pixelRatio: ratio);
    try {
      final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
      return bytes?.buffer.asUint8List();
    } finally {
      image.dispose();
    }
  } catch (e, st) {
    reportError(e, st, reason: 'captureScreen');
    return null;
  }
}
