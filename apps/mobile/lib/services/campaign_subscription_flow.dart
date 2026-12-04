import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/misc/action_modal.dart';
import '../components/misc/remove_campaign_modal.dart';
import '../components/misc/swap_campaign_modal.dart';
import '../strings/app_strings.dart';
import 'reminders_controller.dart';
import 'subscribed_campaigns_controller.dart';

/// Subscribes the user to a campaign, asking first. At the cap this opens
/// the swap modal instead, so every route into a new subscription — the browse
/// list, a group's details page, an `/app/<slug>` share link — goes through the
/// same confirmation and the same limit.
///
/// Returns true when the user is subscribed to [slug] by the time it finishes.
Future<bool> addCampaignFlow(
  BuildContext context, {
  required String slug,
  required String name,
  required String? imageUrl,
}) async {
  final l10n = AppStrings.of(context);
  final current = campaignsController.value;
  if (current.contains(slug)) return false;

  if (current.isFull) {
    final dropped = await showSwapCampaignModal(context, incomingName: name);
    if (dropped == null) return false;
    await removeCampaignAndReminders(dropped);
  } else {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (ctx) => ActionModal(
        message: l10n.addCampaignConfirm(name),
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

  final added = await addCampaign(
    SubscribedCampaign(slug: slug, name: name, imageUrl: imageUrl),
  );
  if (!added) return false;

  // No server yet: the subscription lives on the device only.
  return true;
}

/// Stops praying for a campaign, after confirming and naming the reminders
/// that go with it. Returns true when the user went through with it.
Future<bool> removeCampaignFlow(
  BuildContext context, {
  required String slug,
}) async {
  final group = campaignsController.value.bySlug(slug);
  if (group == null) return false;

  final confirmed = await showRemoveCampaignModal(
    context,
    name: group.name,
    reminderCount: remindersController.value?.forGroup(slug).length ?? 0,
  );
  if (!confirmed) return false;

  await removeCampaignAndReminders(slug);
  return true;
}

/// The cascade, shared by an outright removal and by a swap: drop the group's
/// reminders (which reschedules notifications), forget the subscription, and
/// tell the server. Reminders go first so a failure leaves the user with a
/// group they can still see rather than alarms for one they cannot.
Future<void> removeCampaignAndReminders(String slug) async {
  final group = campaignsController.value.bySlug(slug);
  if (group == null) return;
  await deleteRemindersForGroup(slug);
  await removeCampaign(slug);
  // No server yet: nothing to unsubscribe from remotely.
}
