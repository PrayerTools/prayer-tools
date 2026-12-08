import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../buttons/action_button.dart';
import 'action_modal.dart';

/// Confirms that the user wants to stop praying for a campaign, naming the
/// prayer times that go with it. Removing is not undoable in-app — it deletes
/// those times and leaves the campaign on the server — so the count is spelled
/// out rather than left for the user to remember.
///
/// [lastTime]: asked because the user is deleting the campaign's last prayer
/// time, which a followed campaign can't be without.
///
/// Returns true when the user confirms.
Future<bool> showRemoveCampaignModal(
  BuildContext context, {
  required String name,
  required int prayerTimeCount,
  bool lastTime = false,
}) async {
  final l10n = AppStrings.of(context);
  final message = [
    if (lastTime) l10n.lastPrayerTimeIntro(name),
    l10n.removeCampaignTitle(name),
    if (prayerTimeCount > 0 && !lastTime)
      l10n.removeCampaignPrayerTimes(prayerTimeCount),
    l10n.removeCampaignBody,
  ].join('\n\n');

  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => ActionModal(
      message: message,
      // Cancel is deliberately the *trailing* button: ButtonBarWrap treats
      // trailing as the primary action, giving it the right-hand slot side by
      // side and the top slot once the labels are long enough to stack. For a
      // destructive confirm the safe choice is the one that should sit there,
      // and the solid white fill makes it read as the default.
      actionButtons: [
        ActionButton(
          label: l10n.stopPraying,
          onPressed: () => Navigator.of(ctx).pop(true),
          color: ActionButtonColor.secondaryLight,
          isOutlined: true,
        ),
        ActionButton(
          label: l10n.cancel,
          onPressed: () => Navigator.of(ctx).pop(false),
          color: ActionButtonColor.white,
        ),
      ],
    ),
  );
  return confirmed == true;
}
