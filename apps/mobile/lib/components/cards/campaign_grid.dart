import 'package:material_ui/material_ui.dart';

import '../../services/campaign_format.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_spacing.dart';
import '../misc/campaign_image.dart';
import 'add_campaign_card.dart';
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
    this.onPray,
    this.onRemove,
    this.onCelebrate,
    this.onRejoin,
    this.ranOut = const {},
    this.onSignUpMore,
    this.onLeave,
    this.onDetails,
    this.onShare,
    this.onAdd,
  });

  final List<SubscribedCampaign> groups;
  final ValueChanged<SubscribedCampaign>? onPray;
  final ValueChanged<SubscribedCampaign>? onRemove;

  /// Opens an ended campaign's celebration, offered on its card.
  final ValueChanged<SubscribedCampaign>? onCelebrate;

  /// Starts a campaign again after the person unsubscribed from its site.
  final ValueChanged<SubscribedCampaign>? onRejoin;

  /// The ongoing campaigns whose prayer times have all passed: their cards
  /// offer [onSignUpMore] and [onLeave] in place of Pray.
  final Set<String> ranOut;
  final ValueChanged<SubscribedCampaign>? onSignUpMore;
  final ValueChanged<SubscribedCampaign>? onLeave;
  final ValueChanged<SubscribedCampaign>? onDetails;
  final ValueChanged<SubscribedCampaign>? onShare;
  final VoidCallback? onAdd;

  static const int _columns = 2;
  static const double _gap = AppSpacing.lg;

  static VoidCallback? _bind(
    ValueChanged<SubscribedCampaign>? action,
    SubscribedCampaign group,
  ) => action == null ? null : () => action(group);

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
                _tile(
                  group,
                  followedCampaignLabels(l, group, now),
                  ranOut.contains(group.slug) ? l.prayerTimesEnded : null,
                  prayedSlugs,
                  imageSize,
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

  Widget _tile(
    SubscribedCampaign group,
    ({String? closed, String? starts}) labels,
    String? ranOutLabel,
    Set<String> prayedSlugs,
    double imageSize,
  ) => CampaignTile(
    imageSize: imageSize,
    look: CampaignLook.known(
      group.slug,
      name: group.name,
      imageUrl: group.imageUrl,
    ),
    prayedToday: prayedSlugs.contains(group.slug),
    today: TodaysEntry(slug: group.slug, textAlign: TextAlign.start),
    closedLabel: labels.closed,
    startsLabel: labels.starts,
    ranOutLabel: ranOutLabel,
    onSignUpMore: _bind(onSignUpMore, group),
    onLeave: _bind(onLeave, group),
    onPray: _bind(onPray, group),
    onRemove: _bind(onRemove, group),
    onCelebrate: group.hasEnded ? _bind(onCelebrate, group) : null,
    onRejoin: group.isUnsubscribed ? _bind(onRejoin, group) : null,
    onDetails: _bind(onDetails, group),
    onShare: _bind(onShare, group),
  );
}
