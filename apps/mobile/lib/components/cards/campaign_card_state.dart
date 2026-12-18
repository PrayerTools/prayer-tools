import 'package:material_ui/material_ui.dart';

import '../../services/campaign_format.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';

/// Where a campaign stands for the person, and what its [CampaignCard] or
/// [CampaignTile] offers there. Each action left null drops its button.
class CampaignCardState {
  const CampaignCardState({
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

  /// Whether there is something to pray now: the campaign runs, has started
  /// and still has prayer times for this person.
  bool get canPray =>
      closedLabel == null && startsLabel == null && ranOutLabel == null;
}

/// What Home does with each campaign a person follows, shared by the carousel
/// and the grid so their cards offer the same things. Each action left null
/// drops its button.
class FollowedCampaignActions {
  const FollowedCampaignActions({
    this.ranOut = const {},
    this.onPray,
    this.onRemove,
    this.onCelebrate,
    this.onRejoin,
    this.onSignUpMore,
    this.onLeave,
    this.onDetails,
    this.onShare,
  });

  /// The ongoing campaigns whose prayer times have all passed: their cards
  /// offer [onSignUpMore] and [onLeave] in place of Pray.
  final Set<String> ranOut;
  final ValueChanged<SubscribedCampaign>? onPray;

  /// Offered on a campaign that no longer runs for this person.
  final ValueChanged<SubscribedCampaign>? onRemove;

  /// Opens an ended campaign's celebration, offered on its card.
  final ValueChanged<SubscribedCampaign>? onCelebrate;

  /// Starts a campaign again after the person unsubscribed from its site.
  final ValueChanged<SubscribedCampaign>? onRejoin;
  final ValueChanged<SubscribedCampaign>? onSignUpMore;
  final ValueChanged<SubscribedCampaign>? onLeave;
  final ValueChanged<SubscribedCampaign>? onDetails;
  final ValueChanged<SubscribedCampaign>? onShare;

  /// [group]'s card as of [now].
  CampaignCardState stateOf(
    SubscribedCampaign group,
    AppStrings l,
    DateTime now,
  ) {
    VoidCallback? bind(ValueChanged<SubscribedCampaign>? action) =>
        action == null ? null : () => action(group);
    final labels = followedCampaignLabels(l, group, now);
    return CampaignCardState(
      closedLabel: labels.closed,
      startsLabel: labels.starts,
      ranOutLabel: ranOut.contains(group.slug) ? l.prayerTimesEnded : null,
      onSignUpMore: bind(onSignUpMore),
      onLeave: bind(onLeave),
      onPray: bind(onPray),
      onRemove: bind(onRemove),
      onCelebrate: group.hasEnded ? bind(onCelebrate) : null,
      onRejoin: group.isUnsubscribed ? bind(onRejoin) : null,
      onDetails: bind(onDetails),
      onShare: bind(onShare),
    );
  }
}
