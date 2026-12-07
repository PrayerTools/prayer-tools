import 'package:flutter_widget_from_html_core/flutter_widget_from_html_core.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../components/buttons/action_button.dart';
import '../components/buttons/subscribe_campaign_button.dart';
import '../components/cards/details_cards.dart';
import '../components/cards/elevated_card.dart';
import '../components/misc/background_image_container.dart';
import '../components/misc/cached_data_builder.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/credit_popover_button.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/share_campaign_modal.dart';
import '../components/misc/titles.dart';
import '../components/nav/root_pop_scope.dart';
import '../components/nav/sheet_header.dart';
import '../components/nav/sheet_page.dart';
import '../components/prayer_content/prayer_doc_view.dart';
import '../components/widgets/campaign_details_skeleton.dart';
import '../config/app_links.dart';
import '../layouts/page_scaffold.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../models/prayer_content.dart';
import '../services/campaign_format.dart';
import '../services/campaign_names.dart';
import '../services/campaigns_service.dart';
import '../services/locale_controller.dart';
import '../services/prayer_content_service.dart';
import '../strings/app_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';

/// A campaign's details: what its landing page and about page say, in two
/// tabs, with the app's sign-up button in place of the website's form. An
/// ended campaign shows its results and where to go next instead.
class CampaignDetailsScreen extends StatefulWidget {
  const CampaignDetailsScreen({super.key, this.slug, this.fromWizard = false});

  final String? slug;

  /// When true, the screen was opened from the wizard's campaigns list.
  /// A successful selection via the "Select" button will pop with `true` so
  /// the wizard can advance past the confirm step.
  final bool fromWizard;

  @override
  State<CampaignDetailsScreen> createState() => _CampaignDetailsScreenState();
}

