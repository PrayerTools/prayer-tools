/// Where the app's links point. The production site is prayer.tools; the
/// custom scheme works without any server set-up (see README, Deep links).
class AppLinks {
  const AppLinks._();

  static const String host = 'prayer.tools';
  static const String scheme = 'prayertools';

  /// The link that opens [slug] in the app, or its page on the site.
  static Uri campaign(String slug) => Uri.https(host, '/app/$slug');
}
