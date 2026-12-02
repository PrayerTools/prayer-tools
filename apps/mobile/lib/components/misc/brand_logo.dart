import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';

/// The Prayer.Tools logo, with dark lettering on light backgrounds and light
/// lettering on dark ones.
class BrandLogo extends StatelessWidget {
  const BrandLogo({super.key, required this.height, this.onDark});

  final double height;

  /// Forces the light-lettered version (for the navy bar and photos). When
  /// null it follows the theme's brightness.
  final bool? onDark;

  @override
  Widget build(BuildContext context) {
    final dark = onDark ?? context.palette.isDark;
    return Image.asset(
      dark
          ? 'assets/images/prayer-tools-logo-dark.png'
          : 'assets/images/prayer-tools-logo.png',
      height: height,
      fit: BoxFit.contain,
      semanticLabel: AppStrings.of(context).appName,
    );
  }
}
