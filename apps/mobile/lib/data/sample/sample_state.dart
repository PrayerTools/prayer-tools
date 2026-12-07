import '../../models/campaign.dart';
import '../../services/campaigns_service.dart';
import '../../services/locale_controller.dart';
import '../../services/wizard_completion_controller.dart';
import '../../state/app_state.dart';

/// Debug only: skips onboarding as if the user had finished it praying for
/// the first two live campaigns, so the main screens can be checked straight
/// away. Used by the Debug screen and the `/debug/skip-onboarding` link.
Future<void> skipOnboardingWithSampleCampaigns() async {
  final campaigns = await fetchCampaigns(
    lang: localeController.value.languageCode,
  );
  // Live campaigns, so there is a prayer to open today.
  final live = campaigns.where((c) => c.state == CampaignState.active);
  for (final c in live.take(2)) {
    await app.campaigns.follow(c);
  }
  await markWizardCompleted();
  await app.onboardingEnded();
}
