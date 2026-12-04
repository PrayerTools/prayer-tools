import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

import '../components/buttons/action_button.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/cards/campaign_carousel.dart';
import '../components/prayer_content/prayer_session_view.dart';
import '../strings/app_strings.dart';
import '../layouts/page_scaffold.dart';
import '../router.dart';
import '../services/prayer_content_service.dart';
import '../services/locale_controller.dart';
import '../services/pray_override_controller.dart';
import '../services/subscribed_campaigns_controller.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';
import '../services/campaign_names.dart';

class PrayScreen extends StatefulWidget {
  const PrayScreen({super.key});

  @override
  State<PrayScreen> createState() => _PrayScreenState();
}

class _PrayScreenState extends State<PrayScreen> {
  /// How long the active group has to stay put, while the tab is out of view,
  /// before the tab rebuilds for it.
  static const Duration _offscreenSettle = Duration(milliseconds: 700);

  /// The group whose prayer is on the tab. Follows the active group straight
  /// away while the tab is in view; while it isn't, only once the active group
  /// has settled. Swiping through the home screen's cards changes the active
  /// group at the end of every swipe, and each change tears the prayer session
  /// down and builds the next one — on the very frames the home screen is
  /// still settling. Waiting builds once, for the group the user stopped on,
  /// after they have.
  String? _shownSlug;
  Timer? _settle;

  @override
  void initState() {
    super.initState();
    _shownSlug = campaignsController.value.active?.slug;
    _prefetchAround(_shownSlug);
    campaignsController.addListener(_onGroupsChanged);
    appRouter.routerDelegate.addListener(_onRouteChanged);
  }

  @override
  void dispose() {
    _settle?.cancel();
    campaignsController.removeListener(_onGroupsChanged);
    appRouter.routerDelegate.removeListener(_onRouteChanged);
    super.dispose();
  }

  void _onGroupsChanged() {
    final slug = campaignsController.value.active?.slug;
    _settle?.cancel();
    if (slug == _shownSlug) return;
    // Started now, not once the tab rebuilds: by the time the user looks, the
    // prayer is ready and the switch is a slide rather than a skeleton.
    _prefetchAround(slug);
    if (_isOnPrayRoute() || slug == null || _shownSlug == null) {
      _show(slug);
      return;
    }
    _settle = Timer(_offscreenSettle, () => _show(slug));
  }

  /// Arriving on the tab before the wait is up shows the right group anyway.
  void _onRouteChanged() {
    if (_settle?.isActive != true || !_isOnPrayRoute()) return;
    _settle!.cancel();
    _show(campaignsController.value.active?.slug);
  }

  void _show(String? slug) {
    if (!mounted || slug == _shownSlug) return;
    setState(() => _shownSlug = slug);
  }

  /// Today's prayer for [slug] and for the groups either side of it in the
  /// switcher — the ones a swipe reaches next — so moving between them never
  /// waits on the network. One request at a time, [slug]'s first.
  Future<void> _prefetchAround(String? slug) async {
    if (slug == null) return;
    final list = campaignsController.value.list;
    final i = list.indexWhere((g) => g.slug == slug);
    final slugs = [
      slug,
      if (i > 0) list[i - 1].slug,
      if (i >= 0 && i < list.length - 1) list[i + 1].slug,
    ];
    final language = localeController.value.languageCode;
    final today = DateTime.now();
    for (final s in slugs) {
      await prefetchPrayer(slug: s, date: today, language: language);
    }
  }

  @override
  Widget build(BuildContext context) {
    // A deep-link override (`/<slug>/prayer`) takes precedence over the user's
    // own subscriptions for this visit; it is cleared when they leave the tab.
    return ValueListenableBuilder<PrayOverride?>(
      valueListenable: prayOverrideController,
      builder: (context, override, _) {
        return ValueListenableBuilder<SubscribedCampaigns>(
          valueListenable: campaignsController,
          builder: (context, groups, _) {
            // The shown group, unless it has since been removed.
            final shown = groups.contains(_shownSlug ?? '')
                ? _shownSlug
                : groups.active?.slug;
            final slug = override?.slug ?? shown;
            if (slug == null) {
              return const PageContainer(child: _NoSubscriptionsView());
            }
            // The cards say which group the prayer is for — with one group as
            // with several. None while a deep link is in charge: they show the
            // user's own groups, and the group on screen is not one of them
            // (its prayer then carries its own introduction).
            final cards = override == null ? _buildCards(groups) : null;
            return ValueListenableBuilder<Locale>(
              valueListenable: localeController,
              builder: (context, locale, _) => CampaignTheme(
                brand: campaignBrandFor(slug),
                child: PrayerSessionView(
                  // Kept for every group: a change of group hands the view the
                  // new slug, and only the prayer under the cards fades.
                  key: ValueKey('pray-${locale.languageCode}'),
                  slug: slug,
                  language: locale.languageCode,
                  initialDate: override?.date,
                  isActive: _isOnPrayRoute,
                  inPrayTab: true,
                  header: cards,
                ),
              ),
            );
          },
        );
      },
    );
  }

  /// The user's groups as the home screen shows them — a card each, name and
  /// photo, swiped through one at a time — under the date and above the
  /// prayer. Settling on a card makes its group the active one, and the
  /// prayer below changes to it.
  Widget _buildCards(SubscribedCampaigns groups) {
    return PageContainer(
      verticalPadding: AppSpacing.sm,
      child: CampaignCarousel(
        // Rebuilt from scratch when the set of groups changes, so it lines up
        // on the active group again.
        key: ValueKey(groups.list.map((g) => g.slug).join(',')),
        groups: groups.list,
        activeSlug: groups.active?.slug,
        onFocus: (g) => setActiveCampaign(g.slug),
      ),
    );
  }

  static bool _isOnPrayRoute() =>
      isPrayTabLocation(appRouter.routerDelegate.currentConfiguration.uri);
}

class _NoSubscriptionsView extends StatelessWidget {
  const _NoSubscriptionsView();

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        spacing: AppSpacing.xl,
        children: [
          HyphenatedText(
            l10n.noCampaignSelected,
            textAlign: TextAlign.center,
            style: AppTypography.bodyMedium,
          ),
          // Without this the empty state is a dead end: the Pray tab is where
          // someone with no subscriptions most plausibly lands.
          ActionButton(
            label: l10n.chooseCampaign,
            onPressed: () => context.go('/campaigns'),
            color: ActionButtonColor.secondary,
          ),
        ],
      ),
    );
  }
}
