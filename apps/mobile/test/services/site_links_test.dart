import 'package:flutter_test/flutter_test.dart';
import 'package:mobile_prayer_tools/config/server_config.dart';
import 'package:mobile_prayer_tools/models/campaign.dart';
import 'package:mobile_prayer_tools/services/campaign_days.dart';
import 'package:mobile_prayer_tools/services/site_links.dart';

void main() {
  const server = ServerConfig('prayer.tools');
  SiteLink? parse(String url) => parseSiteLink(Uri.parse(url), server);

  test('campaign and prayer pages open in the app', () {
    const site = 'https://paris.prayer.tools';
    expect(parse(site), const SiteLink('paris'));
    expect(parse('$site/?utm_source=x'), const SiteLink('paris'));
    expect(parse('$site/fr'), const SiteLink('paris'));
    const lent = SiteLink('paris', campaign: 'lent-2027');
    expect(parse('$site/lent-2027'), lent);
    expect(parse('$site/lent-2027/'), lent);
    expect(parse('$site/fr/lent-2027'), lent);
    expect(parse('$site/zh-hans/lent-2027'), lent);
    expect(parse('$site/pray'), const SiteLink('paris', prayer: true));
    expect(
      parse('$site/fr/lent-2027/pray/3'),
      const SiteLink('paris', campaign: 'lent-2027', prayer: true, day: 3),
    );
    expect(parse('https://go.prayer.tools/paris'), const SiteLink('paris'));
    expect(parse('https://go.prayer.tools/Paris/lent-2027'), lent);
    expect(
      parse('https://go.prayer.tools/paris/pray/3'),
      const SiteLink('paris', prayer: true, day: 3),
    );
  });

  test('everything else stays in the browser', () {
    for (final url in [
      'https://prayer.tools/',
      'https://prayer.tools/my',
      'https://go.prayer.tools/',
      'https://paris.prayer.tools/signup',
      'https://paris.prayer.tools/fr/signup',
      'https://paris.prayer.tools/lent-2027/stats',
      'https://paris.prayer.tools/notify/abc',
      'https://paris.prayer.tools/pray#p=abc',
      'https://paris.prayer.tools/lent-2027?preview=abc',
      'https://paris.prayer.tools/pray/today',
      'https://paris.v3.prayer.tools/lent-2027',
      'https://example.org/lent-2027',
    ]) {
      expect(parse(url), isNull, reason: url);
    }
  });

  test('only links to our own hosts are ours', () {
    bool ours(String url) => isServerLink(Uri.parse(url), server);
    expect(ours('https://paris.prayer.tools/x'), isTrue);
    expect(ours('https://prayer.tools/my'), isTrue);
    expect(ours('https://notprayer.tools/x'), isFalse);
    expect(ours('prayertools:///app/paris~lent'), isFalse);
    expect(ours('/home'), isFalse);
  });

  test('a campaign is shared by its site\'s address', () {
    expect(
      server.site('paris', '/lent-2027').toString(),
      'https://paris.prayer.tools/lent-2027',
    );
    expect(
      const ServerConfig('localhost:3031').site('paris', '/x').toString(),
      'http://paris.localhost:3031/x',
    );
  });

  test('a day\'s date is one that counts as that day', () {
    for (final cadence in ['daily', 'weekly', 'monthly']) {
      final c = Campaign(
        siteSlug: 'paris',
        campaignSlug: 'lent',
        name: 'Lent',
        siteName: 'Paris',
        state: CampaignState.active,
        template: CampaignTemplate.other,
        side: false,
        startMode: 'date',
        cadence: cadence,
        startDate: DateTime(2027, 1, 31),
      );
      for (var day = 1; day <= 14; day++) {
        expect(dayNumberFor(c, dateOfDay(c, day)!), day, reason: cadence);
      }
      expect(dateOfDay(c, 0), isNull);
    }
  });
}
