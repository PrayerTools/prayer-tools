import 'campaign.dart';
import 'campaign_form.dart';
import 'campaign_stats.dart';

/// A story someone shared about praying with the campaign.
class CampaignStory {
  const CampaignStory({required this.body, this.name});

  final String body;
  final String? name;
}

/// A video a champion added to a page: a YouTube or Vimeo player address,
/// or a video file (the server's `VideoEmbed`).
class CampaignVideo {
  const CampaignVideo({required this.kind, required this.src});

  /// `youtube`, `vimeo` or `file`.
  final String kind;
  final String src;

  /// A video file, played by the phone's own player rather than an embed.
  bool get isFile => kind == 'file';

  static CampaignVideo? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final kind = json['kind'], src = json['src'];
    if (kind is! String || src is! String || src.isEmpty) return null;
    return CampaignVideo(kind: kind, src: src);
  }
}

/// A champion's own landing-page section.
class CustomSection {
  const CustomSection({
    required this.id,
    required this.heading,
    required this.html,
    this.imageUrl,
    this.video,
    this.buttonUrl,
    this.buttonLabel,
  });

  final String id;
  final String heading;
  final String html;
  final String? imageUrl;
  final CampaignVideo? video;
  final String? buttonUrl;
  final String? buttonLabel;
}

/// Another campaign of the same site the landing page points to.
class SideCampaignLink {
  const SideCampaignLink({
    required this.campaignSlug,
    required this.name,
    required this.state,
    this.startDate,
    this.endDate,
  });

  final String campaignSlug;
  final String name;
  final CampaignState state;
  final DateTime? startDate;
  final DateTime? endDate;
}

/// Where an ended campaign points its intercessors (the server's `NextStep`):
/// the champion's own button, an invitation to the campaign it hands on to,
/// or a note that the person already prays in that one.
sealed class NextStep {
  const NextStep();

  static NextStep? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    final campaign = json['campaign'] as String? ?? '';
    return switch (json['kind']) {
      'cta' when json['url'] is String => NextStepCta(
        label: json['label'] as String? ?? '',
        url: json['url'] as String,
      ),
      'join' when json['slug'] is String => NextStepJoin(
        campaign: campaign,
        campaignSlug: json['slug'] as String,
      ),
      'praying' => NextStepPraying(campaign: campaign),
      _ => null,
    };
  }
}

/// The champion's own call to action: [label] (empty for the default
/// wording) and the address it opens.
final class NextStepCta extends NextStep {
  const NextStepCta({required this.label, required this.url});

  final String label;
  final String url;
}

/// "Keep praying with [campaign]": the site's campaign the ended one hands
/// on to, by its slug on the same site.
final class NextStepJoin extends NextStep {
  const NextStepJoin({required this.campaign, required this.campaignSlug});

  final String campaign;
  final String campaignSlug;
}

/// "You're still praying with [campaign]."
final class NextStepPraying extends NextStep {
  const NextStepPraying({required this.campaign});

  final String campaign;
}

/// Where a campaign with shared dates stands today, as the server counts it
/// in the campaign's own time zone (the landing page's `run`).
class CampaignRun {
  const CampaignRun({
    required this.start,
    required this.today,
    required this.entry,
    this.end,
    this.length,
    this.calendar,
  });

  final DateTime start;

  /// Null for an ongoing campaign.
  final DateTime? end;
  final DateTime today;

  /// The number of today's day, week or month, as the cadence counts.
  final int entry;

  /// How many of them there are; null for an ongoing campaign.
  final int? length;

  /// The goal's calendar; null for an ongoing campaign.
  final GoalCalendar? calendar;

