import 'package:mobile_prayer_tools/components/buttons/cta_button.dart';
import 'package:mobile_prayer_tools/components/cards/campaign_carousel.dart';
import 'package:mobile_prayer_tools/components/misc/app_icon.dart';
import 'package:mobile_prayer_tools/components/misc/share_campaign_modal.dart';
import 'package:mobile_prayer_tools/components/nav/sheet_page.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:mobile_prayer_tools/layouts/design_scale.dart';
import 'package:mobile_prayer_tools/layouts/page_scaffold.dart';
import 'package:mobile_prayer_tools/router.dart';
import 'package:mobile_prayer_tools/config/app_links.dart';
import 'package:mobile_prayer_tools/models/prayer_time.dart';

import '../services/campaign_subscription_flow.dart';
import '../state/app_state.dart';
import '../state/subscribed_campaigns.dart';

import 'package:mobile_prayer_tools/theme/app_spacing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:share_plus/share_plus.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  /// From this shortest side the device is a tablet, as in
  /// BackgroundImageContainer.
  static const double _tabletBreakpoint = 600;

  @override
  Widget build(BuildContext context) {
    final isTablet =
        MediaQuery.sizeOf(context).shortestSide >= _tabletBreakpoint;
    // A single ListView child wrapping this Column collapses every card's
    // loose (non-button) text into one merged semantics node — a screen reader
    // reads the whole page at once instead of stopping on each item. A
    // SingleChildScrollView keeps each element as its own accessibility stop.
    //
    // The page is laid out to fit the screen, so it never scrolls: flicking
    // up and down does nothing. The scroll view stays only so a very short
    // screen clips the bottom rather than throwing an overflow error.
    if (!isTablet) {
      return SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: PageContainer(
          child: Column(
            spacing: AppSpacing.xxl,
            children: [
              // The map button belongs with the campaigns, so it sits
              // closer to them than to the reminders below.
              Column(
                spacing: AppSpacing.lg,
                children: [
                  _campaignsCardOrCTA(),
                  UniformScale(
                    scale: designScaleOf(context),
                    child: const _BrowseCampaignsButton(),
                  ),
                ],
              ),
              UniformScale(
                scale: designScaleOf(context),
                child: _reminderSection(),
              ),
            ],
          ),
        ),
      );
    }
    // A tablet's screen is tall enough that the phone layout left about a
    // third of it empty below the reminders. The cards stay at the top and the
    // map button and reminders rest against the bottom, with the space between
    // them. Like the phone layout it never scrolls.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        physics: const NeverScrollableScrollPhysics(),
        child: PageContainer(
          child: ConstrainedBox(
            constraints: BoxConstraints(
              minHeight: (constraints.maxHeight - AppSpacing.xxl * 2).clamp(
                0.0,
                double.infinity,
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              spacing: AppSpacing.xxl,
              children: [
                _campaignsCardOrCTA(),
                // Drawn at the same scale as the cards above, so the page
                // keeps the phone design's proportions.
                UniformScale(
                  scale: designScaleOf(context),
                  child: Column(
                    spacing: AppSpacing.lg,
                    children: [
                      const _BrowseCampaignsButton(),
                      _reminderSection(),
                    ],
                  ),
                ),
              ],
            ),
          ),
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

  Widget _campaignsCardOrCTA() {
    return ValueListenableBuilder<SubscribedCampaigns>(
      valueListenable: app.campaigns.state,
      builder: (context, groups, _) {
        if (groups.isEmpty) {
          return CtaButton(
            label: AppStrings.of(context).selectCampaign,
            onPressed: () => context.go('/campaigns'),
          );
        }
        return CampaignCarousel(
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

/// Opens the Campaigns tab. Takes the place of DOXA's map button, which is
/// left out for now.
class _BrowseCampaignsButton extends StatelessWidget {
  const _BrowseCampaignsButton();

  @override
  Widget build(BuildContext context) {
    return CtaButton(
      label: AppStrings.of(context).browseCampaigns,
      leadingIcon: const AppIcon(AppIconName.search),
      onPressed: () => context.go('/campaigns'),
    );
  }
}

/// The reminder slot: the set-one-up CTA until the user has a reminder, then
/// nothing — reminders are managed from Settings.
Widget _reminderSection() {
  return ValueListenableBuilder<List<PrayerTime>>(
    valueListenable: app.prayerTimes.state,
    builder: (context, times, _) {
      final hasAny = times.isNotEmpty;
      return hasAny
          ? const SizedBox.shrink()
          : CtaButton(
              label: AppStrings.of(context).setReminder,
              leadingIcon: const AppIcon(AppIconName.bell),
              onPressed: () => context.push('/reminders'),
            );
    },
  );
}
