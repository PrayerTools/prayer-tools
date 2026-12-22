import 'dart:async';

import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/buttons/subscribe_campaign_button.dart';
import '../components/cards/details_cards.dart';
import '../components/cards/elevated_card.dart';
import '../components/cards/goal_calendar.dart';
import '../components/cards/stats_cards.dart';
import '../components/forms/contact_sheet.dart';
import '../components/forms/story_form.dart';
import '../components/feedback/report_campaign_sheet.dart';
import '../components/misc/background_image_container.dart';
import '../components/misc/cached_data_builder.dart';
import '../components/misc/app_image.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/credit_popover_button.dart';
import '../components/misc/error_retry_view.dart';
import '../components/misc/goal_progress_summary.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/platform_link.dart';
import '../components/misc/share_campaign_modal.dart';
import '../components/nav/root_pop_scope.dart';
import '../components/nav/sheet_header.dart';
import '../components/nav/sheet_page.dart';
import '../components/prayer_content/prayer_doc_view.dart';
import '../components/widgets/campaign_details_skeleton.dart';
import '../data/memory_cache.dart';
import '../layouts/page_scaffold.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../models/campaign_stats.dart';
import '../models/prayer_content.dart';
import '../services/campaign_format.dart';
import '../services/campaign_names.dart';
import '../services/campaigns_service.dart';
import '../services/open_external.dart';
import '../services/prayer_content_service.dart';
import '../strings/app_strings.dart';
import '../strings/composed_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';
import '../components/cards/notify_card.dart';
import '../components/cards/section_card.dart';
import '../components/misc/video_embed.dart';
import '../components/buttons/next_step_button.dart';
import '../components/inputs/prayer_language_field.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';

/// A campaign's details: what its landing page and about page say, in two
/// tabs, with the app's sign-up button in place of the website's form. An
/// ended campaign shows its results and where to go next instead.
class CampaignDetailsScreen extends StatefulWidget {
  const CampaignDetailsScreen({
    super.key,
    this.slug,
    this.fromWizard = false,
    this.toStory = false,
  });

  final String? slug;

  /// When true, the screen was opened from the wizard's campaigns list.
  /// A successful selection via the "Select" button will pop with `true` so
  /// the wizard can advance past the confirm step.
  final bool fromWizard;

  /// Opens an ended campaign's page at the form to share a story.
  final bool toStory;

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  /// The pages come in the language the campaign is prayed in: the one the
  /// person picked for it, else the app's, else the site's default.
  String get _language => app.content.languageFor(widget.slug ?? '');

  @override
  void dispose() {
    // Home hears that the campaign has ended once this page is closed, so
    // its celebration doesn't open on top of the page.
    final detail = peekCached<CampaignDetail>(
      campaignDetailCacheKey(widget.slug ?? '', _language),
    );
    if (detail != null) unawaited(app.campaigns.noteEnded(detail.campaign));
    super.dispose();
  }

