import 'package:flutter/foundation.dart' show ValueNotifier;
import 'package:flutter/painting.dart' show Color;

import '../models/campaign.dart';

/// slug → brand colour, for campaigns that set one.
final Map<String, Color> _brands = <String, Color>{};

/// Campaign [slug]'s brand colour, or null to use the app's own orange.
Color? campaignBrandFor(String? slug) => slug == null ? null : _brands[slug];

/// slug → the campaign as last listed.
final Map<String, Campaign> _campaigns = <String, Campaign>{};

/// Campaign [slug] as the list last loaded it — never a request. Null before
/// the list has loaded.
Campaign? knownCampaign(String? slug) => slug == null ? null : _campaigns[slug];

/// Every campaign the list last loaded.
Iterable<Campaign> knownCampaigns() => _campaigns.values;

/// Counts each [publishCampaigns], for views that read [knownCampaign] and
/// must look again once the list has loaded.
final ValueNotifier<int> campaignsPublished = ValueNotifier(0);

/// Records every campaign and its brand colour. Called from the list fetch.
void publishCampaigns(Iterable<Campaign> campaigns) {
  for (final c in campaigns) {
    _campaigns[c.slug] = c;
    if (c.brandColor case final brand?) _brands[c.slug] = brand;
  }
  campaignsPublished.value++;
}
