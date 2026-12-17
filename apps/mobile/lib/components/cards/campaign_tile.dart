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
    this.closedLabel,
    this.startsLabel,
    this.ranOutLabel,
    this.onSignUpMore,
    this.onLeave,
    this.onPray,
    this.onRemove,
    this.onCelebrate,
    this.onRejoin,
    this.onShare,
    this.onDetails,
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

  /// See [CampaignCard.closedLabel]: the tile says so, and its menu offers
  /// [onRemove].
  final String? closedLabel;

  /// See [CampaignCard.startsLabel].
  final String? startsLabel;

  /// See [CampaignCard.ranOutLabel]: tapping the tile signs up for more, and
  /// its menu offers [onLeave] too.
  final String? ranOutLabel;
  final VoidCallback? onSignUpMore;
  final VoidCallback? onLeave;
  final VoidCallback? onPray;
  final VoidCallback? onRemove;

  /// See [CampaignCard.onCelebrate]: tapping the tile opens it.
  final VoidCallback? onCelebrate;

  /// Offered on a campaign the person unsubscribed from: starts it again.
  final VoidCallback? onRejoin;
  final VoidCallback? onShare;
  final VoidCallback? onDetails;

  bool get _canPray =>
      closedLabel == null && startsLabel == null && ranOutLabel == null;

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
      onTap: _canPray
          ? onPray ?? onDetails
          : onCelebrate ??
                (ranOutLabel != null ? onSignUpMore : null) ??
                onDetails,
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
          if (_canPray) ?today,
          if (closedLabel case final label?)
            CampaignStatePill.closed(label)
          else if (ranOutLabel case final label?)
            CampaignStatePill.ranOut(label)
          else if (startsLabel case final label?)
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
      if (_canPray && onPray != null) (l.pray, AppIconName.pray, onPray!),
      if (onCelebrate != null)
        (l.seeHowItWent, AppIconName.heart, onCelebrate!),
      if (onRejoin != null) (l.rejoinCampaign, AppIconName.pray, onRejoin!),
      if (ranOutLabel != null && onSignUpMore != null)
        (l.signUpForMore, AppIconName.bell, onSignUpMore!),
      if (ranOutLabel != null && onLeave != null)
        (l.leaveThisCampaign, AppIconName.trash, onLeave!),
      if (onDetails != null) (l.details, AppIconName.person, onDetails!),
      if (onShare != null) (l.share, AppIconName.share, onShare!),
      if (closedLabel != null && onCelebrate == null && onRemove != null)
        (l.removeCampaign, AppIconName.trash, onRemove!),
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