  Future<CampaignDetail> _load({bool forceRefresh = false}) {
    final slug = widget.slug;
    if (slug == null || slug.isEmpty) {
      return Future.error('Missing campaign slug');
    }
    return fetchCampaignDetail(
      slug,
      lang: _language,
      forceRefresh: forceRefresh,
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return CampaignTheme(
      brand: campaignBrandFor(widget.slug),
      child: BackgroundImageContainer(
        child: Scaffold(
          backgroundColor: Colors.transparent,
          appBar: SheetHeader(onClose: () => safeBack(context)),
          // The page runs from the header to the bottom edge and carries its
          // own padding (see [DetailsStack]), so the loading skeleton takes
          // exactly the same place.
          body: SafeArea(
            bottom: false,
            child: PageContainer(
              verticalPadding: 0,
              horizontalPadding: 0,
              // Picking another language for the campaign, or for the app,
              // loads the pages again in it.
              child: ListenableBuilder(
                listenable: Listenable.merge([
                  app.campaigns.state,
                  app.language.code,
                ]),
                builder: (context, _) => CachedDataBuilder<CampaignDetail>(
                  cacheKey: campaignDetailCacheKey(
                    widget.slug ?? '',
                    _language,
                  ),
                  // What was loaded before shows at once, and is always loaded
                  // again behind it: the champion may have changed a setting
                  // or the page since it was last opened.
                  fetch: ({forceRefresh = false}) => _load(forceRefresh: true),
                  keepPreviousWhileLoading: true,
                  loading: (context) => const CampaignDetailsSkeleton(),
                  error: (context, retry) => ErrorRetryView(
                    message: l.couldNotLoadCampaignDetailsMessage,
                    onRetry: retry,
                  ),
                  builder: (context, detail) => _DetailBody(
                    detail: detail,
                    fromWizard: widget.fromWizard,
                    toStory: widget.toStory,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Tab { landing, about, stats }

class _DetailBody extends StatefulWidget {
  const _DetailBody({
    required this.detail,
    required this.fromWizard,
    required this.toStory,
  });

  final CampaignDetail detail;
  final bool fromWizard;
  final bool toStory;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  _Tab _tab = _Tab.landing;

  final _storyKey = GlobalKey();

  @override
  void initState() {
    super.initState();
    if (!widget.toStory) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final form = _storyKey.currentContext;
      if (form == null) return;
      Scrollable.ensureVisible(
        form,
        duration: const Duration(milliseconds: 350),
        curve: Curves.easeOut,
      );
    });
  }

  CampaignDetail get detail => widget.detail;
  Campaign get campaign => widget.detail.campaign;

  Widget _subscribeButton(BuildContext context) => SubscribeCampaignButton(
    campaign: campaign,
    onAdded: widget.fromWizard
        ? () {
            if (Navigator.of(context).canPop()) {
              Navigator.of(context).pop(true);
            }
          }
        : null,
  );

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final ended = detail.between != null;
    // A [DetailsStack] rather than a plain scroll view: shown in a sheet,
    // dragging down from the top of the page pulls the sheet down after it.
    return DetailsStack(
      cards: [
        _Hero(campaign: campaign),
        if (!ended) _subscribeButton(context),
        if (!ended) _CampaignLanguageField(campaign: campaign),
        Center(
          child: SegmentedButton<_Tab>(
            segments: [
              ButtonSegment(value: _Tab.landing, label: Text(l.landingTab)),
              ButtonSegment(value: _Tab.about, label: Text(l.aboutTab)),
              // An ended campaign's own page is its final stats.
              if (!ended)
                ButtonSegment(value: _Tab.stats, label: Text(l.statsTab)),
            ],
            selected: {_tab},
            showSelectedIcon: false,
            onSelectionChanged: (v) => setState(() => _tab = v.first),
          ),
        ),
        ...switch (_tab) {
          _Tab.landing when ended => _betweenCards(context, l),
          _Tab.landing => _landingCards(context, l),
          _Tab.about => _aboutCards(l),
          _Tab.stats => [_StatsCard(campaign: campaign)],
        },
        ReportCampaignButton(campaign: campaign),
      ],
    );
  }

  /// The landing page's sections, in the champion's order.
  List<Widget> _landingCards(BuildContext context, AppStrings l) {
    final cards = <Widget>[];
    for (final key in detail.sections) {
      final Widget? card = switch (key) {
        'why' when detail.why != null => _HtmlCard(
          title: detail.text('landing.why.title', l.landingWhyTitle),
          html: detail.why!,
        ),
        'about' when detail.landingAbout != null => _HtmlCard(
          title: _aboutTitle(l),
          html: detail.landingAbout!,
        ),
        'goal' => _GoalCard(detail: detail),
        'stories' when detail.stories.isNotEmpty => _StoriesCard(
          title: detail.text('landing.stories.title', l.landingStoriesTitle),
          stories: detail.stories,
        ),
        'how' => _HowCard(detail: detail),
        'signup' => SectionCard.titled(
          title: detail.text('landing.signup.title', l.landingSignupTitle),
          children: [
            HyphenatedText(
              campaign.state == CampaignState.upcoming
                  ? campaignWhenLabel(campaign, l)
                  // The website's own line promises email reminders; only the
                  // champion's replaces the app's.
                  : detail.ownWording['landing.signup.intro'] ??
                        l.landingSignupIntro,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            _subscribeButton(context),
          ],
        ),
        'today' when detail.todayDay != null => _TodayCard(detail: detail),
        'share' => _ShareCard(detail: detail),
        'contact' => _ContactCard(detail: detail),
        _ => switch (detail.customSection(key)) {
          final custom? => _CustomCard(
            section: custom,
            siteUrl: campaign.siteUrl,
          ),
          null => null,
        },
      };
      if (card != null) cards.add(card);
    }
    if (detail.side.isNotEmpty) {
      cards.add(_SideCampaignsCard(campaign: campaign, side: detail.side));
    }
    return cards;
  }

  /// An ended campaign's page: thanks, results and what runs next.
  List<Widget> _betweenCards(BuildContext context, AppStrings l) {
    final between = detail.between!;
    final next = _againCampaign(between);
    return [
      SectionCard.titled(
        title: l.betweenThanks,
        children: [
          HyphenatedText(
            between.endMessage?.isNotEmpty == true
                ? between.endMessage!
                : l.betweenEnded,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
          if (between.next case NextStepPraying(:final campaign))
            HyphenatedText(
              l.betweenStillPraying(campaign),
              style: AppTypography.titleMedium,
              textAlign: TextAlign.center,
            ),
          if (NextStepButton.hasButton(between.next) || between.hasGuide)
            Wrap(
              alignment: WrapAlignment.center,
              spacing: AppSpacing.md,
              runSpacing: AppSpacing.md,
              children: [
                if (between.next case final step?
                    when NextStepButton.hasButton(step))
                  NextStepButton(step: step, siteSlug: campaign.siteSlug),
                if (between.hasGuide)
                  ActionButton(
                    label: l.betweenGuide,
                    color: ActionButtonColor.secondary,
                    isOutlined: true,
                    onPressed: () => context.push(
                      '/campaigns/${campaign.slug}/pray',
                      extra: {
                        'name': campaign.name,
                        'date': ?campaign.startDate,
                      },
                    ),
                  ),
              ],
            ),
        ],
      ),
      SectionCard.titled(
        title: l.betweenResults,
        children: [
          if (GoalProgressSummary.hasContent(campaign))
            GoalProgressSummary(campaign: campaign),
          if (between.stats case final stats?)
            StatsGrid(campaign: campaign, stats: stats),
        ],
      ),
      KeyedSubtree(
        key: _storyKey,
        child: StoryFormCard(campaign: campaign),
      ),
      if (next != null)
        SectionCard.titled(
          title: l.betweenAgainTitle(next.name),
          children: [
            HyphenatedText(
              campaignWhenLabel(next, l),
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            Center(
              child: ActionButton(
                label: l.openCampaign,
                color: ActionButtonColor.secondary,
                onPressed: () =>
                    pushOrSwapSheet<void>(context, '/campaigns/${next.slug}'),
              ),
            ),
          ],
        )
      else if (between.notify)
        NotifyCard(campaign: campaign),
    ];
  }

  /// The campaign the between page says runs next: the one on this site
  /// with that name, from the list already loaded.
  Campaign? _againCampaign(BetweenPage between) {
    final name = between.againCampaign;
    if (name == null) return null;
    for (final c in knownCampaigns()) {
      if (c.siteSlug == campaign.siteSlug &&
          c.name == name &&
          c.state != CampaignState.ended) {
        return c;
      }
    }
    return null;
  }

  List<Widget> _aboutCards(AppStrings l) => [
    if (detail.aboutHtml.isNotEmpty)
      _HtmlCard(title: _aboutTitle(l), html: detail.aboutHtml),
    if (detail.togetherHtml.isNotEmpty)
      _HtmlCard(
        title: detail.text('about.together_title', l.aboutTogetherTitle),
        html: detail.togetherHtml,
      ),
    SectionCard.titled(
      title: detail.text('about.prayertools_title', l.aboutPrayerToolsTitle),
      children: [
        for (final p
            in detail
                .text('about.prayertools_body', l.aboutPrayerToolsBody)
                .split('\n\n'))
          HyphenatedText(p, style: AppTypography.bodyMedium),
        IfCanGive(
          child: Center(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.favorite_outline),
              label: Text(l.giveToPrayerTools),
              onPressed: () => openPlatformLink(context, (p) => p.donateUrl),
            ),
          ),
        ),
      ],
    ),
  ];

  /// The champion's title for the about section, or the website's own: "About Ramadan" for a
  /// Ramadan campaign, otherwise "About this campaign".
  String _aboutTitle(AppStrings l) => detail.text(
    'landing.about.title',
    campaign.template == CampaignTemplate.ramadan
        ? l.landingAboutTitleRamadan
        : l.landingAboutTitle,
  );
}

class _Hero extends StatelessWidget {
  const _Hero({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final credit = campaign.imageCredit;
    return ElevatedAppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.lg,
        children: [
          LayoutBuilder(
            builder: (context, constraints) => Stack(
              children: [
                CampaignImage(
                  look: CampaignLook.of(campaign),
                  size: constraints.maxWidth,
                  height: 200,
                ),
                if (credit != null && credit.isNotEmpty)
                  Positioned(
                    right: AppSpacing.lg,
                    bottom: AppSpacing.lg,
                    child: CreditPopoverButton(credit: credit),
                  ),
              ],
            ),
          ),
          Column(
            spacing: AppSpacing.xs,
            children: [
              HyphenatedText(
                campaign.name,
                textAlign: TextAlign.center,
                style: AppTypography.titleLarge,
              ),
              if (campaign.showsSiteName)
                HyphenatedText(
                  campaign.siteName,
                  textAlign: TextAlign.center,
                  style: AppTypography.titleMedium,
                ),
              HyphenatedText(
                campaignWhenLabel(campaign, l),
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(
                  color: context.palette.secondary,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
          if (campaign.subtitle case final subtitle? when subtitle.isNotEmpty)
            HyphenatedText(
              subtitle,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
        ],
      ),
    );
  }
}

/// A section whose text the champion wrote in the site's editor, which the
/// server sends as HTML.
class _HtmlCard extends StatelessWidget {
  const _HtmlCard({required this.title, required this.html});

  final String title;
  final String html;

  @override
  Widget build(BuildContext context) {
    return SectionCard.titled(title: title, children: [_Html(html)]);
  }
}

class _Html extends StatelessWidget {
  const _Html(this.html);

  final String html;

  @override
  Widget build(BuildContext context) {
    return HtmlWidget(
      html,
      textStyle: AppTypography.bodyMedium.copyWith(color: context.palette.text),
      onTapUrl: openExternal,
    );
  }
}

/// "Our progress": where the campaign stands, then how far it is towards its
/// goal, in the website's words and order.
class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.detail});

  final CampaignDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final c = detail.campaign;
    final standing = switch (detail.run) {
      final run? => campaignStanding(c, run, l),
      null => null,
    };
    final signedUp = signedUpSinceLabel(detail, l);
    final muted = context.palette.textMuted;
    return SectionCard.titled(
      title: detail.text('landing.goal.title', l.landingGoalTitle),
      children: [
        if (standing != null)
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppSpacing.xs,
            children: [
              HyphenatedText(
                standing.headline,
                textAlign: TextAlign.center,
                style: AppTypography.h1,
              ),
              if (standing.detail case final detail?)
                HyphenatedText(
                  detail,
                  textAlign: TextAlign.center,
                  style: AppTypography.bodyMedium.copyWith(
                    fontWeight: FontWeight.w500,
                  ),
                ),
              HyphenatedText(
                standing.dates,
                textAlign: TextAlign.center,
                style: AppTypography.bodySmall.copyWith(color: muted),
              ),
            ],
          ),
        if (GoalProgressSummary.hasContent(c))
          Padding(
            padding: const EdgeInsets.only(top: AppSpacing.sm),
            child: GoalProgressSummary(campaign: c),
          ),
        if (signedUp != null)
          HyphenatedText(
            signedUp,
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall.copyWith(color: muted),
          ),
        if (detail.prayingNow > 0) _PrayingNow(count: detail.prayingNow),
        if (detail.run case final run?)
          if (run.calendar case final calendar?) ...[
            const Divider(),
            GoalCalendarView(calendar: calendar, today: run.today),
          ],
      ],
    );
  }
}

/// How many people are praying at this moment, after a green dot.
class _PrayingNow extends StatelessWidget {
  const _PrayingNow({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      spacing: AppSpacing.sm,
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: context.palette.success,
            shape: BoxShape.circle,
          ),
          child: const SizedBox.square(dimension: 8),
        ),
        Flexible(
          child: HyphenatedText(
            AppStrings.of(context).peoplePrayingNow(count, '$count'),
            style: AppTypography.bodySmall,
          ),
        ),
      ],
    );
  }
}

class _StoriesCard extends StatelessWidget {
  const _StoriesCard({required this.title, required this.stories});

  final String title;

  final List<CampaignStory> stories;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return SectionCard.titled(
      title: title,
      children: [
        for (final story in stories)
          DecoratedBox(
            decoration: BoxDecoration(
              color: context.palette.surfaceMuted,
              borderRadius: BorderRadius.circular(12),
            ),
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: AppSpacing.sm,
                children: [
                  HyphenatedText(story.body, style: AppTypography.bodyMedium),
                  HyphenatedText(
                    '— ${story.name?.isNotEmpty == true ? story.name! : l.storyAnonymous}',
                    style: AppTypography.caption,
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _HowCard extends StatelessWidget {
  const _HowCard({required this.detail});

  final CampaignDetail detail;

  static const List<IconData> _icons = [
    Icons.edit_outlined,
    Icons.notifications_active_outlined,
    Icons.schedule_outlined,
    Icons.favorite_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return SectionCard.titled(
      title: detail.text('landing.how.title', l.landingHowTitle),
      children: [
        Wrap(
          alignment: WrapAlignment.center,
          spacing: AppSpacing.lg,
          runSpacing: AppSpacing.xl,
          children: [
            for (final (i, step) in l.landingHowSteps.indexed)
              SizedBox(
                width: 130,
                child: Column(
                  spacing: AppSpacing.sm,
                  children: [
                    CircleAvatar(
                      radius: 26,
                      backgroundColor: context.palette.primary.withValues(
                        alpha: 0.1,
                      ),
                      child: Icon(
                        _icons[i % _icons.length],
                        color: context.palette.primary,
                      ),
                    ),
                    HyphenatedText(
                      detail.text('landing.how.step${i + 1}', step),
                      textAlign: TextAlign.center,
                      style: AppTypography.bodySmall.copyWith(
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ],
    );
  }
}

/// Today's prayer, cut short, with a button through to the whole of it.
class _TodayCard extends StatelessWidget {
  const _TodayCard({required this.detail});

  final CampaignDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return SectionCard.titled(
      title: detail.text('landing.today.title', l.landingTodayTitle),
      children: [
        FutureBuilder<PrayerContentResponse>(
          future: fetchPrayerContent(
            slug: detail.slug,
            day: app.content.currentDay(detail.slug),
          ),
          builder: (context, snapshot) {
            final block = snapshot.data?.blocks.firstOrNull;
            if (block == null) return const SizedBox.shrink();
            return ConstrainedBox(
              constraints: const BoxConstraints(maxHeight: 320),
              child: ShaderMask(
                blendMode: BlendMode.dstIn,
                shaderCallback: (rect) => const LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [0.75, 1],
                  colors: [Colors.black, Colors.transparent],
                ).createShader(rect),
                child: ClipRect(
                  child: SingleChildScrollView(
                    physics: const NeverScrollableScrollPhysics(),
                    child: PrayerDocView(doc: block.doc),
                  ),
                ),
              ),
            );
          },
        ),
        Center(
          child: ActionButton(
            label: l.continuePraying,
            color: ActionButtonColor.secondary,
            onPressed: () => context.push('/campaigns/${detail.slug}/pray'),
          ),
        ),
      ],
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.detail});

  final CampaignDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final title = detail.text('landing.share.title', l.landingShareTitle);
    return SectionCard.titled(
      title: title,
      children: [
        HyphenatedText(
          detail.text('landing.share.body', l.landingShareBody),
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
        Center(
          child: ActionButton(
            label: title,
            isOutlined: true,
            color: ActionButtonColor.white,
            onPressed: () =>
                shareCampaign(context, slug: detail.slug, name: detail.name),
          ),
        ),
      ],
    );
  }
}

/// Writing to the champion, in a sheet.
class _ContactCard extends StatelessWidget {
  const _ContactCard({required this.detail});

  final CampaignDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final title = detail.text('landing.contact.title', l.landingContactTitle);
    return SectionCard.titled(
      title: title,
      children: [
        HyphenatedText(
          detail.text('landing.contact.body', l.landingContactBody),
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
        Center(
          child: OutlinedButton.icon(
            icon: const Icon(Icons.mail_outline),
            label: Text(title),
            onPressed: () => showContactSheet(
              context,
              campaign: detail.campaign,
              title: title,
            ),
          ),
        ),
      ],
    );
  }
}

/// The Stats tab, as the website's Stats page: how far the goal is, then the
/// campaign's numbers.
class _StatsCard extends StatelessWidget {
  const _StatsCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final lang = app.content.languageFor(campaign.slug);
    return SectionCard.titled(
      title: l.statsTitle,
      children: [
        if (GoalProgressSummary.hasContent(campaign))
          GoalProgressSummary(campaign: campaign),
        CachedDataBuilder<CampaignStats>(
          cacheKey: campaignStatsCacheKey(campaign.slug, lang),
          // Always the latest, with what was seen before shown meanwhile.
          fetch: ({forceRefresh = false}) =>
              fetchCampaignStats(campaign.slug, lang: lang, forceRefresh: true),
          keepPreviousWhileLoading: true,
          loading: (context) => const Padding(
            padding: EdgeInsets.all(AppSpacing.xl),
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (context, retry) => ErrorRetryView(
            message: l.couldNotLoadCampaignDetailsMessage,
            onRetry: retry,
          ),
          builder: (context, stats) =>
              StatsGrid(campaign: campaign, stats: stats),
        ),
      ],
    );
  }
}

class _CustomCard extends StatelessWidget {
  const _CustomCard({required this.section, this.siteUrl});

  final CustomSection section;

  /// The site's address, the page the video player sees itself in.
  final String? siteUrl;

  @override
  Widget build(BuildContext context) {
    return SectionCard.titled(
      title: section.heading,
      children: [
        if (section.imageUrl case final image? when image.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) => AppImage(
              url: image,
              size: constraints.maxWidth,
              height: constraints.maxWidth * 9 / 16,
              radius: 12,
              semanticLabel: section.heading,
            ),
          ),
        if (section.video case final video?)
          VideoEmbed(video: video, baseUrl: siteUrl),
        _Html(section.html),
        if (section.buttonUrl case final url? when url.isNotEmpty)
          Center(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: Text(section.buttonLabel ?? url),
              onPressed: () => openExternal(url),
            ),
          ),
      ],
    );
  }
}

/// The site's other campaigns that the landing page points to.
class _SideCampaignsCard extends StatelessWidget {
  const _SideCampaignsCard({required this.campaign, required this.side});

  final Campaign campaign;
  final List<SideCampaignLink> side;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final now = side.where((s) => s.state == CampaignState.active).toList();
    final soon = side.where((s) => s.state == CampaignState.upcoming).toList();
    return SectionCard.titled(
      title: now.isNotEmpty ? l.landingSideNow : l.landingSideSoon,
      children: [
        for (final s in [...now, ...soon])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.name, style: AppTypography.bodyMedium),
            subtitle: Text(
              campaignRunLabel(s.state, s.startDate, s.endDate, l),
              style: AppTypography.caption,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => pushOrSwapSheet<void>(
              context,
              '/campaigns/${campaignKey(campaign.siteSlug, s.campaignSlug)}',
            ),
          ),
      ],
    );
  }
}

/// The language this campaign is prayed in, once the person follows it and
/// the site offers more than one (decision D13).
class _CampaignLanguageField extends StatelessWidget {
  const _CampaignLanguageField({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    if (campaign.languages.length < 2) return const SizedBox.shrink();
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: app.campaigns.state,
      builder: (context, groups, _) {
        final followed = groups.bySlug(campaign.slug);
        if (followed == null) return const SizedBox.shrink();
        return PrayerLanguageField(
          sameAsApp: true,
          languages: campaign.languages,
          value: followed.language,
          onChanged: (code) => app.campaigns.setLanguage(campaign.slug, code),
        );
      },
    );
  }
}
