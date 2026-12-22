import 'package:material_ui/material_ui.dart';

import '../../models/campaign.dart';
import '../../models/campaign_detail.dart';
import '../../services/open_external.dart';
import '../../strings/app_strings.dart';
import '../nav/sheet_page.dart';
import 'action_button.dart';

/// The way on from an ended campaign, as its champion set it: their own
/// button, which opens outside the app, or "Keep praying with X", which
/// opens that campaign's page in the app, where the person can follow it.
/// Nothing for "You're still praying with X", which is only a line of text
/// ([NextStepPraying]).
class NextStepButton extends StatelessWidget {
  const NextStepButton({
    super.key,
    required this.step,
    required this.siteSlug,
    this.fullWidth = false,
  });

  final NextStep step;

  /// The ended campaign's site, where the next campaign is too.
  final String siteSlug;
  final bool fullWidth;

  /// Whether [step] gives a button at all.
  static bool hasButton(NextStep? step) =>
      step is NextStepCta || step is NextStepJoin;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final (String label, VoidCallback onPressed) = switch (step) {
      NextStepCta(:final label, :final url) => (
        label.isEmpty ? l.betweenCtaDefault : label,
        () => openExternal(url),
      ),
      NextStepJoin(:final campaign, :final campaignSlug) => (
        l.betweenKeepPraying(campaign),
        () => pushOrSwapSheet<void>(
          context,
          '/campaigns/${campaignKey(siteSlug, campaignSlug)}',
        ),
      ),
      NextStepPraying() => ('', () {}),
    };
    if (step is NextStepPraying) return const SizedBox.shrink();
    return fullWidth
        ? ActionButton.fullWidth(label: label, onPressed: onPressed)
        : ActionButton(label: label, onPressed: onPressed);
  }
}
