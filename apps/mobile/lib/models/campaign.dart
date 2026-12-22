import 'dart:ui' show Color;

/// Where a campaign is in its run, as the server's view model says
/// (`site.campaign.state`).
enum CampaignState { upcoming, active, ended }

/// The kind of campaign, from the template it was set up with. The server's
/// template keys are `ramadan`, `disaster_4`, `anytime` and `generic`.
enum CampaignTemplate { ramadan, crisis, ongoing, other }

/// A campaign's goal and how far it has come (the server's
/// `GoalProgressView`). [percent] is null when the goal has no target.
class GoalProgress {
  const GoalProgress({
    required this.goal,
    required this.people,
    required this.value,
    this.target,
    this.percent,
  });

  /// `people`, `prayer_time` or `coverage`.
  final String goal;
  final int people;
  final num value;
  final num? target;
  final int? percent;

  static GoalProgress? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return GoalProgress(
      goal: json['goal'] as String? ?? 'people',
      people: (json['people'] as num?)?.toInt() ?? 0,
      value: json['value'] as num? ?? 0,
      target: json['target'] as num?,
      percent: (json['percent'] as num?)?.toInt(),
    );
  }
}

/// One of a site's languages: its code and its name in itself.
class CampaignLanguage {
  const CampaignLanguage({required this.code, required this.name});

  final String code;

  /// The language's own name ("Français").
  final String name;
}

/// One campaign of one site: the main campaign, a side campaign or a past
/// one. Each has its own landing page, so each is its own card.
///
/// Built from the site's `/v1/sites/<slug>` response and the campaign's
/// landing page view (`/v1/sites/<slug>/pages/<campaign>`).
class Campaign {
  const Campaign({
    required this.siteSlug,
    required this.campaignSlug,
    this.campaignId,
    required this.name,
    required this.siteName,
    required this.state,
    required this.template,
    required this.side,
    required this.startMode,
    required this.cadence,
    this.subtitle,
    this.imageUrl,
    this.imageCredit,
    this.logoUrl,
    this.siteUrl,
    this.brandColor,
    this.startDate,
    this.endDate,
    this.progress,
    this.goal = 'people',
    this.durationRule = 'hidden',
    this.durationOptions = const [],
    this.defaultDuration,
    this.defaultLanguage = 'en',
    this.languages = const [],
    this.entries,
    this.sharePrompts = true,
    this.showPeopleCount = true,
    this.showPrayingNow = true,
    this.shareMessage,
  });

  final String siteSlug;
  final String campaignSlug;

  /// The server's id for the campaign, which amens and pings name.
  final String? campaignId;

  /// The campaign's own name ("Ramadan 2027", "Paris outreach team").
  final String name;
  final String siteName;
  final String? subtitle;
  final CampaignState state;
  final CampaignTemplate template;

  /// A side campaign, running alongside the site's main one.
  final bool side;

  /// `date` (everyone starts together) or `join` (each person starts when
  /// they sign up).
  final String startMode;

  /// `daily`, `weekly` or `monthly`: how often there is a new prayer.
  final String cadence;
  final String? imageUrl;

  /// Who took the photo, as the champion wrote it.
  final String? imageCredit;
  final String? logoUrl;

  /// The site's web address, for the pages the app links out to.
  final String? siteUrl;

  /// The site's brand colour, or null to use the app's orange.
  final Color? brandColor;
  final DateTime? startDate;
  final DateTime? endDate;
  final GoalProgress? progress;

  /// `people`, `prayer_time` or `coverage`.
  final String goal;

  /// Whether a prayer time asks how long: `required`, `optional` or
  /// `hidden`.
  final String durationRule;

  /// The lengths a prayer time may be, in minutes.
  final List<int> durationOptions;

  /// The length a prayer time gets when the person doesn't choose.
  final int? defaultDuration;

  /// The site's default language code.
  final String defaultLanguage;

  /// The site's languages.
  final List<CampaignLanguage> languages;

  /// Personal-start campaigns: how many entries it has, and so the day a
  /// person has finished it. Null for date campaigns and for personal-start
  /// ones that never end.
  final int? entries;

  /// Whether the site asks people to share at the moments they are most
  /// likely to (its "Share prompts" setting).
  final bool sharePrompts;

  /// Whether the site shows how many people pray (its "Show people count"
  /// setting). When off, the count is hidden, and so is the progress bar of a
  /// goal that counts people, as on the web.
  final bool showPeopleCount;

  /// Whether the site shows how many are praying at the moment.
  final bool showPrayingNow;

  /// What sharing the campaign says: the champion's message, else the
  /// website's. Null when the server sent neither.
  final String? shareMessage;

  /// The goal's percent for its progress bar; null when the goal has no
  /// target, or when the bar would give away a hidden people count.
  int? get shownPercent =>
      goal != 'people' || showPeopleCount ? progress?.percent : null;

  /// The site's languages by their own names, as the filters list them.
  Iterable<String> get languageNames => languages.map((l) => l.name);

  /// Each person starts the campaign when they join it, rather than on a
  /// shared date.
  bool get personalStart => startMode == 'join';

