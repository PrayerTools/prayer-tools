import 'package:material_ui/material_ui.dart';

import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import 'app_image.dart';

/// A campaign's photo, or, when it has none, a block in its brand colour
/// with its logo or, failing that, its first letter — so cards without a
/// photo still look different from each other.
class CampaignImage extends StatelessWidget {
  const CampaignImage({
    super.key,
    required this.name,
    this.imageUrl,
    this.logoUrl,
    this.brandColor,
    this.size = 96,
    this.height,
    this.radius = 16,
  });

  final String name;
  final String? imageUrl;
  final String? logoUrl;
  final Color? brandColor;
  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    if (imageUrl case final url? when url.isNotEmpty) {
      return AppImage(
        url: url,
        size: size,
        height: height,
        radius: radius,
        semanticLabel: name,
      );
    }
    final h = height ?? size;
    final color = brandColor ?? context.palette.primary;
    final initial = name.trim().isEmpty ? '' : name.trim().characters.first;
    final logo = logoUrl;
    return Semantics(
      label: name,
      image: true,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(radius),
        child: Container(
          width: size,
          height: h,
          color: color,
          alignment: Alignment.center,
          child: logo != null && logo.isNotEmpty
              ? Padding(
                  padding: EdgeInsets.all(size * 0.18),
                  child: AppImage(
                    url: logo,
                    size: size * 0.64,
                    height: h * 0.64,
                    fit: BoxFit.contain,
                    radius: 0,
                  ),
                )
              : Text(
                  initial.toUpperCase(),
                  style: AppTypography.h1.copyWith(
                    fontSize: h * 0.42,
                    color: _onColor(color),
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }

  /// White on a dark brand colour, near-black on a light one.
  static Color _onColor(Color c) =>
      c.computeLuminance() > 0.5 ? const Color(0xFF1C1917) : Colors.white;
}
