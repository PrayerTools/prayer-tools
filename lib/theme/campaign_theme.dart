import 'package:material_ui/material_ui.dart';

import 'app_palette.dart';
import 'app_theme.dart';

/// Re-themes everything below it with a campaign's brand colour, falling back
/// to the app's own orange when [brand] is null.
///
/// The brand is adjusted for contrast against the current background (see
/// [AppPalette.withBrand]), so a dark brand colour still reads in dark mode
/// and a pale one still reads in light mode.
class CampaignTheme extends StatelessWidget {
  const CampaignTheme({super.key, required this.brand, required this.child});

  final Color? brand;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final brand = this.brand;
    if (brand == null) return child;
    final base = AppPalette.of(Theme.of(context).brightness);
    return Theme(
      data: AppTheme.fromPalette(base.withBrand(brand)),
      child: child,
    );
  }
}
