import '../data/memory_cache.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../models/platform_links.dart';
import '../state/app_state.dart';
import 'campaign_names.dart';

/// Cache keys are exposed so a screen can peek the in-memory cache before its
/// first frame (see `CachedDataBuilder`); they must match what the fetches
/// below store under.
String campaignListCacheKey(String lang) => 'campaign-list-$lang';

String campaignDetailCacheKey(String slug, String lang) =>
    'campaign-detail-$slug-$lang';

/// Every campaign the user can browse.
Future<List<Campaign>> fetchCampaigns({
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(campaignListCacheKey(lang), () async {
    final campaigns = await app.campaignRepository.list(language: lang);
    publishCampaigns(campaigns);
    await app.campaigns.refreshFrom(campaigns);
    return campaigns;
  }, forceRefresh: forceRefresh);
}

/// One campaign's details.
Future<CampaignDetail> fetchCampaignDetail(
  String slug, {
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(
    campaignDetailCacheKey(slug, lang),
    () => app.campaignRepository.detail(slug, language: lang),
    forceRefresh: forceRefresh,
  );
}

/// Prayer.Tools' own links: where to give, privacy and terms.
Future<PlatformLinks> fetchPlatformLinks() =>
    cachedValue('platform-links', app.campaignRepository.platform);

/// Loads the campaign list at startup so names and brand colours are known
/// from the first frame.
Future<void> warmCampaignCaches({required String lang}) async {
  try {
    await fetchCampaigns(lang: lang);
  } catch (_) {
    // Screens load it again and show their own error.
  }
}
