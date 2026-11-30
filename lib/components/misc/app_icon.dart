import 'package:material_ui/material_ui.dart';
import 'package:flutter_svg/flutter_svg.dart';

enum AppIconName {
  home('home.svg'),
  homeSolid('home-solid.svg'),
  pray('pray.svg'),
  praySolid('pray-solid.svg'),
  bell('bell.svg'),
  bellSolid('bell-solid.svg'),
  person('person.svg'),
  campaign('campaign.svg'),
  campaignSolid('campaign-solid.svg'),
  search('search.svg'),
  searchSolid('search-solid.svg'),
  gear('gear.svg'),
  share('share-fill.svg'),
  heart('heart-fill.svg'),
  chat('chat-dots-fill.svg'),
  qrCode('qr-code.svg'),
  linkOut('link-out.svg'),
  link('link-45deg.svg'),
  calendar('calendar-week.svg'),
  fullscreen('arrows-fullscreen.svg'),
  download('download.svg'),
  trash('trash-can.svg'),
  sun('sun-2.svg'),
  geoAlt('geo-alt.svg'),
  map('map.svg');

  const AppIconName(this.fileName);
  final String fileName;

  String get assetPath => 'assets/icons/$fileName';
}

class AppIcon extends StatelessWidget {
  const AppIcon(this.name, {super.key, this.size = 24, this.color});

  final AppIconName name;
  final double size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final tint =
        color ?? IconTheme.of(context).color ?? const Color(0xFF000000);
    return SvgPicture.asset(
      name.assetPath,
      width: size,
      height: size,
      colorFilter: ColorFilter.mode(tint, BlendMode.srcIn),
      // UI glyphs are decorative — they're always paired with a visible text
      // label, so keep them out of the semantics tree to avoid double-reading.
      excludeFromSemantics: true,
    );
  }
}
