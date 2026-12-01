import 'package:cached_network_image/cached_network_image.dart';
import 'package:material_ui/material_ui.dart';

import '../../services/image_cache_manager.dart';

import 'dart:developer' as developer;

import '../../theme/app_palette.dart';
import 'skeleton_box.dart';

class AppImage extends StatelessWidget {
  const AppImage({
    super.key,
    this.url,
    this.radius = 16,
    this.fit = BoxFit.cover,
    this.size = 96.0,
    this.height,
    this.semanticLabel,
  }) : naturalAspect = false;

  /// A photo [size] wide and as tall as its own proportions make it — never
  /// cropped or stretched. Until it loads (or when there is none) it holds a
  /// portrait 4:5 space, the shape most of the campaign photos are.
  const AppImage.naturalAspect({
    super.key,
    this.url,
    this.radius = 16,
    required this.size,
    this.semanticLabel,
  }) : fit = BoxFit.fitWidth,
       height = null,
       naturalAspect = true;

  final String? url;
  final double radius;
  final BoxFit fit;

  /// The width, and the height too unless [height] is given.
  final double size;

  /// The height, for a photo that isn't square. Defaults to [size].
  final double? height;

  /// Whether the height comes from the photo itself — see
  /// [AppImage.naturalAspect].
  final bool naturalAspect;

  double get _height => height ?? (naturalAspect ? size * 5 / 4 : size);

  /// Describes the photo for screen readers. When null the image is treated as
  /// decorative and excluded from the semantics tree.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: url == null || url!.isEmpty
          ? _placeholder(context)
          : SizedBox(
              width: size,
              // Left free, the image lays itself out at the photo's own
              // proportions for the width it is given.
              height: naturalAspect ? null : _height,
              child: _semantics(
                CachedNetworkImage(
                  imageUrl: url!,
                  // Held on disk for 30 days, so a photo the user has already
                  // seen paints immediately on later launches instead of
                  // being refetched. See services/image_cache_manager.dart.
                  cacheManager: AppImageCacheManager.instance,
                  // Decode to the size actually drawn, not the source's. 77 of
                  // the campaigns are served as 1024x1024 photos, which
                  // cost ~4 MB each in the image cache no matter how small the
                  // box is — enough, several at a time on a scrolling list, to
                  // put a modest iPhone under the memory pressure that makes
                  // iOS reclaim the very directory this cache lives in.
                  //
                  // Width only: `CachedNetworkImage` resizes with the default
                  // exact policy, so passing a height as well would squash the
                  // portrait sources (most are 200x250) instead of letting
                  // `BoxFit.cover` crop them.
                  memCacheWidth: _decodeWidth(context),
                  fit: fit,
                  // The default 500ms fade-in over a 1s placeholder fade-out
                  // makes a photo already on disk look like it is still
                  // loading. Swapping straight to it is what makes the cache
                  // feel like a cache.
                  fadeInDuration: Duration.zero,
                  fadeOutDuration: Duration.zero,
                  // On a cache miss the bytes still come off the network,
                  // and without a placeholder the layout would hold an empty
                  // gap until they arrive. A pulsing block fills the exact
                  // final footprint. A cache hit skips this entirely.
                  placeholder: (context, url) =>
                      SkeletonBox(width: size, height: _height, radius: radius),
                  errorWidget: (context, url, error) {
                    // The placeholder is indistinguishable from a group that
                    // simply has no photo, so the failure has to be recorded
                    // here or it leaves no trace at all.
                    developer.log(
                      'image failed: $url',
                      name: 'AppImage',
                      error: error,
                    );
                    return _placeholder(context);
                  },
                ),
              ),
            ),
    );
  }

  /// The width to decode at: the box's width in physical pixels. Sources are
  /// never wider than 1024, and [CachedNetworkImage] does not upscale, so a
  /// photo smaller than the box is left at its own resolution.
  int _decodeWidth(BuildContext context) =>
      (size * MediaQuery.devicePixelRatioOf(context)).round();

  /// [CachedNetworkImage] has no semantics parameters of its own, so the
  /// treatment `Image.network` applies is reproduced here: a labelled photo is
  /// announced as an image, an unlabelled one is decorative and kept out of the
  /// semantics tree entirely.
  Widget _semantics(Widget image) {
    final label = semanticLabel;
    if (label == null) return ExcludeSemantics(child: image);
    return Semantics(image: true, label: label, child: image);
  }

  /// Shown when there is no image to load, and when loading fails — both leave
  /// the same hole in the layout, so they get the same filler.
  Widget _placeholder(BuildContext context) {
    return Container(
      width: size,
      height: _height,
      color: context.palette.surfaceMuted,
      alignment: Alignment.center,
      child: Icon(
        Icons.image_outlined,
        size: 48,
        color: context.palette.text.withValues(alpha: 0.4),
      ),
    );
  }
}