  /// From the landing page's `run` and the view's `site.campaign`; null for
  /// a campaign each person starts on their own day.
  static CampaignRun? fromJson(Object? run, Map<String, dynamic> campaign) {
    if (run is! Map<String, dynamic>) return null;
    final start = Campaign.dateOf(run['start']);
    final today = Campaign.dateOf(run['today']);
    if (start == null || today == null) return null;
    return CampaignRun(
      start: start,
      end: Campaign.dateOf(run['end']),
      today: today,
      entry: (campaign['todayEntry'] as num?)?.toInt() ?? 1,
      length: (campaign['length'] as num?)?.toInt(),
      calendar: GoalCalendar.fromJson(run['calendar']),
    );
  }
}

/// The days of a campaign with an end, up to two months of them, each with
/// its share of a 24/7 or prayer-time goal.
class GoalCalendar {
  const GoalCalendar({required this.months, required this.days});

  /// The first day of each month shown.
  final List<DateTime> months;

  /// The campaign's days by date (`YYYY-MM-DD`), with how much of the day's
  /// goal is covered in percent; null for a goal that isn't counted by day.
  final Map<String, int?> days;

  static GoalCalendar? fromJson(Object? json) {
    if (json is! Map<String, dynamic>) return null;
    return GoalCalendar(
      months: [
        for (final m in json['months'] as List<dynamic>? ?? const [])
          ?Campaign.dateOf(m),
      ],
      days: {
        for (final d in json['days'] as List<dynamic>? ?? const [])
          if (d is Map<String, dynamic>)
            d['date'] as String: (d['percent'] as num?)?.toInt(),
      },
    );
  }
}

/// An ended campaign's page: its results and where to go next (the server's
/// `between` view).
class BetweenPage {
  const BetweenPage({
    this.endMessage,
    this.next,
    this.hasGuide = false,
    this.stats,
    this.againCampaign,
    this.againPath,
    this.notify = false,
  });

  final String? endMessage;

  /// Where the champion sends people now, when anywhere.
  final NextStep? next;

  /// Whether the campaign's prayers can still be read, from day 1.
  final bool hasGuide;
  final CampaignStats? stats;

  /// The campaign that runs next on this site, when there is one.
  final String? againCampaign;
  final String? againPath;

  /// Whether the site offers to email people when the campaign runs again.
  final bool notify;
}

/// Everything the Details screen shows for one campaign: the landing page
/// (or, for an ended campaign, the between page) and the about page, as the
/// website builds them.
class CampaignDetail {
  const CampaignDetail({
    required this.campaign,
    required this.sections,
    required this.aboutHtml,
    required this.togetherHtml,
    this.why,
    this.landingAbout,
    this.stories = const [],
    this.custom = const [],
    this.side = const [],
    this.run,
    this.signedUp,
    this.prayingNow = 0,
    this.todayDay,
    this.between,
    this.form = const SignupForm(),
    this.wording = const {},
    this.ownWording = const {},
  });

  final Campaign campaign;

  /// The landing page's sections in the champion's order, as the server
  /// names them (`why`, `goal`, `about`, `stories`, `how`, `signup`,
  /// `today`, `share`, `contact`, `custom:<id>`). Empty for an ended
  /// campaign.
  final List<String> sections;
  final String? why;

  /// The landing page's about section: the champion's own text.
  final String? landingAbout;
  final List<CampaignStory> stories;
  final List<CustomSection> custom;
  final List<SideCampaignLink> side;

  /// Where the campaign stands today; null when it has no shared dates.
  final CampaignRun? run;

  /// Ongoing campaigns: everyone who has signed up since the start.
  final int? signedUp;
  final int prayingNow;

  /// The day number of today's prayer, when the landing page shows one.
  final int? todayDay;

  /// The about page's two parts (HTML).
  final String aboutHtml;
  final String togetherHtml;

  /// Set when the campaign has ended.
  final BetweenPage? between;

  /// What signing up asks besides the prayer times.
  final SignupForm form;

  /// The campaign's section titles and button labels by the website's keys
  /// (`landing.goal.title`), in this language: the champion's wording, else
  /// the website's own.
  final Map<String, String> wording;

  /// The champion's wording alone.
  final Map<String, String> ownWording;

