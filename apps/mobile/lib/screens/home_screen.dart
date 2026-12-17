import 'package:mobile_prayer_tools/components/buttons/cta_button.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_carousel.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_grid.dart';
import 'package:mobile_prayer_tools/components/misc/share_campaign_modal.dart';
import 'package:mobile_prayer_tools/components/nav/sheet_page.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:mobile_prayer_tools/router.dart';

import '../services/campaign_renewal.dart';
import '../services/campaign_subscription_flow.dart';
import 'campaign_celebration_screen.dart';
import '../services/home_layout.dart';
import '../state/app_state.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    // A single ListView child wrapping this Column collapses every card's
    // loose (non-button) text into one merged semantics node — a screen reader
    // reads the whole page at once instead of stopping on each item. A
    // SingleChildScrollView keeps each element as its own accessibility stop.
    //
    // The carousel is laid out to fit the screen, so it never scrolls:
    // flicking up and down does nothing, and the scroll view stays only so a
    // very short screen clips the bottom rather than throwing an overflow
    // error. The grid grows with the campaigns followed, so it scrolls.
    return ValueListenableBuilder<HomeLayout>(
      valueListenable: homeLayout,
      builder: (context, layout, _) => SingleChildScrollView(
        physics: layout == HomeLayout.grid
            ? null
            : const NeverScrollableScrollPhysics(),
        child: CelebrateEndedCampaigns(
          child: PageContainer(child: _campaignsOrCTA(layout)),
        ),
      ),
    );
  }

  void _openDetails(String slug, BuildContext context) {
    pushSheet(context, '/campaigns/$slug');
  }

  /// Praying for a group from its card also makes it the active group, so the
  /// Pray tab shows what the user just tapped rather than whatever it showed
  /// last.
  Future<void> _openPray(BuildContext context, String slug) async {
    await app.campaigns.setActive(slug);
    if (context.mounted) context.goNamed(AppRoute.pray.name);
  }

  Widget _campaignsOrCTA(HomeLayout layout) {
    return ListenableBuilder(
      listenable: Listenable.merge([
        app.campaigns.state,
        app.prayerTimes.state,
      ]),
      builder: (context, _) {
        final groups = app.campaigns.value;
        if (groups.isEmpty) {
          return CtaButton(
            label: AppStrings.of(context).selectCampaign,
            onPressed: () => context.go('/campaigns'),
          );
        }
        // Campaigns waiting for the person's choice come first, and the
        // carousel opens on the first of them.
        final renewals = currentRenewals();
        final ranOut = {for (final r in renewals) r.group.slug};
        final list = renewalsFirst(groups.list, renewals);
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _LayoutToggle(layout: layout),
            ),
            if (layout == HomeLayout.grid)
              CampaignGrid(
                groups: list,
                ranOut: ranOut,
                onSignUpMore: (g) => signUpForMoreFlow(context, g.slug),
                onLeave: (g) => leaveRanOutCampaignFlow(context, g.slug),
                onPray: (g) => _openPray(context, g.slug),
                onRemove: (g) => removeCampaignFlow(context, slug: g.slug),
                onCelebrate: (g) => showCampaignCelebration(context, g),
                onRejoin: (g) => app.campaigns.rejoin(g.siteSlug),
                onDetails: (g) => _openDetails(g.slug, context),
                onShare: (g) =>
                    shareCampaign(context, slug: g.slug, name: g.name),
                onAdd: () => context.go('/campaigns'),
              )
            else
              CampaignCarousel(
                // Rebuilt from scratch when the set of groups changes, so the
                // scroll-to-active runs again for the new list.
                key: ValueKey(list.map((g) => g.slug).join(',')),
                groups: list,
                activeSlug:
                    renewals.firstOrNull?.group.slug ?? groups.active?.slug,
                ranOut: ranOut,
                showToday: true,
                onSignUpMore: (g) => signUpForMoreFlow(context, g.slug),
                onLeave: (g) => leaveRanOutCampaignFlow(context, g.slug),
                onPray: (g) => _openPray(context, g.slug),
                onRemove: (g) => removeCampaignFlow(context, slug: g.slug),
                onCelebrate: (g) => showCampaignCelebration(context, g),
                onRejoin: (g) => app.campaigns.rejoin(g.siteSlug),
                onDetails: (g) => _openDetails(g.slug, context),
                onShare: (g) =>
                    shareCampaign(context, slug: g.slug, name: g.name),
                onAdd: () => context.go('/campaigns'),
                // Swiping to a group makes it the one the Pray tab shows.
                onFocus: (g) => app.campaigns.setActive(g.slug),
              ),
          ],
        );
      },
    );
  }
}

/// Switches Home between the carousel and the grid. The icon shows the layout
/// a tap switches to.
class _LayoutToggle extends StatelessWidget {
  const _LayoutToggle({required this.layout});

  final HomeLayout layout;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final toGrid = layout == HomeLayout.carousel;
    return IconButton(
      icon: Icon(
        toGrid ? Icons.grid_view_rounded : Icons.view_carousel_outlined,
        color: Theme.of(context).colorScheme.primary,
      ),
      tooltip: toGrid ? l.showAsGrid : l.showAsCarousel,
      onPressed: () =>
          homeLayout.set(toGrid ? HomeLayout.grid : HomeLayout.carousel),
    );
  }
}
