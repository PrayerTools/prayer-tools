import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import 'sample/sample_repositories.dart';

/// Where campaigns come from.
///
/// The app reads campaigns only through this interface. For now it is backed
/// by bundled sample data ([SampleCampaignRepository]); the real
/// prayer.tools client replaces it here when the data layer is designed.
abstract interface class CampaignRepository {
  /// Every campaign the user can browse.
  Future<List<Campaign>> list({required String language});

  /// One campaign's details: its landing and about pages.
  Future<CampaignDetail> detail(String slug, {required String language});
}

/// Where each day's prayer content comes from.
abstract interface class PrayerContentRepository {
  /// One day's prayer content for [slug], as the raw JSON body. Raw, so a
  /// saved prayer can keep an exact copy on the device.
  Future<String> dayBody({
    required String slug,
    required DateTime date,
    required String language,
  });

  /// How many people are praying right now, or null when unknown.
  Future<int?> prayingNow();

  /// Records a finished prayer session. Sample data: logs only.
  Future<void> reportSession({
    required String slug,
    required DateTime date,
    required Map<String, dynamic> report,
  });
}

/// The campaign source in use.
CampaignRepository campaignRepository = SampleCampaignRepository();

/// The prayer content source in use.
PrayerContentRepository prayerContentRepository =
    SamplePrayerContentRepository();
