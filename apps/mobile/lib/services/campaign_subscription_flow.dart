import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/misc/action_modal.dart';
import '../components/misc/remove_campaign_modal.dart';
import '../components/misc/swap_campaign_modal.dart';
import '../models/campaign.dart';
import '../strings/app_strings.dart';
import '../state/app_state.dart';

/// Subscribes the user to a campaign, asking first. At the cap this opens
/// the swap modal instead, so every route into a new subscription — the browse
/// list, a campaign's details page, an `/app/<slug>` share link — goes
/// through the same confirmation and the same limit.
///
/// Returns true when the user follows [campaign] by the time it finishes.
Future<bool> addCampaignFlow(BuildContext context, Campaign campaign) async {
  final l10n = AppStrings.of(context);
  final current = app.campaigns.value;
  if (current.contains(campaign.slug)) return false;

  if (current.isFull) {
    final dropped = await showSwapCampaignModal(
      context,
      incomingName: campaign.name,
    );
    if (dropped == null) return false;
    await removeCampaignAndPrayerTimes(dropped);
  } else {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ActionModal(
        message: l10n.addCampaignConfirm(campaign.name),
        actionButtons: [
          ActionButton(
            label: l10n.no,
            onPressed: () => Navigator.of(ctx).pop(false),
            color: ActionButtonColor.white,
          ),
          ActionButton(
            label: l10n.yes,
            onPressed: () => Navigator.of(ctx).pop(true),
            color: ActionButtonColor.secondaryLight,
            isOutlined: true,
          ),
        ],
      ),
    );
    if (confirmed != true) return false;
  }

  final added = await app.campaigns.follow(campaign);
  if (added) unawaited(app.content.storeAhead());
  return added;
}

/// Stops praying for a campaign, after confirming and naming the reminders
/// that go with it. Returns true when the user went through with it.
Future<bool> removeCampaignFlow(
  BuildContext context, {
  required String slug,
}) async {
  final group = app.campaigns.value.bySlug(slug);
  if (group == null) return false;

  final confirmed = await showRemoveCampaignModal(
    context,
    name: group.name,
    reminderCount: app.prayerTimes.forCampaign(slug).length,
  );
  if (!confirmed) return false;

  await removeCampaignAndPrayerTimes(slug);
  return true;
}

/// The cascade, shared by an outright removal and by a swap: drop the
/// campaign's prayer times (which reschedules notifications), then stop
/// following it. Prayer times go first so a failure leaves the user with a
/// campaign they can still see rather than alarms for one they cannot.
Future<void> removeCampaignAndPrayerTimes(String slug) async {
  if (!app.campaigns.value.contains(slug)) return;
  await app.prayerTimes.removeForCampaign(slug);
  await app.campaigns.unfollow(slug);
}
