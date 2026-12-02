import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Shared state for the "referred" campaign slug — the campaign a user came in
/// for via a "Pray on the app" link.
///
/// Written by an incoming deep link (`/app/<slug>`, see router.dart) when
/// onboarding isn't finished. (DOXA also read the Play install referrer;
/// that is left out for now.)
///
/// Read once by the onboarding wizard, which auto-selects the campaign and then
/// clears it (see wizard_controller.dart).
const _referredSlugKey = 'referred_campaign_slug';

final ValueNotifier<String?> referredCampaignController =
    ValueNotifier<String?>(null);

Future<void> loadReferredCampaign() async {
  final prefs = SharedPreferencesAsync();
  final slug = await prefs.getString(_referredSlugKey);
  referredCampaignController.value = slug;
  debugPrint('[deferred] loaded referred campaign slug=${slug ?? '(none)'}');
}

Future<void> setReferredCampaign(String slug) async {
  if (slug.isEmpty) return;
  referredCampaignController.value = slug;
  final prefs = SharedPreferencesAsync();
  await prefs.setString(_referredSlugKey, slug);
  debugPrint('[deferred] set referred campaign slug="$slug"');
}

Future<void> clearReferredCampaign() async {
  referredCampaignController.value = null;
  final prefs = SharedPreferencesAsync();
  await prefs.remove(_referredSlugKey);
  debugPrint('[deferred] cleared referred campaign');
}
