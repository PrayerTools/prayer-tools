import 'package:material_ui/material_ui.dart';

import '../../strings/app_strings.dart';
import '../../theme/app_palette.dart';
import '../../theme/app_spacing.dart';
import '../../theme/app_typography.dart';
import '../misc/hyphenated_text.dart';
import '../misc/plus_icon.dart';
import 'elevated_card.dart';

/// The last card in the home carousel: an invitation to pray for another
/// campaign. Hidden once the user is at the limit, so the carousel never
/// offers something that can only be answered with a swap.
class AddCampaignCard extends StatelessWidget {
  const AddCampaignCard({super.key, required this.onTap});

  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppStrings.of(context);
    return ElevatedAppCard(
      onTap: onTap,
      padding: AppSpacing.xl,
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: AppSpacing.lg,
          children: [
            PlusIcon(color: context.palette.primary, size: 40),
            HyphenatedText(
              l10n.addAnotherCampaign,
              style: AppTypography.titleMedium,
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}
