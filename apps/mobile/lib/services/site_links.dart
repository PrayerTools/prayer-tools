import 'dart:developer' as developer;

import '../config/server_config.dart';
import '../models/campaign.dart';
import '../state/app_state.dart';
import 'campaign_days.dart';
import 'campaign_names.dart';

/// What a link to a campaign site points at: a campaign's page, or its
/// prayer, on one [day] when the link names it.
class SiteLink {
  const SiteLink(this.site, {this.campaign, this.prayer = false, this.day});

  final String site;

  /// Null for the site's current campaign, which its address shows.
  final String? campaign;
  final bool prayer;
  final int? day;

  @override
  bool operator ==(Object other) =>
      other is SiteLink &&
      other.site == site &&
      other.campaign == campaign &&
      other.prayer == prayer &&
      other.day == day;

  @override
  int get hashCode => Object.hash(site, campaign, prayer, day);

  @override
  String toString() => 'SiteLink($site, $campaign, prayer: $prayer, $day)';
}

/// Single-segment pages of a site that are not campaigns: `SITE_PAGES` in
/// packages/shared/src/paths.ts, without `pray`. Android can't leave them out
/// in its manifest, so the app sends them on to the browser.
const _otherPages = {
  'stats', 'signup', 'contact', 'stories', 'story', 'share', 'manage', //
  'calendar', 'coverage', 'embed', 'about', 'm', 'u', 'l', 'verify', 'add',
  'checkin', 'ics', 'preview', 'joined', 'notify', 'api', '_nuxt',
  'subscriptions_app', 'prayer', 'notice', 'fuel', 'account', 'admin',
  'restart',
};

final _language = RegExp(r'^([a-z]{2}|zh-han[st])$');
final _slug = RegExp(r'^[a-z0-9][a-z0-9-]*$');

/// Whether [uri] is on one of [server]'s hosts: a site, `go.` or the
/// platform itself. The app's own routes have no host.
bool isServerLink(Uri uri, ServerConfig server) {
  final host = uri.host.toLowerCase();
  return host == server.siteBase || host.endsWith('.${server.siteBase}');
}

/// The campaign or prayer page [uri] points at, or null when it is another
/// page, which only the website has. The same rules as the server's
/// `app-links.ts`, which tells iOS what to open here.
SiteLink? parseSiteLink(Uri uri, ServerConfig server) {
  final suffix = '.${server.siteBase}';
  final host = uri.host.toLowerCase();
  if (!host.endsWith(suffix)) return null;
  // A reminder's link credits the prayer to the person it was mailed to, and
  // a preview link shows drafts; only the website does either.
  if (uri.fragment.startsWith('p=')) return null;
  if (uri.queryParameters.containsKey('preview')) return null;
  final segments = [
    for (final s in uri.pathSegments)
      if (s.isNotEmpty) s,
  ];
  var site = host.substring(0, host.length - suffix.length);
  if (site == 'go') {
    if (segments.isEmpty) return null;
    site = segments.removeAt(0).toLowerCase();
  }
  if (!_slug.hasMatch(site)) return null;
  if (segments.isNotEmpty && _language.hasMatch(segments.first)) {
    segments.removeAt(0);
  }
  String? campaign;
  if (segments.isNotEmpty && segments.first != 'pray') {
    campaign = segments.removeAt(0);
    if (!_slug.hasMatch(campaign) || _otherPages.contains(campaign)) {
      return null;
    }
  }
  if (segments.isEmpty) return SiteLink(site, campaign: campaign);
  if (segments.first != 'pray' || segments.length > 2) return null;
  final day = segments.length == 2 ? int.tryParse(segments[1]) : null;
  if (segments.length == 2 && day == null) return null;
  return SiteLink(site, campaign: campaign, prayer: true, day: day);
}

/// Where in the app [link] opens, or null when its site has no such
/// campaign (the website then says so).
Future<String?> locationOf(SiteLink link) async {
  final String? campaign;
  final asked = link.campaign;
  if (asked != null && knownCampaign(campaignKey(link.site, asked)) != null) {
    campaign = asked;
  } else {
    try {
      final site = await app.campaignRepository.siteCampaigns(
        link.site,
        language: app.language.code.value,
      );
      campaign = asked == null
          ? site.current
          : site.slugs.contains(asked)
          ? asked
          : null;
    } catch (e) {
      developer.log('$link not opened in the app', name: 'links', error: e);
      return null;
    }
  }
  if (campaign == null) return null;
  final key = campaignKey(link.site, campaign);
  if (!link.prayer) return '/app/$key';
  // A personal-start campaign is prayed from the day each person is on, so
  // the link's day doesn't apply; nor can it be dated before the campaign
  // list has loaded.
  final date = switch ((knownCampaign(key), link.day)) {
    (final Campaign c, final int day) => dateOfDay(c, day),
    _ => null,
  };
  return '/$key/prayer${date == null ? '' : '/${isoDate(date)}'}';
}
