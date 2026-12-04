import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/prayer_content.dart';
import '../../theme/app_spacing.dart';
import '../misc/app_image.dart';
import '../misc/titles.dart';

/// Renders the introductory `campaign` block of a prayer-content
/// response — used at the top of the pray screen, and reusable on the
/// campaign details / wizard preview screens.
class CampaignIntroView extends StatelessWidget {
  const CampaignIntroView({super.key, required this.name, required this.data});

  final String name;
  final CampaignBlockData data;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      spacing: AppSpacing.lg,
      children: [
        H1(
          AppStrings.of(context).campaignIntroTitle(name),
          textAlign: TextAlign.center,
        ),
        AppImage(url: data.imageUrl, size: 169.0, semanticLabel: name),
      ],
    );
  }
}
