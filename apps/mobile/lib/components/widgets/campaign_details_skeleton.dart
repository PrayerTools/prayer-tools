import 'package:material_ui/material_ui.dart';

import '../cards/detail_section_card_skeleton.dart';
import '../cards/campaign_hero_card_skeleton.dart';
import '../cards/details_cards.dart';
import '../misc/skeleton_box.dart';

/// Loading placeholder for the campaign details screen: the select button,
/// the hero card, and the stacked detail sections below it — in the same page
/// the details are shown in, so the details land where their placeholder was.
class CampaignDetailsSkeleton extends StatelessWidget {
  const CampaignDetailsSkeleton({super.key});

  @override
  Widget build(BuildContext context) {
    // Not interactive: there is nothing below the fold yet, and a placeholder
    // that bounces implies content the user could scroll to.
    return const DetailsStack(
      interactive: false,
      cards: [
        Center(child: SkeletonBox(width: 200, height: 36, radius: 28)),
        CampaignHeroCardSkeleton(),
        DetailSectionCardSkeleton(rows: 4),
      ],
    );
  }
}
