import 'package:flutter/foundation.dart';
import 'package:flutter/painting.dart' show Color;

import '../models/campaign.dart';
import 'locale_controller.dart';
import 'subscribed_campaigns_controller.dart';

/// slug → name, per language code.
final Map<String, Map<String, String>> _names = <String, Map<String, String>>{};

/// slug → brand colour, for campaigns that set one.
final Map<String, Color> _brands = <String, Color>{};

/// Bumped whenever a name or brand is learned, so anything showing one by slug
/// can rebuild.
final ValueNotifier<int> campaignNamesChanged = ValueNotifier<int>(0);

/// The name of campaign [slug], from what the app has already loaded — never a
/// request. Falls back to the name saved with the user's own subscriptions.
String? campaignNameFor(String slug, {String? lang}) {
  if (slug.isEmpty) return null;
  final code = lang ?? localeController.value.languageCode;
  final inLang = _names[code]?[slug];
  if (inLang != null) return inLang;
  for (final names in _names.values) {
    final name = names[slug];
    if (name != null) return name;
  }
  return campaignsController.value.bySlug(slug)?.name;
}

/// Campaign [slug]'s brand colour, or null to use the app's own orange.
Color? campaignBrandFor(String? slug) => slug == null ? null : _brands[slug];

/// slug → the campaign as last listed.
final Map<String, Campaign> _campaigns = <String, Campaign>{};

/// Campaign [slug] as the list last loaded it — never a request. Null before
/// the list has loaded.
Campaign? knownCampaign(String? slug) => slug == null ? null : _campaigns[slug];

/// Every campaign the list last loaded.
Iterable<Campaign> knownCampaigns() => _campaigns.values;

/// Records every campaign's name and brand colour. Called from the list fetch.
void publishCampaigns(String lang, Iterable<Campaign> campaigns) {
  var changed = false;
  for (final c in campaigns) {
    _campaigns[c.slug] = c;
    final brand = c.brandColor;
    if (brand != null && _brands[c.slug] != brand) {
      _brands[c.slug] = brand;
      changed = true;
    }
  }
  publishCampaignNames(lang, [for (final c in campaigns) (c.slug, c.name)]);
  if (changed) campaignNamesChanged.value++;
}

/// Records the names in [entries] (slug, name) as [lang]'s.
void publishCampaignNames(
  String lang,
  Iterable<(String slug, String name)> entries,
) {
  final names = _names.putIfAbsent(lang, () => <String, String>{});
  var changed = false;
  for (final (slug, name) in entries) {
    if (slug.isEmpty || name.isEmpty || names[slug] == name) continue;
    names[slug] = name;
    changed = true;
  }
  if (changed) campaignNamesChanged.value++;
}
