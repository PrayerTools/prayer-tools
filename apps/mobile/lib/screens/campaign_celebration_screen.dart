import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../components/buttons/action_button.dart';
import '../components/buttons/next_step_button.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/close_icon.dart';
import '../components/misc/confetti_cannons.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/misc/share_campaign_modal.dart';
import '../components/nav/sheet_page.dart';
import '../layouts/page_scaffold.dart';
import '../models/campaign.dart';
import '../models/campaign_detail.dart';
import '../services/campaign_renewal.dart';
import '../services/campaign_subscription_flow.dart';
import '../services/campaigns_service.dart';
import '../services/review_prompt.dart';
import '../state/app_state.dart';
import '../state/past_campaigns.dart';
import '../state/subscribed_campaigns.dart';
import '../strings/app_strings.dart';
import '../strings/composed_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';
import 'renew_campaign_screen.dart';

/// Celebrates a followed campaign that has ended: thanks the person, shows
/// what they prayed, and offers the champion's way on, the final stats,
/// sharing a story or the campaign, or clearing it from Home. Clearing
/// keeps it, with its prayers, among the past campaigns in Settings.
///
/// Shown once by itself when Home first sees the campaign ended
/// ([CelebrateEndedCampaigns]), and again from the campaign's card.
Future<void> showCampaignCelebration(
  BuildContext context,
  SubscribedCampaign group,
) async {
  unawaited(app.past.markCelebrated(group.slug));
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute<void>(
      fullscreenDialog: true,
      builder: (_) => CampaignCelebrationScreen(group: group),
    ),
  );
}

class CampaignCelebrationScreen extends StatelessWidget {
  const CampaignCelebrationScreen({super.key, required this.group});

  final SubscribedCampaign group;

  @override
  Widget build(BuildContext context) {
    final look = CampaignLook.known(
      group.slug,
      name: group.name,
      imageUrl: group.imageUrl,
    );
    return CampaignTheme(
      brand: look.brandColor,
      child: Builder(builder: (context) => _screen(context, look)),
    );
  }

