/// Prayer.Tools' own links, from `GET /v1/platform`: where to give, and
/// the privacy and terms pages.
class PlatformLinks {
  const PlatformLinks({
    required this.donateUrl,
    required this.privacyUrl,
    required this.termsUrl,
  });

  factory PlatformLinks.fromJson(Map<String, dynamic> json) => PlatformLinks(
    donateUrl: switch (json['donate_url']) {
      final String url when url.isNotEmpty => url,
      _ => null,
    },
    privacyUrl: json['privacy_url'] as String,
    termsUrl: json['terms_url'] as String,
  );

  /// Null when the server has no donation page set up: show no Give link.
  final String? donateUrl;
  final String privacyUrl;
  final String termsUrl;
}
