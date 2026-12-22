import 'package:material_ui/material_ui.dart';

import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../misc/campaign_image.dart';
import 'add_campaign_card.dart';
import 'campaign_card_state.dart';
import 'campaign_tile.dart';
import 'todays_entry.dart';

/// The campaigns a person follows as two columns of [CampaignTile]s, in the
/// order they were followed, with the "add another" tile last. Home's other
/// layout beside the carousel, for seeing many campaigns at once.
///
/// Each row is as tall as its taller tile, so the tiles line up whatever the
/// length of a name or the font size.
class CampaignGrid extends StatelessWidget {
  const CampaignGrid({
    super.key,
    required this.groups,
    this.actions = const FollowedCampaignActions(),
    this.onAdd,
  });

  final List<SubscribedCampaign> groups;

  /// What each tile offers.
  final FollowedCampaignActions actions;

  /// The "add another" tile at the end; none when null.
  final VoidCallback? onAdd;

  static const int _columns = 2;
  static const double _gap = AppSpacing.lg;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final now = DateTime.now();
    return LayoutBuilder(
      builder: (context, constraints) {
        final tileWidth =
            (constraints.maxWidth - _gap * (_columns - 1)) / _columns;
        final imageSize = tileWidth - CampaignTile.padding * 2;
        return ValueListenableBuilder<Set<String>>(
          valueListenable: app.prayer.prayedToday,
          builder: (context, prayedSlugs, _) {
            final tiles = <Widget>[
              for (final group in groups)
                CampaignTile(
                  imageSize: imageSize,
                  look: CampaignLook.known(
                    group.slug,
                    name: group.name,
                    imageUrl: group.imageUrl,
                  ),
                  prayedToday: prayedSlugs.contains(group.slug),
                  today: TodaysEntry(
                    slug: group.slug,
                    textAlign: TextAlign.start,
                  ),
                  state: actions.stateOf(group, l, now),
                ),
              if (onAdd != null) AddCampaignCard(onTap: onAdd!),
            ];
            return Column(
              spacing: _gap,
              children: [
                for (var i = 0; i < tiles.length; i += _columns)
                  IntrinsicHeight(
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: _gap,
                      children: [
                        for (var j = i; j < i + _columns; j++)
                          Expanded(
                            child: j < tiles.length
                                ? tiles[j]
                                : const SizedBox.shrink(),
                          ),
                      ],
                    ),
                  ),
              ],
            );
          },
        );
      },
    );
  }
}
