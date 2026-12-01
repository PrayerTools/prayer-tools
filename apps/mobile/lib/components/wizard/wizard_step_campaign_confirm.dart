import 'package:mobile_prayer_tools/layouts/fill_viewport_scroll_view.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../services/subscribed_campaigns_controller.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../cards/campaign_card.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';

class WizardStepCampaignConfirm extends StatelessWidget {
  const WizardStepCampaignConfirm({super.key, required this.controller});

  final WizardController controller;

  Future<void> _onContinue(BuildContext context) async {
    final g = controller.candidateCampaign;
    if (g == null) return;
    await addCampaign(
      SubscribedCampaign(slug: g.slug, name: g.name, imageUrl: g.imageUrl),
    );
    controller.next();
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final g = controller.candidateCampaign;
    if (g == null) {
      return const SizedBox.shrink();
    }
    return PageContainer(
      child: FillViewportScrollView(
        builder: (context, maxWidth) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                H1(
                  l.wizardConfirmCampaignTitle(g.name),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.lg),
                HyphenatedText(
                  l.wizardConfirmCampaignBody,
                  style: AppTypography.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xl),
                CampaignCard(name: g.name, imageUrl: g.imageUrl),
                const SizedBox(height: AppSpacing.xxl),
              ],
            ),
            ButtonBarWrap(
              maxWidth: maxWidth,
              leading: ActionButton(
                label: l.back,
                color: ActionButtonColor.white,
                isOutlined: true,
                onPressed: controller.cancelCampaignSelection,
              ),
              trailing: ActionButton(
                label: l.continueLabel,
                color: ActionButtonColor.secondary,
                onPressed: () => _onContinue(context),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
