import 'package:material_ui/material_ui.dart';

import '../../services/pray_override_controller.dart';
import '../../state/app_state.dart';
import '../../state/subscribed_campaigns.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/campaign_image.dart';
import '../misc/check_icon.dart';

/// The Pray tab's campaign button in the top bar: the picture of the
/// campaign being prayed for. Tapping it drops down every campaign the
/// person follows, to choose which one to pray for. It is the only way to
/// switch on the Pray tab, so nobody changes campaign by accident while
/// praying. The list scrolls, for someone following many.
class CampaignSwitcherButton extends StatelessWidget {
  const CampaignSwitcherButton({super.key});

  static const double _avatar = 32;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return ListenableBuilder(
      listenable: Listenable.merge([
        app.campaigns.state,
        prayOverrideController,
      ]),
      builder: (context, _) {
        final groups = app.campaigns.value;
        if (groups.isEmpty) return const SizedBox.shrink();
        // A deep link's campaign is on screen while it is in charge.
        final shown = prayOverrideController.value?.slug ?? groups.active?.slug;
        final current = groups.bySlug(shown ?? '') ?? groups.active!;
        return PopupMenuButton<String>(
          tooltip: l.switchCampaign,
          position: PopupMenuPosition.under,
          onSelected: (slug) {
            clearPrayOverride();
            app.campaigns.setActive(slug);
          },
          itemBuilder: (context) => [
            for (final g in groups.list)
              PopupMenuItem<String>(
                value: g.slug,
                child: _Row(group: g, selected: g.slug == shown),
              ),
          ],
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm),
            child: DecoratedBox(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: context.palette.onChrome, width: 2),
              ),
              child: ClipOval(
                child: CampaignImage(
                  look: _look(current),
                  size: _avatar,
                  radius: 0,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

CampaignLook _look(SubscribedCampaign g) =>
    CampaignLook.known(g.slug, name: g.name, imageUrl: g.imageUrl);

/// One campaign in the drop-down: its picture and name, checked when it is
/// the one on screen.
class _Row extends StatelessWidget {
  const _Row({required this.group, required this.selected});

  final SubscribedCampaign group;
  final bool selected;

  @override
  Widget build(BuildContext context) => Row(
    spacing: AppSpacing.md,
    children: [
      CampaignImage(look: _look(group), size: 36, radius: 8),
      Expanded(
        child: Text(
          group.name,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: AppTypography.bodyMedium.copyWith(
            fontWeight: selected ? FontWeight.w600 : null,
          ),
        ),
      ),
      if (selected) CheckIcon(size: 16, color: context.palette.primary),
    ],
  );
}
