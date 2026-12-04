class PrayerContentResponse {
  const PrayerContentResponse({
    required this.campaign,
    required this.date,
    required this.language,
    required this.availableLanguages,
    required this.content,
    required this.hasContent,
    required this.metadata,
    this.globalStartDate,
  });

  final PrayerContentCampaign campaign;
  final String date;
  final String language;
  final List<String> availableLanguages;
  final List<PrayerContentBlock> content;
  final bool hasContent;
  final PrayerContentMetadata metadata;

  /// Campaign start date (YYYY-MM-DD), or null if not configured. Used to bound
  /// how far back the Pray screen lets the user navigate.
  final String? globalStartDate;

  static PrayerContentResponse fromJson(Map<String, dynamic> json) {
    final content = (json['content'] as List<dynamic>? ?? const []).map(
      (e) => PrayerContentBlock.fromJson(e as Map<String, dynamic>),
    );

    return PrayerContentResponse(
      campaign: PrayerContentCampaign.fromJson(
        json['campaign'] as Map<String, dynamic>,
      ),
      date: json['date'] as String? ?? '',
      language: json['language'] as String? ?? '',
      availableLanguages:
          (json['availableLanguages'] as List<dynamic>? ?? const [])
              .map((e) => e as String)
              .toList(growable: false),
      content: content.toList(growable: false),
      hasContent: json['hasContent'] as bool? ?? false,
      metadata: PrayerContentMetadata.fromJson(
        json['metadata'] as Map<String, dynamic>?,
      ),
      globalStartDate: json['globalStartDate'] as String?,
    );
  }
}

/// Out-of-band data accompanying the prayer content — currently the scripture
/// copyright notices that must be displayed alongside any quoted translations.
class PrayerContentMetadata {
  const PrayerContentMetadata({required this.copyrightNotices});

  final List<CopyrightNotice> copyrightNotices;

  static PrayerContentMetadata fromJson(Map<String, dynamic>? json) {
    final notices = (json?['copyright_notices'] as List<dynamic>? ?? const [])
        .map((e) => CopyrightNotice.fromJson(e as Map<String, dynamic>))
        .toList(growable: false);
    return PrayerContentMetadata(copyrightNotices: notices);
  }
}

class CopyrightNotice {
  const CopyrightNotice({required this.id, required this.notice});

  final String id;
  final String notice;

  static CopyrightNotice fromJson(Map<String, dynamic> json) {
    return CopyrightNotice(
      id: json['id'] as String? ?? '',
      notice: json['notice'] as String? ?? '',
    );
  }
}

class PrayerContentCampaign {
  const PrayerContentCampaign({
    required this.id,
    required this.slug,
    required this.title,
    this.imageUrl,
    this.defaultLanguage,
  });

  final int id;
  final String slug;
  final String title;
  final String? imageUrl;
  final String? defaultLanguage;

  static PrayerContentCampaign fromJson(Map<String, dynamic> json) {
    return PrayerContentCampaign(
      id: (json['id'] as num?)?.toInt() ?? 0,
      slug: json['slug'] as String? ?? '',
      title: json['title'] as String? ?? '',
      imageUrl: (json['compressed_image_url'] ?? json['image_url']) as String?,
      defaultLanguage: json['default_language'] as String?,
    );
  }
}

enum PrayerContentBlockType {
  campaign,
  campaignOfTheDay,
  static,
  dayInTheLife,
  unknown,
}

class PrayerContentBlock {
  const PrayerContentBlock({
    required this.id,
    required this.title,
    required this.languageCode,
    required this.type,
    this.contentJson,
    this.campaignData,
  });

  final int id;
  final String title;
  final String languageCode;
  final PrayerContentBlockType type;
  final Map<String, dynamic>? contentJson;
  final CampaignBlockData? campaignData;

  static PrayerContentBlock fromJson(Map<String, dynamic> json) {
    final rawType = json['content_type'] as String? ?? '';
    final id = (json['id'] as num?)?.toInt() ?? 0;
    final type = switch (rawType) {
      'campaign' =>
        id == -2
            ? PrayerContentBlockType.campaignOfTheDay
            : PrayerContentBlockType.campaign,
      'static' =>
        id == -3
            ? PrayerContentBlockType.dayInTheLife
            : PrayerContentBlockType.static,
      _ => PrayerContentBlockType.unknown,
    };
    final pgRaw = json['campaign_data'];
    return PrayerContentBlock(
      id: id,
      title: json['title'] as String? ?? '',
      languageCode: json['language_code'] as String? ?? '',
      type: type,
      contentJson: json['content_json'] as Map<String, dynamic>?,
      campaignData: pgRaw is Map<String, dynamic>
          ? CampaignBlockData.fromJson(pgRaw)
          : null,
    );
  }
}

class CampaignBlockData {
  const CampaignBlockData({
    required this.name,
    required this.description,
    required this.pictureCredit,
    this.imageUrl,
    this.population,
    this.language,
    this.religion,
    this.country,
    this.lat,
    this.lng,
  });

  final String name;
  final String description;
  final List<PictureCredit> pictureCredit;
  final String? imageUrl;
  final int? population;
  final String? language;
  final String? religion;
  final String? country;
  final double? lat;
  final double? lng;

  static CampaignBlockData fromJson(Map<String, dynamic> json) {
    return CampaignBlockData(
      name: json['name'] as String? ?? '',
      description: json['description'] as String? ?? '',
      imageUrl: (json['compressed_image_url'] ?? json['image_url']) as String?,
      population: (json['population'] as num?)?.toInt(),
      language: json['language'] as String?,
      religion: json['religion'] as String?,
      country: json['country'] as String?,
      lat: (json['lat'] as num?)?.toDouble(),
      lng: (json['lng'] as num?)?.toDouble(),
      pictureCredit: (json['picture_credit'] as List<dynamic>? ?? const [])
          .map((e) => PictureCredit.fromJson(e as Map<String, dynamic>))
          .toList(growable: false),
    );
  }
}

class PictureCredit {
  const PictureCredit({required this.text, this.link});

  final String text;
  final String? link;

  static PictureCredit fromJson(Map<String, dynamic> json) {
    return PictureCredit(
      text: json['text'] as String? ?? '',
      link: json['link'] as String?,
    );
  }
}
