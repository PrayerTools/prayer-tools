import 'package:mobile_prayer_tools/components/buttons/action_button.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../services/wizard_controller.dart';
import '../../theme/app_spacing.dart';
import '../misc/titles.dart';
import '../widgets/campaigns_list.dart';

class WizardStepCampaigns extends StatelessWidget {
  const WizardStepCampaigns({super.key, required this.controller});

  final WizardController controller;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    // The keyboard overlays this step (resizeToAvoidBottomInset is off on the
    // wizard Scaffold) so the title and search field stay put while typing;
    // matching bottom padding lets the results scroll clear of the keyboard.
    final keyboardInset = MediaQuery.viewInsetsOf(context).bottom;
    return PageContainer(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          H1(l.wizardChooseCampaignTitle, textAlign: TextAlign.center),
          Expanded(
            child: CampaignsList(
              onSelect: controller.proposeCampaign,
              // Signed up from the campaign's details page: that sheet
              // asked for the prayer time, so onboarding is done.
              onSelectionConfirmed: (campaign) =>
                  controller.complete(context, signedUpTo: campaign.slug),
              listBottomPadding: keyboardInset + AppSpacing.lg,
            ),
          ),
          Row(
            mainAxisAlignment: MainAxisAlignment.start,
            children: [
              // Skip finishes onboarding without a campaign; one can be
              // added later from the Campaigns tab.
              ActionButton(
                label: l.skip,
                onPressed: () => controller.complete(context),
                isOutlined: true,
                color: ActionButtonColor.white,
              ),
            ],
          ),
        ],
      ),
    );
  }
}
