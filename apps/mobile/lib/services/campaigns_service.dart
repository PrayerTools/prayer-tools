import '../data/memory_cache.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../models/campaign_stats.dart';
import '../models/platform_links.dart';
import '../state/app_state.dart';
import 'campaign_names.dart';

/// Cache keys are exposed so a screen can peek the in-memory cache before its
/// first frame (see `CachedDataBuilder`); they must match what the fetches
/// below store under.
String campaignListCacheKey(String lang) => 'campaign-list-$lang';

String campaignDetailCacheKey(String slug, String lang) =>
    'campaign-detail-$slug-$lang';

String campaignStatsCacheKey(String slug, String lang) =>
    'campaign-stats-$slug-$lang';

/// When each language's campaign list was last loaded this session.
final Map<String, DateTime> _campaignsLoadedAt = {};

/// Every campaign the user can browse.
Future<List<Campaign>> fetchCampaigns({
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(campaignListCacheKey(lang), () async {
    final campaigns = await app.campaignRepository.list(language: lang);
    _campaignsLoadedAt[lang] = DateTime.now();
    publishCampaigns(campaigns);
    await app.campaigns.refreshFrom(campaigns);
    return campaigns;
  }, forceRefresh: forceRefresh);
}

/// How old the campaign list may get before coming back to the app loads it
/// again. Loading it fetches every listed site and campaign page, so a quick
/// look at another app doesn't trigger it.
const Duration campaignListMaxAge = Duration(minutes: 5);

/// Loads the campaign list again when it is older than [maxAge], so a
/// campaign published, relaunched or ended while the app stayed open shows
/// up. Open lists hear about the new list through the memory cache. A failed
/// load keeps the list already shown.
Future<void> refreshCampaignsIfStale({
  required String lang,
  Duration maxAge = campaignListMaxAge,
}) async {
  final loaded = _campaignsLoadedAt[lang];
  if (loaded != null && DateTime.now().difference(loaded) < maxAge) return;
  try {
    await fetchCampaigns(lang: lang, forceRefresh: true);
  } catch (_) {
    // Offline or the server failed: the screens keep what they have.
  }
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

/// One campaign's stats page.
Future<CampaignStats> fetchCampaignStats(
  String slug, {
  required String lang,
  bool forceRefresh = false,
}) {
  return cachedValue(
    campaignStatsCacheKey(slug, lang),
    () => app.campaignRepository.stats(slug, language: lang),
    forceRefresh: forceRefresh,
  );
}

/// Prayer.Tools' own links: where to give, privacy and terms.
Future<PlatformLinks> fetchPlatformLinks({bool forceRefresh = false}) =>
    cachedValue(
      'platform-links',
      app.campaignRepository.platform,
      forceRefresh: forceRefresh,
    );

/// Loads the campaign list at startup so names and brand colours are known
/// from the first frame.
Future<void> warmCampaignCaches({required String lang}) async {
  try {
    await fetchCampaigns(lang: lang);
  } catch (_) {
    // Screens load it again and show their own error.
  }
}
