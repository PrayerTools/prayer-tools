import 'package:mobile_prayer_tools/components/widgets/campaigns_list.dart';
import 'package:material_ui/material_ui.dart';

import '../theme/app_spacing.dart';

class CampaignsScreen extends StatelessWidget {
  const CampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // Edge to edge, so the search bar's white band can reach the screen's
    // sides; the list pads its own content.
    return const CampaignsList(
      listBottomPadding: AppSpacing.xxl,
      fullBleed: true,
    );
  }
}
