import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../../theme/campaign_theme.dart';
import '../misc/app_icon.dart';
import '../misc/campaign_image.dart';
import '../misc/campaign_state_pill.dart';
import '../misc/check_icon.dart';
import '../misc/hyphenated_text.dart';
import 'campaign_card_state.dart';
import 'elevated_card.dart';

/// A followed campaign as a small tile in Home's grid: its picture and name,
/// in its brand colour. Tapping it prays, or, while there is nothing to pray,
/// opens its details. Its other actions sit behind a menu in the corner.
class CampaignTile extends StatelessWidget {
  const CampaignTile({
    super.key,
    required this.look,
    required this.imageSize,
    this.prayedToday = false,
    this.today,
    this.state = const CampaignCardState(),
  });

  final CampaignLook look;

  /// The picture's width and height: the tile's width inside its padding.
  /// Given rather than measured, so a row of tiles can size itself to the
  /// tallest (a [LayoutBuilder] can't report its intrinsic height).
  final double imageSize;

  /// The space between the tile's edge and its contents.
  static const double padding = AppSpacing.md;

  /// See [CampaignCard.prayedToday]: the tile shows a check under the name.
  final bool prayedToday;

  /// See [CampaignCard.today].
  final Widget? today;

  /// Where the campaign stands, and what the tile offers there. While it
  /// can't be prayed, tapping it opens the celebration of an ended campaign,
  /// signs up for more when the prayer times ran out, or else opens details;
  /// the rest sit in its menu.
  final CampaignCardState state;

  @override
  Widget build(BuildContext context) => CampaignTheme(
    brand: look.brandColor,
    child: Builder(builder: _tile),
  );

  Widget _tile(BuildContext context) {
    final l = AppStrings.of(context);
    return ElevatedAppCard(
      padding: padding,
      // The corner menu is its own control.
      mergeSemantics: false,
      onTap: state.canPray
          ? state.onPray ?? state.onDetails
          : state.onCelebrate ??
                (state.ranOutLabel != null ? state.onSignUpMore : null) ??
                state.onDetails,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: AppSpacing.sm,
        children: [
          Stack(
            children: [
              CampaignImage(look: look, size: imageSize, radius: 12),
              PositionedDirectional(
                top: AppSpacing.xxs,
                end: AppSpacing.xxs,
                child: _menu(context, l),
              ),
            ],
          ),
          HyphenatedText(
            look.name,
            style: AppTypography.titleMedium,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          if (state.canPray) ?today,
          if (state.closedLabel case final label?)
            CampaignStatePill.closed(label)
          else if (state.ranOutLabel case final label?)
            CampaignStatePill.ranOut(label)
          else if (state.startsLabel case final label?)
            CampaignStatePill.starts(label)
          else if (prayedToday)
            Row(
              spacing: AppSpacing.xs,
              children: [
                CheckIcon(size: 14, color: context.palette.secondary),
                Flexible(
                  child: HyphenatedText(
                    l.prayedToday,
                    style: AppTypography.caption,
                  ),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _menu(BuildContext context, AppStrings l) {
    final actions = <(String, AppIconName, VoidCallback)>[
      if (state.canPray && state.onPray != null)
        (l.pray, AppIconName.pray, state.onPray!),
      if (state.onCelebrate != null)
        (l.seeHowItWent, AppIconName.heart, state.onCelebrate!),
      if (state.onRejoin != null)
        (l.rejoinCampaign, AppIconName.pray, state.onRejoin!),
      if (state.ranOutLabel != null && state.onSignUpMore != null)
        (l.signUpForMore, AppIconName.bell, state.onSignUpMore!),
      if (state.ranOutLabel != null && state.onLeave != null)
        (l.leaveThisCampaign, AppIconName.trash, state.onLeave!),
      if (state.onDetails != null)
        (l.details, AppIconName.person, state.onDetails!),
      if (state.onShare != null) (l.share, AppIconName.share, state.onShare!),
      if (state.closedLabel != null &&
          state.onCelebrate == null &&
          state.onRemove != null)
        (l.removeCampaign, AppIconName.trash, state.onRemove!),
    ];
    final p = context.palette;
    return Material(
      color: p.surface.withValues(alpha: 0.85),
      shape: const CircleBorder(),
      child: PopupMenuButton<VoidCallback>(
        tooltip: l.moreActions,
        icon: Icon(Icons.more_horiz, color: p.text, size: 20),
        padding: EdgeInsets.zero,
        constraints: const BoxConstraints(),
        style: IconButton.styleFrom(
          minimumSize: const Size(36, 36),
          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
        ),
        onSelected: (action) => action(),
        itemBuilder: (context) => [
          for (final (label, icon, action) in actions)
            PopupMenuItem(
              value: action,
              child: Row(
                spacing: AppSpacing.md,
                children: [
                  AppIcon(icon, size: 20, color: p.text),
                  Text(label),
                ],
              ),
            ),
        ],
      ),
    );
  }
}
