import 'package:mobile_prayer_tools/components/buttons/cta_button.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_carousel.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_grid.dart';
import 'package:mobile_prayer_tools/components/misc/share_campaign_modal.dart';
import 'package:mobile_prayer_tools/components/nav/sheet_page.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:mobile_prayer_tools/router.dart';
import 'package:mobile_prayer_tools/config/app_links.dart';

import '../services/campaign_subscription_flow.dart';
import '../services/home_layout.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';

import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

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
        child: PageContainer(child: _campaignsOrCTA(layout)),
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
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: app.campaigns.state,
      builder: (context, groups, _) {
        if (groups.isEmpty) {
          return CtaButton(
            label: AppStrings.of(context).selectCampaign,
            onPressed: () => context.go('/campaigns'),
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Align(
              alignment: AlignmentDirectional.centerEnd,
              child: _LayoutToggle(layout: layout),
            ),
            if (layout == HomeLayout.grid)
              CampaignGrid(
                groups: groups.list,
                onPray: (g) => _openPray(context, g.slug),
                onRemove: (g) => removeCampaignFlow(context, slug: g.slug),
                onDetails: (g) => _openDetails(g.slug, context),
                onShare: (g) => _openShare(context, g),
                onAdd: () => context.go('/campaigns'),
              )
            else
              CampaignCarousel(
                // Rebuilt from scratch when the set of groups changes, so the
                // scroll-to-active runs again for the new list.
                key: ValueKey(groups.list.map((g) => g.slug).join(',')),
                groups: groups.list,
                activeSlug: groups.active?.slug,
                onPray: (g) => _openPray(context, g.slug),
                onRemove: (g) => removeCampaignFlow(context, slug: g.slug),
                onDetails: (g) => _openDetails(g.slug, context),
                onShare: (g) => _openShare(context, g),
                onAdd: () => context.go('/campaigns'),
                // Swiping to a group makes it the one the Pray tab shows.
                onFocus: (g) => app.campaigns.setActive(g.slug),
              ),
          ],
        );
      },
    );
  }

  /// The deep link to install the app / pray for a campaign — the same
  /// route the campaign websites link to.
  String _shareLink(String slug) => AppLinks.campaign(slug).toString();

  /// One share entry point: the modal shows the QR code for sharing in person
  /// and hands off to the device's share sheet for every other channel.
  void _openShare(BuildContext context, SubscribedCampaign group) {
    showShareCampaignModal(
      context,
      url: _shareLink(group.slug),
      campaignName: group.name,
      onShareLink: (origin) => _share(context, group, origin),
    );
  }

  void _share(BuildContext context, SubscribedCampaign group, Rect? origin) {
    final text =
        '${AppStrings.of(context).shareMessage(group.name)} '
        '${_shareLink(group.slug)}';

    SharePlus.instance.share(
      // iPads require a popover anchor; the modal reports where it was.
      ShareParams(text: text, sharePositionOrigin: origin),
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