  Widget _screen(BuildContext context, CampaignLook look) {
    final l = AppStrings.of(context);
    final p = context.palette;
    return Scaffold(
      backgroundColor: p.background,
      body: SafeArea(
        child: Stack(
          children: [
            Center(
              child: SingleChildScrollView(
                child: PageContainer(
                  maxWidth: 520,
                  child: Column(
                    spacing: AppSpacing.xl,
                    children: [
                      Icon(Icons.celebration, size: 48, color: p.primary),
                      CampaignImage(look: look, size: 160),
                      Semantics(
                        header: true,
                        child: HyphenatedText(
                          l.campaignEndedTitle(group.name),
                          style: AppTypography.h2,
                          textAlign: TextAlign.center,
                        ),
                      ),
                      HyphenatedText(
                        l.campaignEndedThanks,
                        style: AppTypography.bodyLarge,
                        textAlign: TextAlign.center,
                      ),
                      ValueListenableBuilder<List<PastCampaign>>(
                        valueListenable: app.past.state,
                        builder: (context, _, _) =>
                            _Totals(entry: app.past.byKey(group.slug)),
                      ),
                      _WayOn(slug: group.slug),
                      // The end is a moment people are likely to invite
                      // others, to its next campaign or to pray the same way.
                      ActionButton.fullWidth(
                        label: l.share,
                        color: ActionButtonColor.white,
                        isOutlined: true,
                        onPressed: () => shareCampaign(
                          context,
                          slug: group.slug,
                          name: group.name,
                        ),
                      ),
                      ActionButton.fullWidth(
                        label: l.clearFromHome,
                        color: ActionButtonColor.white,
                        isOutlined: true,
                        onPressed: () async {
                          Navigator.of(context).pop();
                          await leaveCampaignKeepingHistory(group.slug);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ),
            PositionedDirectional(
              top: AppSpacing.sm,
              end: AppSpacing.sm,
              child: IconButton(
                icon: CloseIcon(color: p.text),
                tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
            Positioned.fill(
              child: ConfettiCannons(
                colors: [
                  p.primary,
                  p.primaryTint,
                  p.secondary,
                  p.success,
                  p.warning,
                  p.partial,
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The ways on: the champion's own call to action or the campaign it hands on
/// to first, when the campaign's ended page gives one, then its final stats
/// and the form to share a story, both on that page. "You're still praying
/// with X" shows above them.
class _WayOn extends StatefulWidget {
  const _WayOn({required this.slug});

  final String slug;

  @override
  State<_WayOn> createState() => _WayOnState();
}

class _WayOnState extends State<_WayOn> {
  late final Future<CampaignDetail> _detail = fetchCampaignDetail(
    widget.slug,
    lang: app.content.languageFor(widget.slug),
  );

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final slug = widget.slug;
    return FutureBuilder<CampaignDetail>(
      future: _detail,
      builder: (context, snapshot) {
        final next = snapshot.data?.between?.next;
        final site = parseCampaignKey(slug)?.$1;
        return Column(
          spacing: AppSpacing.xl,
          children: [
            if (next case NextStepPraying(:final campaign))
              HyphenatedText(
                l.betweenStillPraying(campaign),
                style: AppTypography.titleMedium,
                textAlign: TextAlign.center,
              ),
            if (next != null && site != null && NextStepButton.hasButton(next))
              NextStepButton(step: next, siteSlug: site, fullWidth: true),
            for (final (label, story) in [
              (l.seeTheStats, false),
              (l.shareYourStory, true),
            ])
              ActionButton.fullWidth(
                label: label,
                onPressed: () => pushSheet<void>(
                  context,
                  '/campaigns/$slug',
                  extra: {'story': story},
                ),
              ),
          ],
        );
      },
    );
  }
}

/// What the person prayed in the campaign, as the server counted it. Nothing
/// until the server has listed the campaign among the past ones, or when
/// they never recorded a prayer.
class _Totals extends StatelessWidget {
  const _Totals({required this.entry});

  final PastCampaign? entry;

  @override
  Widget build(BuildContext context) {
    final e = entry;
    if (e == null || e.prayers == 0) return const SizedBox.shrink();
    final l = AppStrings.of(context);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: AppSpacing.xxl,
      runSpacing: AppSpacing.md,
      children: [
        _stat(context, Icons.favorite, l.prayersCount(e.prayers)),
        if (e.minutes > 0)
          _stat(context, Icons.schedule, l.prayedTime(e.minutes)),
      ],
    );
  }

  Widget _stat(BuildContext context, IconData icon, String label) => Row(
    mainAxisSize: MainAxisSize.min,
    spacing: AppSpacing.sm,
    children: [
      Icon(icon, color: context.palette.primary),
      HyphenatedText(label, style: AppTypography.titleMedium),
    ],
  );
}

/// Celebrates each followed campaign once, by itself, when Home sees it has
/// ended, and asks once, for each ongoing campaign whose prayer times have
/// run out, whether to sign up for more or leave ([showRenewCampaign]).
/// Wraps Home's content and acts only while Home is the screen in view, so
/// it never opens over another tab, Settings or a sheet; anything missed
/// then waits for the person's next visit to Home.
class CelebrateEndedCampaigns extends StatefulWidget {
  const CelebrateEndedCampaigns({super.key, required this.child});

  final Widget child;

  @override
  State<CelebrateEndedCampaigns> createState() =>
      _CelebrateEndedCampaignsState();
}

class _CelebrateEndedCampaignsState extends State<CelebrateEndedCampaigns> {
  bool _showing = false;

  @override
  void initState() {
    super.initState();
    app.campaigns.state.addListener(_check);
    app.prayerTimes.state.addListener(_check);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Depends on whether Home's tab is in view, so this runs again when the
    // person comes back to it.
    if (TickerMode.valuesOf(context).enabled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _check());
    }
  }

  @override
  void dispose() {
    app.campaigns.state.removeListener(_check);
    app.prayerTimes.state.removeListener(_check);
    super.dispose();
  }

  Future<void> _check() async {
    if (_showing || !mounted || !TickerMode.valuesOf(context).enabled) return;
    if (ModalRoute.of(context)?.isCurrent == false) return;
    final next = app.campaigns.value.list
        .where((g) => g.hasEnded && !app.past.celebrated(g.slug))
        .firstOrNull;
    final renew = next == null
        ? currentRenewals().where((r) => !renewPrompted(r)).firstOrNull
        : null;
    if (next == null && renew == null) return;
    _showing = true;
    if (next != null) {
      await showCampaignCelebration(context, next);
      await maybeAskForReview(campaignEnded: true);
    } else if (renew != null) {
      await showRenewCampaign(context, renew);
    }
    _showing = false;
    // Another may have ended at the same time.
    if (mounted) await _check();
  }

  @override
  Widget build(BuildContext context) => widget.child;
}
