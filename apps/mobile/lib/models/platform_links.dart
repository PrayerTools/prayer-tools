/// Prayer.Tools' own links, from `GET /v1/platform`: where to give,
/// the privacy and terms pages, and the admin app's account page.
class PlatformLinks {
  const PlatformLinks({
    required this.donateUrl,
    required this.privacyUrl,
    required this.termsUrl,
    this.adminAccountUrl,
  });

  factory PlatformLinks.fromJson(Map<String, dynamic> json) => PlatformLinks(
    donateUrl: switch (json['donate_url']) {
      final String url when url.isNotEmpty => url,
      _ => null,
    },
    privacyUrl: json['privacy_url'] as String,
    termsUrl: json['terms_url'] as String,
    adminAccountUrl: json['admin_account_url'] as String?,
  );

  /// Null when the server has no donation page set up: show no Give link.
  final String? donateUrl;
  final String privacyUrl;
  final String termsUrl;

  /// Where a platform admin changes their address. Null from a server, or a
  /// stored copy, older than the field.
  final String? adminAccountUrl;
}
