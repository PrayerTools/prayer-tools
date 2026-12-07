import 'package:material_ui/material_ui.dart';

import '../../models/prayer_content.dart';
import '../../theme/app_spacing.dart';
import 'prayer_doc_view.dart';

/// Renders a day's prayer as a vertical stack of its blocks, each a rich-text
/// doc.
///
/// Built to change in place. When the response is swapped for another — a
/// new day, a new campaign — each block that is the same as before stays
/// exactly as it is, and each one that differs fades out and its replacement
/// fades in, top block first, so the new prayer reads as arriving from the
/// top down. Height changes glide rather than jump.
class PrayerContentView extends StatelessWidget {
  const PrayerContentView({super.key, required this.response});

  final PrayerContentResponse response;

  /// The space between sections of the prayer: well over the
  /// [AppSpacing.xxl] between paragraphs inside a section, so where one ends
  /// and the next begins is plain.
  static const double _sectionGap = AppSpacing.xxxl * 1.3;

  @override
  Widget build(BuildContext context) {
    final children = <Widget>[
      for (final (order, block) in response.blocks.indexed)
        // Keyed by position, so the block in each slot changes in place.
        BlockSwap(
          key: ValueKey('slot-$order'),
          order: order,
          child: KeyedSubtree(
            key: ValueKey(
              '${response.campaign?.id}-${response.day}-$order-${block.title}',
            ),
            child: PrayerDocView(doc: block.doc),
          ),
        ),
    ];
    return AnimatedSize(
      duration: BlockSwap.resize,
      curve: Curves.easeOutCubic,
      alignment: Alignment.topCenter,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: _sectionGap,
        children: children,
      ),
    );
  }
}

/// One slot of a page that changes in place.
///
/// [child] must carry a key saying what it shows. While that key stays the
/// same nothing happens — the block is not rebuilt, its photos not reloaded.
/// When it changes, the old block fades out quickly and the new one fades in
/// just after it, never both readable at once (two layers of text a few
/// pixels apart read as a shudder). [order] delays the fade-in a little per
/// slot, so a page of changes arrives from the top down. A slot that first
/// appears fades in the same way.
class BlockSwap extends StatelessWidget {
  const BlockSwap({super.key, required this.child, this.order = 0});

  final Widget child;
  final int order;

  /// How long the old block takes to fade out.
  static const Duration fadeOut = Duration(milliseconds: 110);

  /// How long the new block takes to fade in, once its turn comes.
  static const Duration fadeIn = Duration(milliseconds: 260);

  /// The extra wait for each slot further down the page.
  static const Duration step = Duration(milliseconds: 50);

  /// How long a change of height takes.
  static const Duration resize = Duration(milliseconds: 260);

  @override
  Widget build(BuildContext context) {
    final delay = fadeOut + step * order.clamp(0, 6);
    final total = delay + fadeIn;
    final curve = Interval(
      delay.inMicroseconds / total.inMicroseconds,
      1,
      curve: Curves.easeOut,
    );
    return TweenAnimationBuilder<double>(
      // Runs once, when the slot first appears: 0 to 1, then never again.
      tween: Tween(begin: 0, end: 1),
      duration: total,
      curve: curve,
      builder: (context, shown, swap) => Opacity(opacity: shown, child: swap),
      child: AnimatedSize(
        duration: resize,
        curve: Curves.easeOutCubic,
        alignment: Alignment.topCenter,
        child: AnimatedSwitcher(
          duration: total,
          reverseDuration: fadeOut,
          switchInCurve: curve,
          switchOutCurve: Curves.easeIn,
          layoutBuilder: (current, previous) => Stack(
            alignment: Alignment.topCenter,
            children: [...previous, ?current],
          ),
          transitionBuilder: (child, animation) => FadeTransition(
            opacity: animation,
            child: RepaintBoundary(child: child),
          ),
          child: child,
        ),
      ),
    );
  }
}
