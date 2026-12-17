import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../services/campaign_names.dart';
import '../../state/app_state.dart';
import '../../strings/app_strings.dart';
import '../buttons/action_button.dart';
import 'action_modal.dart';
import 'share_campaign_modal.dart';

/// The Amens after which the person is asked to share, once each per
/// campaign, as on the website.
const _milestones = [3, 7];

const _promptedKey = 'share_prompted';

/// After an Amen: on the campaign's 3rd and 7th on this phone, asks the
/// person to invite others to pray for it, unless the site has share
/// prompts turned off. Each is asked at most once per campaign. Returns
/// whether it asked.
Future<bool> maybePromptShare(BuildContext context, String campaignKey) async {
  final campaign = knownCampaign(campaignKey);
  if (campaign == null || !campaign.sharePrompts) return false;
  final count = await app.prayer.amenCount(campaignKey);
  final due = _milestones.lastWhere((m) => count >= m, orElse: () => 0);
  if (due == 0) return false;
  final prefs = SharedPreferencesAsync();
  final prompted = (await prefs.getStringList(_promptedKey))?.toSet() ?? {};
  final key = '$campaignKey#$due';
  if (prompted.contains(key)) return false;
  await prefs.setStringList(_promptedKey, [...prompted, key]);
  if (!context.mounted) return false;
  await showSharePrompt(context, slug: campaignKey, name: campaign.name);
  return true;
}

/// Asks the person to invite others to pray for [name], and opens the
/// share modal when they agree.
Future<void> showSharePrompt(
  BuildContext context, {
  required String slug,
  required String name,
}) async {
  final l = AppStrings.of(context);
  final share = await showDialog<bool>(
    context: context,
    builder: (ctx) => ActionModal(
      message: l.sharePromptBody(name),
      actionButtons: [
        ActionButton(
          label: l.notNow,
          onPressed: () => Navigator.of(ctx).pop(false),
          color: ActionButtonColor.white,
        ),
        ActionButton(
          label: l.share,
          onPressed: () => Navigator.of(ctx).pop(true),
          color: ActionButtonColor.secondaryLight,
          isOutlined: true,
        ),
      ],
    ),
  );
  if (share == true && context.mounted) {
    await shareCampaign(context, slug: slug, name: name);
  }
}
