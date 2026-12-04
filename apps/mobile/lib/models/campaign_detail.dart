import 'dart:ui' show Color;

class PictureCreditSegment {
  const PictureCreditSegment({this.text, this.link});

  final String? text;
  final String? link;

  static PictureCreditSegment fromJson(Map<String, dynamic> json) =>
      PictureCreditSegment(
        text: json['text'] as String?,
        link: json['link'] as String?,
      );
}

class CampaignDetail {
  const CampaignDetail({required this.raw});

  final Map<String, dynamic> raw;

  String get name => raw['name'] as String? ?? '';
  String get slug => raw['slug'] as String? ?? '';

  /// The server's compressed copy, falling back to the original.
  String? get imageUrl =>
      (raw['compressed_image_url'] ?? raw['image_url']) as String?;

  List<PictureCreditSegment> get pictureCredit {
    final value = raw['picture_credit'];
    if (value is! List) return const [];
    return value
        .whereType<Map<String, dynamic>>()
        .map(PictureCreditSegment.fromJson)
        .toList(growable: false);
  }

  /// The campaign's own brand colour, or null to use the app's orange.
  Color? get brandColor {
    final value = raw['brand_color'];
    if (value is! String) return null;
    final parsed = int.tryParse(value.replaceFirst('#', ''), radix: 16);
    return parsed == null ? null : Color(0xFF000000 | parsed);
  }

  int get peopleCommitted {
    final v = raw['people_committed'];
    if (v is num) return v.toInt();
    if (v is String) return int.tryParse(v) ?? 0;
    return 0;
  }

  static CampaignDetail fromJson(Map<String, dynamic> json) =>
      CampaignDetail(raw: json);
}
