import '../../models/campaign.dart';
import '../../services/campaigns_service.dart';
import '../../services/locale_controller.dart';
import '../../services/subscribed_campaigns_controller.dart';
import '../../services/wizard_completion_controller.dart';

/// Debug only: skips onboarding as if the user had finished it praying for
/// the first two sample campaigns, so the main screens can be checked straight
/// away. Used by the Debug screen and the `/debug/skip-onboarding` link.
Future<void> skipOnboardingWithSampleCampaigns() async {
  final campaigns = await fetchCampaigns(
    lang: localeController.value.languageCode,
  );
  // Live campaigns, so there is a prayer to open today.
  final live = campaigns.where((c) => c.state == CampaignState.active);
  for (final c in live.take(2)) {
    await addCampaign(
      SubscribedCampaign(slug: c.slug, name: c.name, imageUrl: c.imageUrl),
    );
  }
  await markWizardCompleted();
}
