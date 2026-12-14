/// One day's prayer for one campaign, as `/v1/sites/<slug>/content/<day>`
/// returns it: the day's blocks, each a Tiptap doc with its library's title,
/// credit and licence.
class PrayerContentResponse {
  const PrayerContentResponse({
    required this.campaign,
    required this.day,
    required this.language,
    required this.blocks,
  });

  /// No prayer for the day asked for: before the campaign starts, after its
  /// last entry, or a day the server doesn't show yet.
  const PrayerContentResponse.empty()
    : campaign = null,
      day = null,
      language = '',
      blocks = const [];

  final PrayerContentCampaign? campaign;
  final int? day;
  final String language;
  final List<PrayerContentBlock> blocks;

  bool get hasContent => blocks.isNotEmpty;

  /// What the day is about, in a line: the first heading of its prayer
  /// ("Day 1: pray for Beirut"), or null when it has none.
  String? get headline {
    for (final b in blocks) {
      final text = _firstHeading(b.doc);
      if (text != null && text.trim().isNotEmpty) return text.trim();
    }
    return null;
  }

  /// The credits to show under the prayer: one per library quoted.
  List<CopyrightNotice> get copyrightNotices {
    final seen = <String>{};
    return [
      for (final b in blocks)
        if (b.credit case final credit? when credit.isNotEmpty)
          if (seen.add('${b.title}|$credit'))
            CopyrightNotice(
              id: '${b.title}|$credit',
              notice: b.title.isEmpty ? credit : '${b.title}: $credit',
            ),
    ];
  }

  static PrayerContentResponse fromJson(Map<String, dynamic> json) {
    return PrayerContentResponse(
      campaign: PrayerContentCampaign.fromJson(
        json['campaign'] as Map<String, dynamic>,
      ),
      day: (json['day'] as num?)?.toInt(),
      language: json['language'] as String? ?? '',
      blocks: [
        for (final b in json['blocks'] as List<dynamic>? ?? const [])
          PrayerContentBlock.fromJson(b as Map<String, dynamic>),
      ],
    );
  }
}

class CopyrightNotice {
  const CopyrightNotice({required this.id, required this.notice});

  final String id;
  final String notice;
}

class PrayerContentCampaign {
  const PrayerContentCampaign({
    required this.id,
    required this.slug,
    required this.name,
  });

  final String id;
  final String slug;
  final String name;

  static PrayerContentCampaign fromJson(Map<String, dynamic> json) {
    return PrayerContentCampaign(
      id: json['id'] as String? ?? '',
      slug: json['slug'] as String? ?? '',
      name: json['name'] as String? ?? '',
    );
  }
}

/// One block of a day's prayer.
class PrayerContentBlock {
  const PrayerContentBlock({
    required this.title,
    required this.language,
    required this.doc,
    this.credit,
    this.license,
  });

  /// The title of the library the block comes from.
  final String title;
  final String language;
  final String? credit;
  final String? license;

  /// The block's Tiptap doc, placeholders already filled in.
  final Map<String, dynamic> doc;

  static PrayerContentBlock fromJson(Map<String, dynamic> json) {
    return PrayerContentBlock(
      title: json['title'] as String? ?? '',
      language: json['language'] as String? ?? '',
      credit: json['credit'] as String?,
      license: json['license'] as String?,
      doc: json['doc'] as Map<String, dynamic>? ?? const {},
    );
  }
}

/// Thrown by a prayer content repository when there is no prayer for the day
/// asked for — the API's 404.
class PrayerContentNotFound implements Exception {
  const PrayerContentNotFound(this.slug, this.day);

  final String slug;
  final int day;

  @override
  String toString() => 'No prayer content for $slug on day $day';
}

/// The plain text of the first heading in a prayer [node], or null.
String? _firstHeading(Map<String, dynamic> node) {
  if (node['type'] == 'heading') return _plainText(node);
  for (final child in node['content'] as List<dynamic>? ?? const []) {
    if (child is Map<String, dynamic>) {
      final found = _firstHeading(child);
      if (found != null) return found;
    }
  }
  return null;
}

String _plainText(Map<String, dynamic> node) {
  if (node['text'] case final String text) return text;
  return [
    for (final child in node['content'] as List<dynamic>? ?? const [])
      if (child is Map<String, dynamic>) _plainText(child),
  ].join();
}
