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
import 'campaign_card_state.dart';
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
    this.state = const CampaignCardState(),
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

  /// Where the campaign stands, and what the card offers there.
  final CampaignCardState state;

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
          if (state.canPray) ?today,
          if (state.closedLabel case final label?) ...[
            CampaignStatePill.closed(label),
            if (state.onRejoin != null)
              ActionButton(
                label: l.rejoinCampaign,
                onPressed: state.onRejoin,
                color: ActionButtonColor.secondary,
              ),
            if (state.onCelebrate != null)
              ActionButton(
                label: l.seeHowItWent,
                onPressed: state.onCelebrate,
                color: ActionButtonColor.secondary,
              )
            else if (state.onRemove != null)
              ActionButton(
                label: l.removeCampaign,
                onPressed: state.onRemove,
                color: ActionButtonColor.white,
                isOutlined: true,
              ),
          ] else if (state.ranOutLabel case final label?) ...[
            CampaignStatePill.ranOut(label),
            if (state.onSignUpMore != null)
              ActionButton(
                label: l.signUpForMore,
                onPressed: state.onSignUpMore,
                color: ActionButtonColor.secondary,
              ),
            if (state.onLeave != null)
              ActionButton(
                label: l.leaveThisCampaign,
                onPressed: state.onLeave,
                color: ActionButtonColor.white,
                isOutlined: true,
              ),
          ] else if (state.startsLabel case final label?)
            CampaignStatePill.starts(label)
          else if (state.onPray != null)
            prayedToday
                // Muted, with a check: today's prayer is done.
                ? ActionButton.iconLabel(
                    label: l.prayedToday,
                    icon: CheckIcon(size: 16, color: context.palette.white),
                    onPressed: state.onPray,
                    color: ActionButtonColor.secondaryLight,
                  )
                : ActionButton(
                    label: l.pray,
                    onPressed: state.onPray,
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
                if (state.onDetails != null)
                  IconLabelButton(
                    icon: const AppIcon(AppIconName.person),
                    label: l.details,
                    onPressed: state.onDetails,
                  ),
                if (state.onShare != null)
                  IconLabelButton(
                    icon: const AppIcon(AppIconName.share),
                    label: l.share,
                    onPressed: state.onShare,
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