class _CampaignDetailsScreenState extends State<CampaignDetailsScreen> {
  Future<CampaignDetail> _load({bool forceRefresh = false}) {
    final slug = widget.slug;
    if (slug == null || slug.isEmpty) {
      return Future.error('Missing campaign slug');
    }
    return fetchCampaignDetail(
      slug,
      lang: localeController.value.languageCode,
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
              child: CachedDataBuilder<CampaignDetail>(
                cacheKey: campaignDetailCacheKey(
                  widget.slug ?? '',
                  localeController.value.languageCode,
                ),
                fetch: _load,
                loading: (context) => const CampaignDetailsSkeleton(),
                error: (context, retry) => _ErrorView(
                  message: l.couldNotLoadCampaignDetailsMessage,
                  onRetry: retry,
                ),
                builder: (context, detail) =>
                    _DetailBody(detail: detail, fromWizard: widget.fromWizard),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

enum _Tab { landing, about }

class _DetailBody extends StatefulWidget {
  const _DetailBody({required this.detail, required this.fromWizard});

  final CampaignDetail detail;
  final bool fromWizard;

  @override
  State<_DetailBody> createState() => _DetailBodyState();
}

class _DetailBodyState extends State<_DetailBody> {
  _Tab _tab = _Tab.landing;

  CampaignDetail get detail => widget.detail;
  Campaign get campaign => widget.detail.campaign;

  Widget _subscribeButton(BuildContext context) => SubscribeCampaignButton(
    slug: campaign.slug,
    name: campaign.name,
    imageUrl: campaign.imageUrl,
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
        Center(
          child: SegmentedButton<_Tab>(
            segments: [
              ButtonSegment(value: _Tab.landing, label: Text(l.landingTab)),
              ButtonSegment(value: _Tab.about, label: Text(l.aboutTab)),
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
        },
      ],
    );
  }

  /// The landing page's sections, in the champion's order.
  List<Widget> _landingCards(BuildContext context, AppStrings l) {
    final cards = <Widget>[];
    for (final key in detail.sections) {
      final Widget? card = switch (key) {
        'why' when detail.why != null => _HtmlCard(
          title: l.landingWhyTitle,
          html: detail.why!,
        ),
        'about' when detail.landingAbout != null => _HtmlCard(
          title: _aboutTitle(l),
          html: detail.landingAbout!,
        ),
        'goal' => _GoalCard(detail: detail),
        'stories' when detail.stories.isNotEmpty => _StoriesCard(
          stories: detail.stories,
        ),
        'how' => const _HowCard(),
        'signup' => _SectionCard(
          title: l.landingSignupTitle,
          children: [
            HyphenatedText(
              campaign.state == CampaignState.upcoming
                  ? campaignWhenLabel(campaign, l)
                  : l.landingSignupIntro,
              style: AppTypography.bodyMedium,
              textAlign: TextAlign.center,
            ),
            _subscribeButton(context),
          ],
        ),
        'today' when detail.todayDay != null => _TodayCard(campaign: campaign),
        'share' => _ShareCard(campaign: campaign),
        'contact' when campaign.siteUrl != null => _LinkCard(
          title: l.landingContactTitle,
          body: l.landingContactBody,
          label: l.landingContactTitle,
          icon: Icons.mail_outline,
          url: '${campaign.siteUrl}/contact',
        ),
        _ => switch (detail.customSection(key)) {
          final custom? => _CustomCard(section: custom),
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
      _SectionCard(
        title: l.betweenThanks,
        children: [
          HyphenatedText(
            between.endMessage?.isNotEmpty == true
                ? between.endMessage!
                : l.betweenEnded,
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      _SectionCard(
        title: l.betweenResults,
        children: [
          if (between.progress?.percent case final percent?)
            _ProgressBar(percent: percent, label: l.goalPercent(percent)),
          HyphenatedText(
            l.nCommitments(between.commitments),
            style: AppTypography.bodyMedium,
            textAlign: TextAlign.center,
          ),
        ],
      ),
      if (next != null)
        _SectionCard(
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
                    pushSheet<void>(context, '/campaigns/${next.slug}'),
              ),
            ),
          ],
        )
      else if (between.notify && campaign.siteUrl != null)
        _LinkCard(
          title: l.betweenNotifyTitle,
          label: l.betweenNotifyButton,
          icon: Icons.notifications_outlined,
          url: '${campaign.siteUrl}/${campaign.campaignSlug}/notify',
        ),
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
      _HtmlCard(title: l.aboutTogetherTitle, html: detail.togetherHtml),
    _SectionCard(
      title: l.aboutPrayerToolsTitle,
      children: [
        for (final p in l.aboutPrayerToolsBody.split('\n\n'))
          HyphenatedText(p, style: AppTypography.bodyMedium),
      ],
    ),
  ];

  /// The website's own title for the about section: "About Ramadan" for a
  /// Ramadan campaign, otherwise "About this campaign".
  String _aboutTitle(AppStrings l) =>
      campaign.template == CampaignTemplate.ramadan
      ? l.landingAboutTitleRamadan
      : l.landingAboutTitle;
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
                  name: campaign.name,
                  imageUrl: campaign.imageUrl,
                  logoUrl: campaign.logoUrl,
                  brandColor: campaign.brandColor,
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

/// A titled card of the details page.
class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});

  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return ElevatedAppCard(
      padding: AppSpacing.xl,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppSpacing.md,
        children: [
          H2(title, textAlign: TextAlign.center),
          ...children,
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
    return _SectionCard(title: title, children: [_Html(html)]);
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
      onTapUrl: (url) =>
          launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
    );
  }
}

class _GoalCard extends StatelessWidget {
  const _GoalCard({required this.detail});

  final CampaignDetail detail;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final c = detail.campaign;
    return _SectionCard(
      title: l.landingGoalTitle,
      children: [
        HyphenatedText(
          campaignWhenLabel(c, l),
          textAlign: TextAlign.center,
          style: AppTypography.titleMedium,
        ),
        if (c.progress?.percent case final percent?)
          _ProgressBar(percent: percent, label: l.goalPercent(percent)),
        HyphenatedText(
          l.nPeopleCommitted(c.peopleCommitted),
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
        if (detail.signedUp case final signedUp?
            when signedUp > 0 && c.startDate != null)
          HyphenatedText(
            l.signedUpSince(
              signedUp,
              MaterialLocalizations.of(context).formatMediumDate(c.startDate!),
            ),
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
        if (detail.prayingNow > 0)
          HyphenatedText(
            l.prayingWithYou(detail.prayingNow),
            textAlign: TextAlign.center,
            style: AppTypography.bodySmall,
          ),
      ],
    );
  }
}

class _ProgressBar extends StatelessWidget {
  const _ProgressBar({required this.percent, required this.label});

  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Column(
          spacing: AppSpacing.xs,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(999),
              child: LinearProgressIndicator(
                value: (percent / 100).clamp(0, 1).toDouble(),
                minHeight: AppTypography.md,
                backgroundColor: context.palette.surfaceMuted,
                valueColor: AlwaysStoppedAnimation<Color>(
                  context.palette.secondary,
                ),
              ),
            ),
            Text(label, style: AppTypography.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _StoriesCard extends StatelessWidget {
  const _StoriesCard({required this.stories});

  final List<CampaignStory> stories;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return _SectionCard(
      title: l.landingStoriesTitle,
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
  const _HowCard();

  static const List<IconData> _icons = [
    Icons.edit_outlined,
    Icons.notifications_active_outlined,
    Icons.schedule_outlined,
    Icons.favorite_outline,
  ];

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return _SectionCard(
      title: l.landingHowTitle,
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
                      step,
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
  const _TodayCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return _SectionCard(
      title: l.landingTodayTitle,
      children: [
        FutureBuilder<PrayerContentResponse>(
          future: fetchPrayerContent(
            slug: campaign.slug,
            date: DateTime.now(),
            language: localeController.value.languageCode,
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
            onPressed: () => context.push('/campaigns/${campaign.slug}/pray'),
          ),
        ),
      ],
    );
  }
}

class _ShareCard extends StatelessWidget {
  const _ShareCard({required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final url = AppLinks.campaign(campaign.slug).toString();
    return _SectionCard(
      title: l.landingShareTitle,
      children: [
        HyphenatedText(
          l.landingShareBody,
          textAlign: TextAlign.center,
          style: AppTypography.bodyMedium,
        ),
        Center(
          child: ActionButton(
            label: l.landingShareTitle,
            isOutlined: true,
            color: ActionButtonColor.white,
            onPressed: () => showShareCampaignModal(
              context,
              url: url,
              campaignName: campaign.name,
              onShareLink: (origin) => SharePlus.instance.share(
                ShareParams(
                  text: '${l.shareMessage(campaign.name)} $url',
                  sharePositionOrigin: origin,
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// A section whose action happens on the website, such as the contact form.
class _LinkCard extends StatelessWidget {
  const _LinkCard({
    required this.title,
    required this.label,
    required this.icon,
    required this.url,
    this.body,
  });

  final String title;
  final String? body;
  final String label;
  final IconData icon;
  final String url;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: title,
      children: [
        if (body case final body?)
          HyphenatedText(
            body,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
        Center(
          child: OutlinedButton.icon(
            icon: Icon(icon),
            label: Text(label),
            onPressed: () =>
                launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication),
          ),
        ),
      ],
    );
  }
}

class _CustomCard extends StatelessWidget {
  const _CustomCard({required this.section});

  final CustomSection section;

  @override
  Widget build(BuildContext context) {
    return _SectionCard(
      title: section.heading,
      children: [
        if (section.imageUrl case final image? when image.isNotEmpty)
          LayoutBuilder(
            builder: (context, constraints) => CampaignImage(
              name: section.heading,
              imageUrl: image,
              size: constraints.maxWidth,
              height: constraints.maxWidth * 9 / 16,
              radius: 12,
            ),
          ),
        _Html(section.html),
        if (section.buttonUrl case final url? when url.isNotEmpty)
          Center(
            child: OutlinedButton.icon(
              icon: const Icon(Icons.open_in_new),
              label: Text(section.buttonLabel ?? url),
              onPressed: () => launchUrl(
                Uri.parse(url),
                mode: LaunchMode.externalApplication,
              ),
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
    return _SectionCard(
      title: now.isNotEmpty ? l.landingSideNow : l.landingSideSoon,
      children: [
        for (final s in [...now, ...soon])
          ListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(s.name, style: AppTypography.bodyMedium),
            subtitle: Text(
              campaignStateLabel(s.state, l),
              style: AppTypography.caption,
            ),
            trailing: const Icon(Icons.chevron_right),
            onTap: () => pushSheet<void>(
              context,
              '/campaigns/${campaignKey(campaign.siteSlug, s.campaignSlug)}',
            ),
          ),
      ],
    );
  }
}

class _ErrorView extends StatelessWidget {
  const _ErrorView({required this.message, required this.onRetry});

  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(AppSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            HyphenatedText(
              message,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
            const SizedBox(height: AppSpacing.lg),
            FilledButton(
              onPressed: onRetry,
              child: HyphenatedText(AppStrings.of(context).retry),
            ),
          ],
        ),
      ),
    );
  }
}
