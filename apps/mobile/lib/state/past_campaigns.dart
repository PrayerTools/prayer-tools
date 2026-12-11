import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A campaign behind the person, as `GET /v1/me/subscriptions` lists it in a
/// site's `past`: one that ended, or that they left, with what they prayed.
@immutable
class PastCampaign {
  const PastCampaign({
    required this.siteSlug,
    required this.siteName,
    required this.campaignSlug,
    required this.campaignId,
    required this.name,
    required this.ended,
    required this.prayers,
    required this.minutes,
  });

  /// One entry of a site's `past`, from the site the pull listed it under.
  factory PastCampaign.fromApi(
    Map<String, dynamic> site,
    Map<String, dynamic> json,
  ) => PastCampaign(
    siteSlug: site['slug'] as String,
    siteName: site['name'] as String? ?? '',
    campaignSlug: json['slug'] as String,
    campaignId: json['id'] as String,
    name: json['name'] as String? ?? '',
    ended: json['status'] == 'ended',
    prayers: (json['prayers'] as num?)?.toInt() ?? 0,
    minutes: (json['minutes'] as num?)?.toInt() ?? 0,
  );

  factory PastCampaign._fromStored(Map<String, dynamic> json) => PastCampaign(
    siteSlug: json['site'] as String,
    siteName: json['siteName'] as String? ?? '',
    campaignSlug: json['campaign'] as String,
    campaignId: json['id'] as String,
    name: json['name'] as String? ?? '',
    ended: json['ended'] as bool? ?? false,
    prayers: json['prayers'] as int? ?? 0,
    minutes: json['minutes'] as int? ?? 0,
  );

  final String siteSlug;
  final String siteName;
  final String campaignSlug;
  final String campaignId;
  final String name;

  /// The campaign itself has ended (rather than the person having left it).
  final bool ended;
  final int prayers;
  final int minutes;

  /// The campaign's key, `<site>~<campaign>`, as the rest of the app keys
  /// campaigns.
  String get key => '$siteSlug~$campaignSlug';

  Map<String, dynamic> _toStored() => {
    'site': siteSlug,
    'siteName': siteName,
    'campaign': campaignSlug,
    'id': campaignId,
    'name': name,
    'ended': ended,
    'prayers': prayers,
    'minutes': minutes,
  };
}

/// The campaigns behind the person (Settings → Past campaigns), as the last
/// pull listed them, kept on the phone so the list shows offline. Also
/// remembers which ended campaigns the person has already been thanked for,
/// so the celebration shows once.
class PastCampaignsArea {
  PastCampaignsArea({SharedPreferencesAsync? prefs})
    : _prefs = prefs ?? SharedPreferencesAsync();

  final SharedPreferencesAsync _prefs;

  static const _listKey = 'past_campaigns';
  static const _celebratedKey = 'celebrated_campaigns';

  final ValueNotifier<List<PastCampaign>> state = ValueNotifier(const []);

  Set<String> _celebrated = {};

  List<PastCampaign> get value => state.value;

  /// [key]'s past entry, or null when the server hasn't listed it.
  PastCampaign? byKey(String key) {
    for (final p in state.value) {
      if (p.key == key) return p;
    }
    return null;
  }

  Future<void> load() async {
    final raw = await _prefs.getString(_listKey);
    state.value = raw == null
        ? const []
        : [
            for (final e in jsonDecode(raw) as List<dynamic>)
              PastCampaign._fromStored(e as Map<String, dynamic>),
          ];
    _celebrated = (await _prefs.getStringList(_celebratedKey))?.toSet() ?? {};
  }

  /// The pull's list, which replaces the last one.
  Future<void> replace(List<PastCampaign> list) async {
    state.value = List.unmodifiable(list);
    await _prefs.setString(
      _listKey,
      jsonEncode([for (final p in list) p._toStored()]),
    );
  }

  /// Whether the person has already seen [key]'s celebration.
  bool celebrated(String key) => _celebrated.contains(key);

  Future<void> markCelebrated(String key) async {
    if (!_celebrated.add(key)) return;
    await _prefs.setStringList(_celebratedKey, _celebrated.toList());
  }
}
