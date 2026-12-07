import 'package:mobile_prayer_tools/theme/app_typography.dart';
import 'package:mobile_prayer_tools/strings/app_strings.dart';
import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../services/campaign_format.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../buttons/action_button.dart';
import '../misc/app_icon.dart';
import '../misc/campaign_image.dart';
import 'elevated_card.dart';
import '../misc/hyphenated_text.dart';

/// One campaign in the campaigns list: its photo (or brand block), name,
/// site, a line about it, when it runs, how many are praying and how far it
/// is towards its goal.
class CampaignListCard extends StatelessWidget {
  const CampaignListCard({
    super.key,
    required this.campaign,
    required this.onDetails,
    this.onSelect,
    this.onDeselect,
    this.isSelected = false,
    this.showSelectButton = false,
  });

  final Campaign campaign;
  final VoidCallback onDetails;

  /// Only used when [showSelectButton] is true (the wizard).
  final VoidCallback? onSelect;

  /// What tapping an already-selected campaign's "Selected" button does.
  /// When null the button is inert — the wizard passes null.
  final VoidCallback? onDeselect;

  /// Whether the user already prays with this campaign.
  final bool isSelected;

  /// The wizard's onboarding list still needs a quick in-list select. The
  /// standalone search list keeps the card as the only tap target.
  final bool showSelectButton;

  static final TextStyle _nameStyle = AppTypography.bodyMedium.copyWith(
    fontWeight: FontWeight.w500,
  );

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final c = campaign;
    final muted = Theme.of(context).colorScheme.onSurface
        .withValues(alpha: 0.6);
    final caption = AppTypography.caption.copyWith(color: muted);
    return ElevatedAppCard(
      padding: AppSpacing.xl,
      onTap: onDetails,
      mergeSemantics: false,
      child: Column(
        spacing: AppSpacing.sm,
        children: [
          Row(
            spacing: AppSpacing.md,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              CampaignImage(
                name: c.name,
                imageUrl: c.imageUrl,
                logoUrl: c.logoUrl,
                brandColor: c.brandColor,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  spacing: AppSpacing.xxs,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: AppSpacing.sm,
                      children: [
                        Expanded(
                          child: HyphenatedText(
                            c.name,
                            softWrap: true,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: _nameStyle,
                          ),
                        ),
                        if (isSelected && !showSelectButton)
                          Icon(
                            Icons.check_circle,
                            size: 20,
                            color: Theme.of(context).colorScheme.secondary,
                          ),
                      ],
                    ),
                    if (c.showsSiteName)
                      Text(
                        c.siteName,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: caption.copyWith(fontWeight: FontWeight.w600),
                      ),
                    if (c.subtitle case final subtitle?
                        when subtitle.isNotEmpty)
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: caption,
                      ),
                    _IconLine(
                      icon: Icons.event_outlined,
                      text: campaignWhenLabel(c, l10n),
                      color: c.state == CampaignState.active
                          ? context.palette.secondary
                          : muted,
                    ),
                    _CommittedCount(count: c.peopleCommitted),
                  ],
                ),
              ),
            ],
          ),
          if (c.progress?.percent case final percent?)
            _GoalBar(percent: percent, label: l10n.goalPercent(percent)),
          // Select button reflows onto a separate line instead of overflowing
          // when a large font scale leaves it no room.
          if (showSelectButton)
            SizedBox(
              width: double.infinity,
              child: Align(
                alignment: Alignment.centerRight,
                // Selected, it says so rather than offering a negative
                // "Deselect"; screen readers still hear what a tap does.
                child: Semantics(
                  hint: isSelected && onDeselect != null ? l10n.deselect : null,
                  child: ActionButton(
                    label: isSelected ? l10n.selected : l10n.select,
                    onPressed: isSelected ? onDeselect : onSelect,
                    color: isSelected
                        ? ActionButtonColor.white
                        : ActionButtonColor.secondary,
                    isOutlined: isSelected,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _IconLine extends StatelessWidget {
  const _IconLine({
    required this.icon,
    required this.text,
    required this.color,
  });

  final IconData icon;
  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxxs,
      children: [
        Icon(icon, size: 14, color: color),
        Flexible(
          child: Text(
            text,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: AppTypography.caption.copyWith(color: color),
          ),
        ),
      ],
    );
  }
}

/// How far the campaign is towards its goal.
class _GoalBar extends StatelessWidget {
  const _GoalBar({required this.percent, required this.label});

  final int percent;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      container: true,
      label: label,
      child: ExcludeSemantics(
        child: Row(
          spacing: AppSpacing.md,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius: BorderRadius.circular(999),
                child: LinearProgressIndicator(
                  value: (percent / 100).clamp(0, 1).toDouble(),
                  minHeight: 6,
                  backgroundColor: context.palette.surfaceMuted,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    context.palette.secondary,
                  ),
                ),
              ),
            ),
            Text(label, style: AppTypography.caption),
          ],
        ),
      ),
    );
  }
}

class _CommittedCount extends StatelessWidget {
  const _CommittedCount({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    final scheme = Theme.of(context).colorScheme;
    final color = count > 0
        ? scheme.secondary
        : scheme.onSurface.withValues(alpha: 0.6);
    return Row(
      mainAxisSize: MainAxisSize.min,
      spacing: AppSpacing.xxxs,
      children: [
        AppIcon(AppIconName.pray, size: 14, color: color),
        Flexible(
          child: Text(
            l10n.nPeopleCommitted(count),
            style: AppTypography.caption.copyWith(
              color: color,
              fontWeight: count > 0 ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