  /// The server's wording for [key]; [fallback], the app's own, when it sent
  /// none.
  String text(String key, String fallback) => wording[key] ?? fallback;

  String get name => campaign.name;
  String get slug => campaign.slug;
  String? get imageUrl => campaign.imageUrl;

  CustomSection? customSection(String key) {
    if (!key.startsWith('custom:')) return null;
    final id = key.substring('custom:'.length);
    for (final c in custom) {
      if (c.id == id) return c;
    }
    return null;
  }

  static Map<String, String> _strings(Object? json) => {
    if (json is Map<String, dynamic>)
      for (final MapEntry(:key, :value) in json.entries)
        if (value is String && value.trim().isNotEmpty) key: value,
  };

  /// From the campaign's landing page view and its about page view.
  static CampaignDetail fromViews(
    Map<String, dynamic> landing,
    Map<String, dynamic>? about,
  ) {
    final page = landing['page'] as Map<String, dynamic>;
    final aboutPage = about?['page'] as Map<String, dynamic>?;
    String? html(Object? v) => v is String && v.trim().isNotEmpty ? v : null;
    final campaign = Campaign.fromView(landing);
    BetweenPage? between;
    if (page['kind'] == 'between') {
      final again = page['again'] as Map<String, dynamic>?;
      between = BetweenPage(
        endMessage: page['endMessage'] as String?,
        next: NextStep.fromJson(page['next']),
        hasGuide: page['hasGuide'] == true,
        stats: CampaignStats.fromJson(page['stats']),
        againCampaign: again?['campaign'] as String?,
        againPath: again?['path'] as String?,
        notify: page['notify'] == true,
      );
    }
    final today = page['today'];
    return CampaignDetail(
      campaign: campaign,
      sections: [
        for (final s in page['sections'] as List<dynamic>? ?? const [])
          s as String,
      ],
      why: html(page['why']),
      landingAbout: html(page['about']),
      stories: [
        for (final s in page['stories'] as List<dynamic>? ?? const [])
          if (s is Map<String, dynamic>)
            CampaignStory(
              body: s['body'] as String? ?? '',
              name: s['name'] as String?,
            ),
      ],
      custom: [
        for (final c in page['custom'] as List<dynamic>? ?? const [])
          if (c is Map<String, dynamic>)
            CustomSection(
              id: c['id'] as String,
              heading: c['heading'] as String? ?? '',
              html: c['html'] as String? ?? '',
              imageUrl: c['imageUrl'] as String?,
              video: CampaignVideo.fromJson(c['video']),
              buttonUrl: c['buttonUrl'] as String?,
              buttonLabel: c['buttonLabel'] as String?,
            ),
      ],
      side: [
        for (final s in page['side'] as List<dynamic>? ?? const [])
          if (s is Map<String, dynamic>)
            SideCampaignLink(
              campaignSlug: s['slug'] as String,
              name: s['name'] as String? ?? '',
              state: Campaign.stateOf(s['state'] as String?),
              startDate: Campaign.dateOf(s['startDate']),
              endDate: Campaign.dateOf(s['endDate']),
            ),
      ],
      run: CampaignRun.fromJson(
        page['run'],
        (landing['site'] as Map<String, dynamic>)['campaign']
            as Map<String, dynamic>,
      ),
      signedUp: (page['signedUp'] as num?)?.toInt(),
      prayingNow: (page['prayingNow'] as num?)?.toInt() ?? 0,
      todayDay: today is Map<String, dynamic>
          ? (today['day'] as num?)?.toInt()
          : null,
      aboutHtml: html(aboutPage?['about']) ?? '',
      togetherHtml: html(aboutPage?['together']) ?? '',
      between: between,
      form: SignupForm.fromJson(page['form']),
      wording: _strings(landing['text']),
      ownWording: _strings(
        (landing['site'] as Map<String, dynamic>)['strings'],
      ),
    );
  }
}