  /// [code] when the site offers it, otherwise the site's default language.
  String languageOrDefault(String code) =>
      languages.any((l) => l.code == code) ? code : defaultLanguage;

  /// The key the app stores and routes by: one per campaign.
  String get slug => campaignKey(siteSlug, campaignSlug);

  /// How many people have signed up to pray.
  int get peopleCommitted => progress?.people ?? 0;

  /// The main campaign's name is often the site's; side and past campaigns
  /// have their own, so the card names the site under them.
  bool get showsSiteName => name != siteName;

  static CampaignTemplate templateOf(String? key) => switch (key) {
    'ramadan' => CampaignTemplate.ramadan,
    'disaster_4' => CampaignTemplate.crisis,
    'anytime' => CampaignTemplate.ongoing,
    _ => CampaignTemplate.other,
  };

  static CampaignState stateOf(String? state) => switch (state) {
    'active' => CampaignState.active,
    'upcoming' => CampaignState.upcoming,
    _ => CampaignState.ended,
  };

  /// A `#RRGGBB` string as a colour; null when absent or malformed.
  static Color? colorOf(Object? value) {
    if (value is! String) return null;
    final hex = value.replaceFirst('#', '');
    final parsed = hex.length == 6 ? int.tryParse(hex, radix: 16) : null;
    return parsed == null ? null : Color(0xFF000000 | parsed);
  }

  static DateTime? dateOf(Object? value) =>
      value is String ? DateTime.tryParse(value) : null;

  /// From one campaign's landing page view
  /// (`/v1/sites/<slug>/pages/<campaign>`),
  /// whose `site.campaign` describes the campaign and whose `page` is either
  /// its landing page or, once it has ended, the between-campaigns page; and
  /// the campaign as `/v1/sites/<slug>` lists it ([api]), for what the view
  /// doesn't say.
  static Campaign fromView(
    Map<String, dynamic> view, {
    Map<String, dynamic>? api,
  }) {
    final site = view['site'] as Map<String, dynamic>;
    final campaign = site['campaign'] as Map<String, dynamic>;
    final page = view['page'] as Map<String, dynamic>;
    final image = site['image'];
    final progress = switch (page['kind']) {
      'between' => (page['stats'] as Map<String, dynamic>?)?['progress'],
      _ => page['progress'],
    };
    return Campaign(
      siteSlug: site['slug'] as String,
      campaignSlug: campaign['slug'] as String,
      campaignId: campaign['id'] as String?,
      name: campaign['name'] as String? ?? site['name'] as String,
      siteName: site['name'] as String,
      subtitle: (page['subtitle'] ?? site['description']) as String?,
      state: stateOf(campaign['state'] as String?),
      template: templateOf(page['template'] as String?),
      side: campaign['side'] == true,
      startMode: campaign['startMode'] as String? ?? 'date',
      cadence: campaign['cadence'] as String? ?? 'daily',
      imageUrl: image is Map<String, dynamic> ? image['url'] as String? : null,
      imageCredit: image is Map<String, dynamic>
          ? image['credit'] as String?
          : null,
      logoUrl: site['logoUrl'] as String?,
      siteUrl: site['url'] as String?,
      brandColor: colorOf((site['brand'] as Map<String, dynamic>?)?['color']),
      startDate: dateOf(campaign['startDate']),
      endDate: dateOf(campaign['endDate']),
      progress: GoalProgress.fromJson(progress),
      goal: campaign['goal'] as String? ?? 'people',
      durationRule: campaign['durationRule'] as String? ?? 'hidden',
      durationOptions: [
        for (final d in campaign['durations'] as List<dynamic>? ?? const [])
          (d as num).toInt(),
      ],
      defaultDuration: (campaign['defaultDuration'] as num?)?.toInt(),
      defaultLanguage: site['defaultLanguage'] as String? ?? 'en',
      languages: [
        for (final l in site['languages'] as List<dynamic>? ?? const [])
          if (l is Map<String, dynamic>)
            CampaignLanguage(
              code: l['code'] as String,
              name: l['native'] as String,
            ),
      ],
      entries: (api?['entries'] as num?)?.toInt(),
      sharePrompts:
          (site['settings'] as Map<String, dynamic>?)?['sharePrompts'] != false,
      showPeopleCount:
          (site['settings'] as Map<String, dynamic>?)?['showPeopleCount'] !=
          false,
      showPrayingNow:
          (site['settings'] as Map<String, dynamic>?)?['showPrayingNow'] !=
          false,
      shareMessage:
          (site['shareMessage'] ??
                  (view['text']
                      as Map<String, dynamic>?)?['share.default_message'])
              as String?,
    );
  }
}

/// The app's key for one campaign: its site and its campaign slug. Site and
/// campaign slugs never contain `~`, and it is safe in a URL path segment.
String campaignKey(String siteSlug, String campaignSlug) =>
    '$siteSlug~$campaignSlug';

/// The site and campaign slugs in a key from [campaignKey]; null for a key
/// that isn't one.
(String site, String campaign)? parseCampaignKey(String key) {
  final i = key.indexOf('~');
  if (i <= 0 || i == key.length - 1) return null;
  return (key.substring(0, i), key.substring(i + 1));
}
