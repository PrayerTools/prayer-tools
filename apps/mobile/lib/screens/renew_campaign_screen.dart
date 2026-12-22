import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../components/buttons/action_button.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/close_icon.dart';
import '../components/misc/hyphenated_text.dart';
import '../layouts/page_scaffold.dart';
import '../services/campaign_renewal.dart';
import '../services/campaign_subscription_flow.dart';
import '../state/subscribed_campaigns.dart';
import '../strings/app_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';

/// Asks, full screen, whether to sign up for more prayer times in an
/// ongoing campaign whose prayer times have all passed, or to leave it.
/// Shown once by itself for each time they run out ([markRenewPrompted]);
/// after that the campaign's card on Home carries the same two actions.
Future<void> showRenewCampaign(
  BuildContext context,
  RanOutCampaign ranOut,
) async {
  unawaited(markRenewPrompted(ranOut));
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => RenewCampaignScreen(group: ranOut.group),
    ),
  );
}

const _promptedKey = 'renew_prompted';
final _prefs = SharedPreferencesAsync();
Set<String> _prompted = {};

String _promptKey(RanOutCampaign r) =>
    '${r.group.slug}@${r.at.toUtc().toIso8601String()}';

/// Loads which run-outs have had their full-screen prompt.
Future<void> loadRenewPrompted() async =>
    _prompted = (await _prefs.getStringList(_promptedKey))?.toSet() ?? {};

/// Whether [r]'s prompt has been shown. A campaign that runs out again
/// later, after new prayer times, asks again.
bool renewPrompted(RanOutCampaign r) => _prompted.contains(_promptKey(r));

Future<void> markRenewPrompted(RanOutCampaign r) async {
  _prompted = {..._prompted, _promptKey(r)};
  await _prefs.setStringList(_promptedKey, _prompted.toList());
}

class RenewCampaignScreen extends StatelessWidget {
  const RenewCampaignScreen({super.key, required this.group});

  final SubscribedCampaign group;

  @override
  Widget build(BuildContext context) {
    final look = CampaignLook.known(
      group.slug,
      name: group.name,
      imageUrl: group.imageUrl,
    );
    return CampaignTheme(
      brand: look.brandColor,
      child: Builder(builder: (context) => _screen(context, look)),
    );
  }

  Widget _screen(BuildContext context, CampaignLook look) {
    final l = AppStrings.of(context);
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: PageContainer(
                  maxWidth: 520,
                  child: Column(
                    spacing: AppSpacing.xl,
                    children: [
                      CampaignImage(look: look, size: 160),
                      Semantics(
                        header: true,
                        child: HyphenatedText(
                          l.renewTitle(group.name),
                          style: AppTypography.h2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      HyphenatedText(
                        l.renewBody,
                        style: AppTypography.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      ActionButton.fullWidth(
                        label: l.signUpForMore,
                        onPressed: () async {
                          final saved = await signUpForMoreFlow(
                            context,
                            group.slug,
                          );
                          if (saved && context.mounted) {
                            Navigator.of(context).pop();
                          }
                        },
                      ),
                      ActionButton.fullWidth(
                        label: l.leaveThisCampaign,
                        color: ActionButtonColor.white,
                        isOutlined: true,
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await leaveRanOutCampaignFlow(context, group.slug);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: IconButton(
                icon: CloseIcon(color: p.text),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
