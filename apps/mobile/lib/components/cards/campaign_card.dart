import 'package:mobile_prayer_tools/components/buttons/icon_label_button.dart';
import 'package:mobile_prayer_tools/components/misc/app_icon.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/theme/app_palette.dart';
import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';

import '../../theme/app_typography.dart';
import '../../theme/campaign_theme.dart';
import '../buttons/action_button.dart';
import '../misc/campaign_image.dart';
import 'elevated_card.dart';
import '../misc/hyphenated_text.dart';
import '../misc/check_icon.dart';
import '../misc/campaign_state_pill.dart';

class CampaignCard extends StatelessWidget {
  const CampaignCard({
    super.key,
    required this.look,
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

  /// The campaign's name and picture. The card is themed in its brand
  /// colour.
  final CampaignLook look;

  /// Whether the user has already prayed for this group today. The Pray
  /// button then says so instead, and still opens the prayer, for anyone who
  /// wants to pray again.
  final bool prayedToday;

  /// What today's prayer is about ([TodaysEntry]), under the name while the
  /// campaign can be prayed.
  final Widget? today;

  /// Why the campaign no longer runs for this person ("Ended", "Finished",
  /// "No longer available"), or null while it does (decision D19). The card
  /// then says so and offers [onRemove] in place of Pray.
  final String? closedLabel;

  /// When the campaign starts ("Starts in 5 days"), or null once it has.
  /// The card then says so in place of Pray: there is nothing to pray yet.
  final String? startsLabel;

  /// Set when the person's prayer times in this ongoing campaign have all
  /// passed: the card says so and offers [onSignUpMore] and [onLeave] in
  /// place of Pray.
  final String? ranOutLabel;
  final VoidCallback? onSignUpMore;
  final VoidCallback? onLeave;
  final VoidCallback? onPray;
  final VoidCallback? onRemove;

  /// Offered, in place of [onRemove], on a campaign that has ended: opens its
  /// celebration, which can clear it from Home.
  final VoidCallback? onCelebrate;

  /// Offered on a campaign the person unsubscribed from: starts it again.
  final VoidCallback? onRejoin;

  /// Opens the share modal, which carries both the QR code and the
  /// device's share sheet.
  final VoidCallback? onShare;
  final VoidCallback? onDetails;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return CampaignTheme(
      brand: look.brandColor,
      child: Builder(builder: (context) => _card(context, l)),
    );
  }

  Widget _card(BuildContext context, AppStrings l) {
    return ElevatedAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: AppSpacing.xl,
        children: [
          HyphenatedText(look.name, style: AppTypography.h2),
          CampaignImage(look: look, size: 169.0),
          if (closedLabel == null && startsLabel == null && ranOutLabel == null)
            ?today,
          if (closedLabel case final label?) ...[
            CampaignStatePill.closed(label),
            if (onRejoin != null)
              ActionButton(
                label: l.rejoinCampaign,
                onPressed: onRejoin,
                color: ActionButtonColor.secondary,
              ),
            if (onCelebrate != null)
              ActionButton(
                label: l.seeHowItWent,
                onPressed: onCelebrate,
                color: ActionButtonColor.secondary,
              )
            else if (onRemove != null)
              ActionButton(
                label: l.removeCampaign,
                onPressed: onRemove,
                color: ActionButtonColor.white,
                isOutlined: true,
              ),
          ] else if (ranOutLabel case final label?) ...[
            CampaignStatePill.ranOut(label),
            if (onSignUpMore != null)
              ActionButton(
                label: l.signUpForMore,
                onPressed: onSignUpMore,
                color: ActionButtonColor.secondary,
              ),
            if (onLeave != null)
              ActionButton(
                label: l.leaveThisCampaign,
                onPressed: onLeave,
                color: ActionButtonColor.white,
                isOutlined: true,
              ),
          ] else if (startsLabel case final label?)
            CampaignStatePill.starts(label)
          else if (onPray != null)
            prayedToday
                // Muted, with a check: today's prayer is done.
                ? ActionButton.iconLabel(
                    label: l.prayedToday,
                    icon: CheckIcon(size: 16, color: context.palette.white),
                    onPressed: onPray,
                    color: ActionButtonColor.secondaryLight,
                  )
                : ActionButton(
                    label: l.pray,
                    onPressed: onPray,
                    color: ActionButtonColor.secondary,
                  ),
          // A Wrap (rather than a Row) so the action buttons reflow onto a
          // second line instead of overflowing when large font scales widen
          // their labels. Full width so spaceEvenly spreads them across the
          // card while they fit on one line.
          SizedBox(
            width: double.infinity,
            child: Wrap(
              alignment: WrapAlignment.spaceEvenly,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                if (onDetails != null)
                  IconLabelButton(
                    icon: const AppIcon(AppIconName.person),
                    label: l.details,
                    onPressed: onDetails,
                  ),
                if (onShare != null)
                  IconLabelButton(
                    icon: const AppIcon(AppIconName.share),
                    label: l.share,
                    onPressed: onShare,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
