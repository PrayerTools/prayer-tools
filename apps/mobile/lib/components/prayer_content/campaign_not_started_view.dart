import 'package:intl/intl.dart' as intl;
import 'package:material_ui/material_ui.dart';

import '../../layouts/page_scaffold.dart';
import '../../models/campaign.dart';
import '../../services/campaign_days.dart';
import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../buttons/action_button.dart';
import '../misc/hyphenated_text.dart';
import '../nav/sheet_page.dart';

/// The Pray tab for a campaign that hasn't started: when it does, and the
/// way to its details. There is no prayer yet, so no day bar and no Amen.
/// The group card above already says "Starts in 5 days".
class CampaignNotStartedView extends StatelessWidget {
  const CampaignNotStartedView({super.key, required this.campaign});

  final Campaign campaign;

  @override
  Widget build(BuildContext context) {
    final l = AppStrings.of(context);
    final start = campaign.startDate;
    final days = daysUntilStart(campaign, DateTime.now());
    final body = start == null || days == null
        ? l.campaignNotStartedBodyUndated
        : l.campaignNotStartedBody(
            intl.DateFormat.yMMMMd(Localizations.localeOf(context).toString())
                .format(start),
            days,
          );
    return ColoredBox(
      color: context.palette.surface,
      child: PageContainer(
        verticalPadding: AppSpacing.xxl,
        child: Column(
          spacing: AppSpacing.lg,
          children: [
            HyphenatedText(
              l.campaignNotStartedTitle,
              textAlign: TextAlign.center,
              style: AppTypography.h2,
            ),
            HyphenatedText(
              body,
              textAlign: TextAlign.center,
              style: AppTypography.bodyMedium,
            ),
            ActionButton(
              label: l.seeCampaignDetails,
              onPressed: () =>
                  pushSheet(context, '/campaigns/${campaign.slug}'),
              color: ActionButtonColor.secondary,
              isOutlined: true,
            ),
          ],
        ),
      ),
    );
  }
}
