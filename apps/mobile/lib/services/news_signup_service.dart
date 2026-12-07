import 'dart:developer' as developer;

import '../components/widgets/news_signup.dart';
import 'subscribed_campaigns_controller.dart';

/// News signup is shown but not sent anywhere yet: there is no server behind
/// the app until the data layer is designed. Logs what would have been sent.
Future<void> submitNewsSignup(NewsSignupData data) async {
  await Future<void>.delayed(const Duration(milliseconds: 400));
  developer.log(
    'news signup not sent (no server yet): '
    'campaign=${activeCampaign?.slug ?? ''} '
    'prayerToolsUpdates=${data.wantsPrayerToolsUpdates} '
    'campaignUpdates=${data.wantsCampaignUpdates}',
    name: 'news_signup_service',
  );
}
