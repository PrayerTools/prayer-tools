import 'package:material_ui/material_ui.dart';

import '../components/cards/elevated_card.dart';
import '../components/misc/campaign_image.dart';
import '../components/misc/hyphenated_text.dart';
import '../components/nav/details_nav_bar.dart';
import '../components/nav/root_pop_scope.dart' show safeBack;
import '../components/nav/sheet_page.dart';
import '../layouts/page_scaffold.dart';
import '../state/app_state.dart';
import '../state/past_campaigns.dart';
import '../strings/app_strings.dart';
import '../strings/composed_strings.dart';
import '../theme/app_palette.dart';
import '../theme/app_spacing.dart';
import '../theme/app_typography.dart';
import '../theme/campaign_theme.dart';

/// Settings → Past campaigns: the campaigns the person has been part of that
/// ended or that they left, with what they prayed in each, as the web's My
/// prayer lists them. Each opens its details page, where its prayers can
/// still be read.
class PastCampaignsScreen extends StatelessWidget {
  const PastCampaignsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    return Scaffold(
      appBar: DetailsNavBar(
        context: context,
        title: l.pastCampaigns,
        onBack: () => safeBack(context),
      ),
      body: SafeArea(
        child: ValueListenableBuilder<List<PastCampaign>>(
          valueListenable: app.past.state,
          builder: (context, past, _) => SingleChildScrollView(
            child: PageContainer(
              child: past.isEmpty
                  ? HyphenatedText(
                      l.noPastCampaigns,
                      style: AppTypography.bodyMedium,
                      textAlign: TextAlign.center,
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: AppSpacing.md,
                      children: [for (final p in past) _PastCampaignRow(p)],
                    ),
            ),
          ),
        ),
      ),
    );
  }
}

class _PastCampaignRow extends StatelessWidget {
  const _PastCampaignRow(this.campaign);

  final PastCampaign campaign;

  @override
  Widget build(BuildContext context) {
    final look = CampaignLook.known(campaign.key, name: campaign.name);
    return CampaignTheme(
      brand: look.brandColor,
      child: Builder(builder: (context) => _row(context, look)),
    );
  }

  Widget _row(BuildContext context, CampaignLook look) {
    final l = AppStrings.of(context);
    final c = campaign;
    final totals = [
      if (c.prayers > 0) l.prayersCount(c.prayers),
      if (c.minutes > 0) l.prayedTime(c.minutes),
    ].join(' · ');
    return ElevatedAppCard(
      padding: AppSpacing.lg,
      onTap: () => pushSheet(context, '/campaigns/${c.key}'),
      child: Row(
        spacing: AppSpacing.lg,
        children: [
          CampaignImage(look: look, size: 56, radius: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppSpacing.xxs,
              children: [
                HyphenatedText(c.name, style: AppTypography.titleMedium),
                if (c.siteName.isNotEmpty && c.siteName != c.name)
                  HyphenatedText(
                    c.siteName,
                    style: AppTypography.caption.copyWith(
                      color: context.palette.textMuted,
                    ),
                  ),
                if (totals.isNotEmpty)
                  HyphenatedText(totals, style: AppTypography.caption),
              ],
            ),
          ),
          const Icon(Icons.chevron_right),
        ],
      ),
    );
  }
}
