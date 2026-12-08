import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../services/campaign_names.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_typography.dart';
import 'app_image.dart';

/// What a campaign's picture is drawn from: its name, photo, logo and brand
/// colour, always taken together so every screen draws it the same way.
@immutable
class CampaignLook {
  const CampaignLook({
    required this.name,
    this.imageUrl,
    this.logoUrl,
    this.brandColor,
  });

  /// [campaign]'s look, from the campaign itself.
  CampaignLook.of(Campaign campaign)
    : this(
        name: campaign.name,
        imageUrl: campaign.imageUrl,
        logoUrl: campaign.logoUrl,
        brandColor: campaign.brandColor,
      );

  /// The look of campaign [slug] when only its stored [name] and [imageUrl]
  /// are at hand, as for a followed campaign: the logo and brand colour come
  /// from the campaign list ([knownCampaign]).
  CampaignLook.known(String slug, {required String name, String? imageUrl})
    : this(
        name: name,
        imageUrl: imageUrl,
        logoUrl: knownCampaign(slug)?.logoUrl,
        brandColor: campaignBrandFor(slug),
      );

  final String name;
  final String? imageUrl;
  final String? logoUrl;

  /// The site's brand colour, or null for the app's orange.
  final Color? brandColor;
}

/// A campaign's photo, or, when it has none, a block in its brand colour
/// with its logo or, failing that, its first letter — so cards without a
/// photo still look different from each other.
class CampaignImage extends StatelessWidget {
  const CampaignImage({
    super.key,
    required this.look,
    this.size = 96,
    this.height,
    this.radius = 16,
  });

  final CampaignLook look;
  final double size;
  final double? height;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final CampaignLook(:name, :imageUrl, :logoUrl, :brandColor) = look;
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
                    color: onColorFor(color),
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
    );
  }
}
