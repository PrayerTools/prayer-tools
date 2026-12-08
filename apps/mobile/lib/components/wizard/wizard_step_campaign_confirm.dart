import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../buttons/button_bar_wrap.dart';
import '../cards/campaign_card.dart';
import '../misc/campaign_image.dart';
import '../misc/hyphenated_text.dart';
import '../misc/titles.dart';
import 'wizard_step_layout.dart';

class WizardStepCampaignConfirm extends StatelessWidget {
  const WizardStepCampaignConfirm({super.key, required this.controller});

  final WizardController controller;

  Future<void> _onContinue(BuildContext context) =>
      controller.confirmCandidateCampaign();

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final g = controller.candidateCampaign;
    if (g == null) {
      return const SizedBox.shrink();
    }
    return WizardStepLayout(
      content: [
        H1(l.wizardConfirmCampaignTitle(g.name), textAlign: TextAlign.center),
        const SizedBox(height: AppSpacing.lg),
        HyphenatedText(
          l.wizardConfirmCampaignBody,
          style: AppTypography.bodyMedium,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xl),
        CampaignCard(look: CampaignLook.of(g)),
      ],
      actions: (maxWidth) => ButtonBarWrap(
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
    );
  }
}
