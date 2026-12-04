import '../data/memory_cache.dart';
import '../data/repositories.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import 'campaign_names.dart';
import 'subscribed_campaigns_controller.dart';

/// Cache keys are exposed so a screen can peek the in-memory cache before its
/// first frame (see `CachedDataBuilder`); they must match what the fetches
/// below store under.
String campaignListCacheKey(String lang) => 'campaign-list-$lang';

String campaignDetailCacheKey(String slug, String lang) =>
    'campaign-detail-$slug-$lang';

/// Every campaign the user can browse, from [campaignRepository].
Future<List<Campaign>> fetchCampaigns({
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(campaignListCacheKey(lang), () async {
    final campaigns = await campaignRepository.list(language: lang);
    publishCampaigns(lang, campaigns);
    refreshSubscribedPhotos([for (final c in campaigns) (c.slug, c.imageUrl)]);
    return campaigns;
  }, forceRefresh: forceRefresh);
}

/// One campaign's profile, from [campaignRepository].
Future<CampaignDetail> fetchCampaignDetail(
  String slug, {
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(campaignDetailCacheKey(slug, lang), () async {
    final detail = await campaignRepository.detail(slug, language: lang);
    publishCampaignNames(lang, [(detail.slug, detail.name)]);
    return detail;
  }, forceRefresh: forceRefresh);
}

/// Loads the campaign list at startup so names and brand colours are known
/// from the first frame.
Future<void> warmCampaignCaches({required String lang}) async {
  try {
    await fetchCampaigns(lang: lang);
  } catch (_) {
    // Screens load it again and show their own error.
  }
}
