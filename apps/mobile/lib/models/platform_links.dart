/// Prayer.Tools' own links, from `GET /v1/platform`: where to give, and
/// the privacy and terms pages.
class PlatformLinks {
  const PlatformLinks({
    required this.donateUrl,
    required this.privacyUrl,
    required this.termsUrl,
  });

  factory PlatformLinks.fromJson(Map<String, dynamic> json) => PlatformLinks(
    donateUrl: json['donate_url'] as String,
    privacyUrl: json['privacy_url'] as String,
    termsUrl: json['terms_url'] as String,
  );

  final String donateUrl;
  final String privacyUrl;
  final String termsUrl;
}
