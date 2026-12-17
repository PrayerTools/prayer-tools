import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../strings/app_strings.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../theme/app_spacing.dart';
import 'action_button.dart';

/// Signs the user up to a campaign, or stops them praying for it. Shown on
/// the campaign's details page, which is where every add route lands —
/// including the `/app/<slug>` share link. Signing up asks for a prayer time
/// ([addCampaignFlow]); once followed, a second button opens the person's
/// prayer times.
class SubscribeCampaignButton extends StatelessWidget {
  const SubscribeCampaignButton({
    super.key,
    required this.campaign,
    this.onAdded,
  });

  final Campaign campaign;

  /// Fires after the user successfully subscribes. The wizard uses this to pop
  /// back with its selection made, and says they are signed up once
  /// onboarding has ended.
  final VoidCallback? onAdded;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: app.campaigns.state,
      builder: (context, groups, _) {
        final subscribed = groups.contains(campaign.slug);
        // Selected, the label says so ("Selected" rather than "Deselect");
        // screen readers still hear what a tap does.
        final button = Semantics(
          hint: subscribed ? l10n.deselect : null,
          child: ActionButton.fullWidth(
            label: subscribed ? l10n.selected : l10n.select,
            onPressed: () async {
              if (subscribed) {
                await removeCampaignFlow(context, slug: campaign.slug);
                return;
              }
              final added = await addCampaignFlow(
                context,
                campaign,
                confirm: onAdded == null,
              );
              if (added) onAdded?.call();
            },
            color: subscribed
                ? ActionButtonColor.white
                : ActionButtonColor.secondary,
            isOutlined: subscribed,
          ),
        );
        if (!subscribed) return button;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppSpacing.md,
          children: [
            button,
            ActionButton.fullWidth(
              label: l10n.yourPrayerTimes,
              onPressed: () => context.push('/prayer-times'),
              color: ActionButtonColor.secondary,
            ),
          ],
        );
      },
    );
  }
}
