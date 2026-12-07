import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../strings/app_strings.dart';
import '../../services/campaign_subscription_flow.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import 'action_button.dart';

/// Adds or removes a campaign from the user's subscriptions. Shown on the
/// group's details page, which is where every add route lands — including the
/// `/app/<slug>` share link.
///
/// At the cap the button stays live: [addCampaignFlow] answers with the swap
/// modal rather than a dead end.
class SubscribeCampaignButton extends StatelessWidget {
  const SubscribeCampaignButton({
    super.key,
    required this.campaign,
    this.onAdded,
  });

  final Campaign campaign;

  /// Fires after the user successfully subscribes. The wizard uses this to pop
  /// back with its selection made.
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
        return Semantics(
          hint: subscribed ? l10n.deselect : null,
          child: ActionButton.fullWidth(
            label: subscribed ? l10n.selected : l10n.select,
            onPressed: () async {
              if (subscribed) {
                await removeCampaignFlow(context, slug: campaign.slug);
                return;
              }
              final added = await addCampaignFlow(context, campaign);
              if (added) onAdded?.call();
            },
            color: subscribed
                ? ActionButtonColor.white
                : ActionButtonColor.secondary,
            isOutlined: subscribed,
          ),
        );
      },
    );
  }
}
